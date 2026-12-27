#!/usr/bin/env python3
"""Run an explicitly registered debugCase from a saved Nim source."""
import argparse
import html
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import sys


def run(command, cwd, timeout, env=None):
    with subprocess.Popen(command, cwd=cwd, env=env, stdin=subprocess.DEVNULL,
                          start_new_session=True) as process:
        try:
            registry = os.environ.get("NACL_PROCESS_REGISTRY")
            token = os.environ.get("NACL_STORAGE_LOCK_TOKEN")
            if registry and token:
                with open(registry, "a") as record:
                    record.write(json.dumps({"owner_token": token, "pgid": process.pid}) + "\n")
            code = process.wait(timeout=timeout)
        except BaseException:
            try:
                os.killpg(process.pid, signal.SIGTERM)
            except ProcessLookupError:
                pass
            try:
                process.wait(timeout=3)
            except subprocess.TimeoutExpired:
                os.killpg(process.pid, signal.SIGKILL)
                process.wait()
            raise
        if code:
            raise subprocess.CalledProcessError(code, command)


def report_html(report, links, path, command, replay_error=None):
    def text(value):
        return html.escape(str(value))
    def pre(value):
        return "<pre>" + text(value) + "</pre>"
    def outcome(value):
        return value.get("display", json.dumps(value, ensure_ascii=False))
    sections = []
    for label, key in (("Original failure", "original"), ("Shrunk failure", "minimized")):
        if key not in report:
            continue
        case = report[key]
        sections.append("<section><h2>" + label + "</h2><h3>Input (copyable)</h3>"
                        + pre(case["display"]) + "<h3>Expected / actual</h3><div class='pair'>"
                        + pre(outcome(case["expected"])) + pre(outcome(case["actual"]))
                        + "</div><p>First reported difference: " + text(case["reason"]) + "</p></section>")
    shrink = report.get("shrink", {})
    history = shrink.get("history", [])
    trace_links = "".join(f'<li><a href="{text(filename)}">{text(label)}</a></li>'
                          for label, filename in links)
    if not trace_links:
        trace_links = "<li>No internal trace was observed.</li>"
    warning = "" if replay_error is None else "<p>Replay failed: " + text(replay_error) + "</p>"
    path.write_text("""<!doctype html><html lang="en"><meta charset="utf-8">
<title>Nim-ACL stress comparison</title><style>
body{font:16px system-ui;max-width:1000px;margin:2rem auto;padding:0 1rem;color:#172333}
h1,h2,h3{line-height:1.2}section{border:1px solid #ccd3dc;border-radius:8px;padding:1rem;margin:1rem 0}
pre{background:#edf2f7;padding:1rem;white-space:pre-wrap;overflow-wrap:anywhere}
.pair{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:1rem}
</style><h1>Stress comparison</h1>"""
        + f"<p>Seed {text(report['seed'])}, trial {text(report['trial'])} (zero-based).</p>"
        + "".join(sections)
        + f"<p>Shrink attempts {text(shrink.get('attempts'))}, accepted {text(shrink.get('accepted'))}; budget exhausted: {text(shrink.get('budgetExhausted'))}.</p>"
        + "<details><summary>Accepted candidates</summary>" + pre(json.dumps(history, ensure_ascii=False, indent=2)) + "</details>"
        + "<h2>Observed execution traces</h2>" + warning + "<ul>" + trace_links + "</ul>"
        + "<p>Only explicit logical checkpoints establish corresponding internal states. Output mismatch does not identify an internal cause.</p>"
        + "<h2>Reproduce</h2>" + pre(command) + '<p><a href="stress-report.json">Saved typed JSON input and results</a></p></html>')


