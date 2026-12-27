#!/usr/bin/env python3
"""Offline, paired evaluation and grid search for heuristic solvers."""
import argparse
import csv
import fcntl
from decimal import Decimal, InvalidOperation
import hashlib
import itertools
import json
import math
import os
from pathlib import Path
import random
import resource
import re
import signal
import subprocess
import time
import platform
import shutil
import sys

from comparison import score_number, rank_training, paired_summary, describe_runs
from report import write_report
from trace_analysis import trace_summary, profile_summary, temperature_estimate


def dump(path, data):
    temporary = path.with_suffix(path.suffix + ".tmp")
    temporary.write_text(json.dumps(data, ensure_ascii=False, indent=2, allow_nan=False) + "\n")
    os.replace(temporary, path)


def sha256(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def run_command(argv, cwd, stdin, stdout, stderr, env, timeout):
    started = time.monotonic()
    usage = resource.getrusage(resource.RUSAGE_CHILDREN)
    with stdin.open("rb") as inp, stdout.open("wb") as out, stderr.open("wb") as err:
        proc = subprocess.Popen(argv, cwd=cwd, stdin=inp, stdout=out, stderr=err,
                                env=env, start_new_session=True)
        registry = os.environ.get("NACL_PROCESS_REGISTRY")
        if registry:
            with open(registry, "a") as stream:
                stream.write(json.dumps({"owner_token": os.environ["NACL_STORAGE_LOCK_TOKEN"], "pgid": proc.pid}) + "\n")
        try:
            code = proc.wait(timeout=timeout)
            status = "ok" if code == 0 else "exit_error"
        except subprocess.TimeoutExpired:
            os.killpg(proc.pid, signal.SIGKILL)
            proc.wait()
            code, status = proc.returncode, "timeout"
        except BaseException:
            os.killpg(proc.pid, signal.SIGKILL)
            proc.wait()
            raise
        finally:
            # A solver must not leave its own background workers behind.
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
    final = resource.getrusage(resource.RUSAGE_CHILDREN)
    return {"status": status, "exit_code": code, "wall_seconds": time.monotonic() - started,
            "cpu_seconds": max(0, final.ru_utime + final.ru_stime - usage.ru_utime - usage.ru_stime)}


def validate(config, config_dir, batch=False):
    if config.get("direction") not in ("minimize", "maximize"):
        raise ValueError("direction must be minimize or maximize")
    if config.get("jobs", 1) != 1:
        raise ValueError("this sequential evaluator supports jobs=1")
    if ("scorer" in config) == ("score_regex" in config):
        raise ValueError("specify exactly one scorer or score_regex")
    if "score_regex" in config:
        if config.get("score_stream", "stdout") not in ("stdout", "stderr") or re.compile(config["score_regex"]).groups != 1:
            raise ValueError("score_regex requires one capture group and stdout/stderr")
    for name in ("solver", "scorer"):
        if name not in config: continue
        argv = config[name]
        if not isinstance(argv, list) or not argv or not all(isinstance(a, str) and a for a in argv):
            raise ValueError(f"{name} must be a nonempty argv list")
    timeout = config.get("timeout", 10)
    if not isinstance(timeout, (int, float)) or isinstance(timeout, bool) or not math.isfinite(timeout) or timeout <= 0:
        raise ValueError("timeout must be positive and finite")
    baseline = config["baseline"]
    grid = config.get("grid")
    if grid is None:
        candidates = config.get("candidates", [])
        if not isinstance(candidates, list): raise ValueError("candidates must be a list")
        grid = {k: [v] for k, v in baseline.items()}
    else:
        if "candidates" in config: raise ValueError("use grid or candidates")
        candidates = None
    if not isinstance(baseline, dict) or not isinstance(grid, dict) or set(grid) != set(baseline):
        raise ValueError("grid and baseline must have identical parameter names")
    for name, values in grid.items():
        if not name.isidentifier() or not name.isascii() or not isinstance(values, list) or not values:
            raise ValueError("grid entries must be nonempty lists under ASCII identifiers")
        for value in [baseline[name], *values]:
            if not isinstance(value, (str, int, float, bool)) or isinstance(value, float) and not math.isfinite(value):
                raise ValueError("parameter values must be finite scalars")
    parameters = [baseline]
    seen = {json.dumps(baseline, sort_keys=True)}
    combinations = (dict(zip(grid.keys(), values)) for values in itertools.product(*grid.values())) if candidates is None else candidates
    for param in combinations:
        if not isinstance(param, dict) or set(param) != set(baseline): raise ValueError("candidate keys must match baseline")
        if any(not isinstance(v, (str, int, float, bool)) or isinstance(v, float) and not math.isfinite(v) for v in param.values()):
            raise ValueError("candidate values must be finite scalars")
        key = json.dumps(param, sort_keys=True)
        if key not in seen:
            seen.add(key)
            parameters.append(param)
        if len(parameters) > config.get("max_configs", 64):
            raise ValueError("grid exceeds max_configs")
    blocks = {}
    fingerprints = set()
    phases = ["train"] if batch else (["train", "selection", "holdout"] if "selection" in config else ["train", "holdout"])
    input_sets = set()
    for phase in phases:
        split = config[phase]
        seeds = split["seeds"]
        if not seeds or any(type(s) is not int for s in seeds) or len(set(seeds)) != len(seeds):
            raise ValueError("seeds must be nonempty and unique integers")
        inputs = [(config_dir / name).resolve(strict=True) for name in split["inputs"]]
        if not inputs or any(not p.is_file() for p in inputs):
            raise ValueError("inputs must be nonempty files")
        hashes = [sha256(p) for p in inputs]
        if len(hashes) != len(set(hashes)):
            raise ValueError("duplicate input content in split")
        if config.get("disjoint_cases", True) and input_sets.intersection(hashes):
            raise ValueError("input content overlaps experiment phases")
        input_sets.update(hashes)
        blocks[phase] = []
        for case, (path, digest) in enumerate(zip(inputs, hashes)):
            for seed in seeds:
                key = (digest, seed)
                if key in fingerprints:
                    raise ValueError("train and holdout input/seed overlap")
                fingerprints.add(key)
                blocks[phase].append((f"case{case:03d}-seed{seed}", path, digest, seed))
    top = config.get("selection_top", 3)
    if type(top) is not int or top < 1: raise ValueError("selection_top must be a positive integer")
    runs = len(parameters) * len(blocks["train"]) + min(len(parameters), top+1) * len(blocks.get("selection", [])) + 2 * len(blocks.get("holdout", []))
    if runs > config.get("max_runs", 500):
        raise ValueError("experiment exceeds max_runs")
    return parameters, blocks


def run_one(config, phase, label, index, param, block, root):
    block_id, source, digest, seed = block
    directory = root / phase / block_id / label
    if directory.exists():
        completed = directory / "result.json"
        if completed.is_file():
            row = json.loads(completed.read_text())
            if (row["config"],row["parameters"],row["seed"],row["input_sha256"]) != (index,param,seed,digest):
                raise ValueError("completed run does not match requested experiment")
            for name, expected in row["hashes"].items():
                if sha256(directory / name) != expected: raise ValueError("completed artifact changed: " + name)
            print(phase, block_id, label, "reused", row["status"], flush=True)
            return row
        directory.rename(directory.with_name(label + ".interrupted-" + str(time.time_ns())))
    directory.mkdir(parents=True)
    input_path = directory / "input.txt"
    input_path.write_bytes(source.read_bytes())
    if sha256(input_path) != digest:
        raise ValueError("input changed since experiment validation")
    output_path, score_path = directory / "output.txt", directory / "score.json"
    env = os.environ.copy()
    env["NACL_AHC_SEED"] = str(seed)
    env["NACL_AHC_PARAMETERS"] = json.dumps(param, sort_keys=True)
    values = {"seed": str(seed), "input": str(input_path), "output": str(output_path)}
    values.update({"param." + k: str(v) for k, v in param.items()})
    # Only entire arguments are substituted, so literal braces remain literal.
    def expand(argv):
        return [values.get(a[1:-1], a) if a.startswith("{") and a.endswith("}") else a for a in argv]
    solver = expand(config["solver"])
    scorer = expand(config["scorer"]) if "scorer" in config else None
    result = {"phase": phase, "block": block_id, "config": index, "parameters": param,
              "seed": seed, "input_sha256": digest, "artifact": str(directory.relative_to(root)),
              "solver": solver, "scorer": scorer}
    try:
        result.update(run_command(solver, directory, input_path, output_path, directory / "solver.stderr", env, config.get("timeout", 10)))
        if result["status"] == "ok":
            if scorer:
                scored = run_command(scorer, directory, input_path, score_path, directory / "scorer.stderr", env, config.get("timeout", 10))
                if scored["status"] != "ok":
                    result["status"] = "scorer_" + scored["status"]
                else:
                    value = json.loads(score_path.read_text(), parse_float=Decimal)
                    result["score"] = str(score_number(value["score"]))
                result["score_source"] = "external_scorer"
            else:
                source_path = output_path if config.get("score_stream", "stdout") == "stdout" else directory / "solver.stderr"
                matches = re.findall(config["score_regex"], source_path.read_text(), re.MULTILINE)
                if len(matches) != 1: raise ValueError("expected exactly one matched score")
                result["score"] = str(score_number(matches[0]))
                result["score_source"] = "solver_reported"
        trace = directory / "annealing.trace.json"
        if trace.is_file():
            try:
                result["trace"] = trace_summary(trace)
            except (KeyError, ValueError, TypeError, OSError, ArithmeticError) as error:
                result["trace_error"] = str(error)
        profile = directory / "annealing.profile.json"
        if profile.is_file():
            try:
                result["profile"] = profile_summary(profile)
            except (KeyError, ValueError, TypeError, OSError, ArithmeticError) as error:
                result["profile_error"] = str(error)
    except (OSError, ValueError, KeyError, TypeError, InvalidOperation) as error:
        result.update(status="invalid_result", error=str(error))
    result["hashes"] = {p.name:sha256(p) for p in directory.iterdir() if p.is_file() and p.name != "result.json"}
    dump(directory / "result.json", result)
    print(phase, block_id, label, result["status"], result.get("score", ""), flush=True)
    return result


def experiment(config_path, root, batch=False, resume=False):
    config_path = config_path.resolve()
    config = json.loads(config_path.read_text())
    parameters, blocks = validate(config, config_path.parent, batch)
    root = root.resolve()
    metadata = {"platform": platform.platform(), "python": sys.version, "config_sha256": sha256(config_path),
                "programs": {}, "artifacts": {}, "inputs": {}, "mode": "batch" if batch else "run",
                "tool_sha256": {p.name:sha256(p) for p in Path(__file__).resolve().parent.glob("*.py")}}
    for name in ("solver", "scorer"):
        if name in config:
            binary = Path(shutil.which(config[name][0]) or config[name][0]).resolve(strict=True)
            metadata["programs"][name] = {"path":str(binary), "sha256":sha256(binary)}
            for arg in config[name][1:]:
                file = Path(arg)
                if file.is_absolute() and file.is_file():
                    file = file.resolve()
                    metadata["artifacts"][str(file)] = sha256(file)
    for name in config.get("artifacts", []):
        path = (config_path.parent / name).resolve(strict=True)
        metadata["artifacts"][str(path)] = sha256(path)
    for phase, group in blocks.items():
        metadata["inputs"][phase] = [{"path":str(p), "sha256":digest, "seed":seed} for _,p,digest,seed in group]
    root.mkdir(parents=True, exist_ok=resume)
    with (root / ".execution.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        if resume:
            if json.loads((root / "metadata.json").read_text()) != metadata:
                raise ValueError("resume metadata mismatch (configuration, executable, inputs or tool changed)")
        else:
            dump(root / "config.json", config)
            dump(root / "metadata.json", metadata)
        return execute_experiment(config, root, parameters, blocks, metadata, batch)


def execute_experiment(config, root, parameters, blocks, metadata, batch):
    rng = random.Random(config.get("order_seed", 1))
    rows = []
    for block in blocks["train"]:
        order = list(range(len(parameters)))
        rng.shuffle(order)
        for i in order:
            rows.append(run_one(config, "train", f"config{i:03d}", i, parameters[i], block, root))
    training, excluded = rank_training(rows, parameters, blocks["train"], config["direction"])
    winner = training[0]["config"] if training and 0 not in excluded else None
    selection = []
    shortlist = sorted({0, *(r["config"] for r in training[:config.get("selection_top", 3)])})
    if "selection" in blocks and winner is not None:
        for block in blocks["selection"]:
            order = shortlist[:]
            rng.shuffle(order)
            for i in order:
                selection.append(run_one(config, "selection", f"config{i:03d}", i, parameters[i], block, root))
        selection_rank, selection_failed = rank_training(selection, parameters, blocks["selection"], config["direction"], shortlist)
        winner = selection_rank[0]["config"] if selection_rank and 0 not in selection_failed else None
    else:
        selection_rank, selection_failed = [], []
    dump(root / "selection.json", {"winner": winner, "training": training, "excluded": excluded,
         "shortlist": shortlist, "selection_rank": selection_rank, "selection_failed": selection_failed})
    holdout = []
    for block in blocks.get("holdout", []) if winner is not None else []:
        order = sorted({0, winner})
        rng.shuffle(order)
        for i in order:
            holdout.append(run_one(config, "holdout", f"config{i:03d}", i, parameters[i], block, root))
    if winner is not None:
        dump(root / "best_parameters.json", parameters[winner])
    result = {"status": "complete" if winner is not None else "baseline_failed", "winner": winner, "parameters": parameters, "training": training, "excluded": excluded,
              "selection_rank": selection_rank, "selection_failed": selection_failed, "shortlist": shortlist,
              "mode": "batch" if batch else "run",
              "holdout": paired_summary(holdout, winner, config["direction"]), "runs": rows + selection + holdout}
    if batch:
        result["comparisons"] = {str(i):paired_summary([r for r in rows if r["config"] in (0,i)],i,config["direction"]) for i in range(len(parameters))}
    result["distributions"] = describe_runs(result["runs"])
    result["total_cpu_seconds"] = sum(r.get("cpu_seconds", 0) for r in result["runs"])
    for path, digest in metadata["artifacts"].items():
        if sha256(Path(path)) != digest: raise ValueError("experiment artifact changed: " + path)
    for info in metadata["programs"].values():
        if sha256(Path(info["path"])) != info["sha256"]: raise ValueError("experiment executable changed")
    dump(root / "summary.json", result)
    with (root / "runs.csv").open("w", newline="") as out:
        keys = ["phase","block","config","seed","status","score","wall_seconds","cpu_seconds","artifact"]
        writer = csv.DictWriter(out, fieldnames=keys, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(result["runs"])
    write_report(root, result)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    for command in ("run", "batch"):
        run = sub.add_parser(command)
        run.add_argument("config", type=Path)
        run.add_argument("output", type=Path)
        run.add_argument("--resume", action="store_true")
    trace = sub.add_parser("trace")
    trace.add_argument("json", type=Path)
    profile = sub.add_parser("profile")
    profile.add_argument("json", type=Path)
    temp = sub.add_parser("temperature")
    temp.add_argument("losses", type=Path, help="JSON array of positive worsening magnitudes")
    temp.add_argument("target", type=float)
    view = sub.add_parser("view")
    view.add_argument("logs", type=Path, nargs="+")
    view.add_argument("--output", type=Path, required=True)
    report = sub.add_parser("report")
    report.add_argument("directory", type=Path)
    args = parser.parse_args()
    def stop(signum, frame): raise KeyboardInterrupt
    signal.signal(signal.SIGTERM, stop)
    if args.command == "trace":
        print(json.dumps(trace_summary(args.json), ensure_ascii=False, indent=2, allow_nan=False))
    elif args.command == "profile":
        print(json.dumps(profile_summary(args.json), ensure_ascii=False, indent=2, allow_nan=False))
    elif args.command == "temperature":
        print(temperature_estimate(json.loads(args.losses.read_text()), args.target))
    elif args.command == "view":
        viewer = Path(__file__).resolve().parent.parent / "local_trace/viewer.py"
        subprocess.run([sys.executable, str(viewer), *map(str,args.logs), "-o", str(args.output)], check=True)
    elif args.command == "report":
        write_report(args.directory, json.loads((args.directory / "summary.json").read_text()))
    else:
        result = experiment(args.config, args.output, batch=args.command=="batch", resume=args.resume)
        print(f"winner config {result['winner']}; report: {args.output / 'report.html'}")
        if result["status"] != "complete": raise SystemExit(2)


if __name__ == "__main__":
    main()