def main():
    p = argparse.ArgumentParser()
    p.add_argument("source", type=Path)
    p.add_argument("--repo", type=Path, default=Path.home() / "git/Nim-ACL-contest")
    p.add_argument("--nim", default=str(Path.home() / ".config/nim-acl-contest/nim.sh"))
    p.add_argument("--seed", type=int)
    p.add_argument("--trials", type=int)
    p.add_argument("--attempts", type=int)
    p.add_argument("--timeout", type=float, default=60)
    p.add_argument("--no-open", action="store_true")
    p.add_argument("--replay-report", type=Path)
    p.add_argument("--define", action="append", default=[])
    args = p.parse_args()
    source = args.source.expanduser().resolve(strict=True)
    repo = args.repo.expanduser().resolve(strict=True)
    if not source.is_file() or source.suffix != ".nim":
        p.error("saved Nim file required")
    if args.timeout <= 0:
        p.error("positive timeout required")
    # Explicit final-line opt-in for the chaemon_header solveProc template.
    # This is a compile define, independent of a same-named Nim const.
    if source.read_text().rstrip().splitlines()[-1:] == ["# naclStress: DO_TEST"]:
        if "DO_TEST" not in args.define:
            args.define.append("DO_TEST")
    work = Path(tempfile.mkdtemp(prefix="nacl-stress-"))
    print(f"Workspace: {work}", flush=True)
    compat = work / "compat"
    compat.mkdir()
    (compat / "lib").symlink_to(repo / "src/atcoder/extra", target_is_directory=True)
    env = os.environ.copy()
    for key in ("NACL_STRESS_REPLAY", "NACL_STRESS_REPORT", "NACL_STRESS_SEED",
                "NACL_STRESS_TRIALS", "NACL_STRESS_ATTEMPTS"):
        env.pop(key, None)
    for key, value in (("SEED", args.seed), ("TRIALS", args.trials), ("ATTEMPTS", args.attempts)):
        if value is not None:
            env["NACL_STRESS_" + key] = str(value)
    def compile_program(trace):
        name = "replay" if trace else "check"
        cmd = [args.nim, "cpp", "-d:naclStress", "-d:MYDEBUG", "--parallelBuild:1",
               "--path:" + str(repo / "src"), "--path:" + str(compat),
               "--nimcache:" + str(work / (name + "-cache")), "--out:" + str(work / name)]
        cmd += ["-d:" + value for value in args.define]
        if trace:
            cmd += ["-d:naclTraceAll"]
        run(cmd + [str(source)], source.parent, 120, env)
        return work / name
    report_path = work / "stress-report.json"
    if args.replay_report:
        report_path.write_bytes(args.replay_report.resolve(strict=True).read_bytes())
    else:
        check = compile_program(False)
        run([str(check)], work, args.timeout, env)
    report = json.loads(report_path.read_text())
    if report.get("status") == "pass":
        print(f"PASS: {report['trials']} trials, seed {report['seed']}, {report['elapsedNs']/1e9:.3f}s")
        return
    if report.get("status") != "failure" or "minimized" not in report:
        raise ValueError("incomplete debugCase report")
    links, replay_error = [], None
    try:
        replay = compile_program(True)
        for side in ("fast", "naive"):
            folder = work / side
            folder.mkdir()
            run([str(replay)], folder, args.timeout,
                env | {"NACL_STRESS_REPLAY": side, "NACL_STRESS_REPORT": str(report_path)})
        traces = {}
        for side in ("fast", "naive"):
            for path in sorted((work / side).glob("*.json")):
                data = json.loads(path.read_text())
                if isinstance(data, dict) and isinstance(data.get("events"), list):
                    traces.setdefault(path.name, []).append(path)
        for index, (name, paths) in enumerate(sorted(traces.items())):
            output = f"trace-{index}.html"
            run([sys.executable, str(repo / "tools/local_trace/viewer.py"),
                 *map(str, paths), "-o", str(work / output)], work, 30, env)
            links.append((name + " (" + ", ".join(p.parent.name for p in paths) + ")", output))
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        replay_error = str(error)
        print("Replay unavailable:", error, file=sys.stderr)
    output = work / "comparison.html"
    import shlex
    reproduce = shlex.join([sys.executable, str(Path(__file__).resolve()), str(source),
                            "--repo", str(repo), "--nim", args.nim,
                            "--replay-report", str(report_path),
                            *[item for value in args.define for item in ("--define", value)]])
    report_html(report, links, output, reproduce, replay_error)
    print("Comparison:", output, flush=True)
    if not args.no_open:
        if sys.platform == "darwin":
            run(["open", str(output)], work, 15)
        else:
            run(["xdg-open", str(output)], work, 15)
    if replay_error:
        raise RuntimeError("comparison saved; replay unavailable")


if __name__ == "__main__":
    def interrupt(_signal, _frame):
        raise KeyboardInterrupt
    signal.signal(signal.SIGTERM, interrupt)
    try:
        main()
    except KeyboardInterrupt:
        raise SystemExit("Stress preview interrupted")
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
        raise SystemExit(f"Stress preview failed: {error}")
