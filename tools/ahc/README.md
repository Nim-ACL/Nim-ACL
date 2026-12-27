# Local AHC experiments

The tools run on macOS/Linux and Python 3.11+, using only the standard library. No solver must use the Nim annealing implementation. An experiment is a sequential, bounded collection of independently launched programs. The external scorer reads the input and the solver's output and writes `{"score": ...}` to stdout. Integer/decimal score text is preserved; `score_regex` with exactly one captured value is also supported for a solver-reported score (not independently validated).

```json
{
  "direction": "minimize",
  "solver": ["/absolute/path/solver", "{seed}", "{param.start}"],
  "scorer": ["python3", "/absolute/path/scorer.py", "{input}", "{output}"],
  "artifacts": ["/absolute/path/solver.nim", "/absolute/path/scorer.py"],
  "baseline": {"start": 200},
  "grid": {"start": [100, 200, 400]},
  "train": {"inputs": ["train.in"], "seeds": [11, 42]},
  "selection": {"inputs": ["selection.in"], "seeds": [7, 73]},
  "holdout": {"inputs": ["holdout.in"], "seeds": [97, 123]},
  "selection_top": 2, "timeout": 10, "jobs": 1, "max_runs": 100
}
```

Each argument placeholder must occupy the entire argument. The solver additionally receives `NACL_AHC_SEED` and `NACL_AHC_PARAMETERS` (JSON object). This supports the optional Nim `experimentParameter`/`experimentSeed` templates, CLI flags or a handwritten adapter. Ordinary builds need no experiment environment. `candidates` may replace `grid` with explicit dictionaries to enforce coupled constraints, including probability normalization. A `baseline` is always collected. Case paths are relative to the JSON file. Default validation requires disjoint input content across phases. If necessary, `disjoint_cases: false` allows different seeds on the same input; identical input/seed pairs may never overlap.

```
python3 tools/ahc/tune.py batch experiment.json output-batch
python3 tools/ahc/tune.py run experiment.json output-tuning
python3 tools/ahc/tune.py run experiment.json output-tuning --resume
python3 tools/ahc/tune.py report output-tuning
python3 tools/ahc/tune.py trace annealing.trace.json
python3 tools/ahc/tune.py profile annealing.profile.json
python3 tools/ahc/tune.py temperature worsening-magnitudes.json 0.5
python3 tools/ahc/tune.py view first.trace.json second.trace.json --output comparison.html
```

`batch` evaluates all configured candidates on `train`. `run` ranks candidates by within-block mean rank, re-ranks the shortlist on the optional separate `selection`, and evaluates only the frozen winner and baseline on `holdout`. Failed configs cannot win; failure of the training/selection baseline prevents selection and records the failure. Baseline ties break by configuration order. `best_parameters.json` preserves the winning dictionary. Relative gain is signed for improvement and divided by the absolute baseline, absent for baseline zero. Statistics are descriptive, not proof of a performance or causal effect. Fixed time and fixed iteration budgets are application-defined, record them in `budget` and the build metadata. CPU times are sequential child CPU time; wall times include process launch. Per-neighborhood CPU/wall costs are only those explicitly sampled by the solver. Do not compare observed time budgets to ordinary scores.

A result directory is exclusive. Interruption preserves completed result files; resume verifies the configuration, inputs, declared executable/artifact hashes, and tool code, verifies completed artifacts, and reuses them. An interrupted partial directory is renamed before retry. Failed completed runs are retained. Do not modify declared inputs or binaries while running. Use a new experiment for changed settings. Logs, inputs, outputs, independent scores and HTML are in the result tree. `metadata.json` includes platform and file hashes; specify compiler/commit/flags in `build_metadata` and include scripts and source files in `artifacts`.

## Optional Neovim trial

Put `main.ahc.json` beside `main.nim`. If desired add a `build` argv array using `{source}`, `{binary}`, `{cache}` placeholders (which can occur inside an argument such as `--out:{binary}`). Set `solver` to `["{binary}"]` or your prebuilt executable. For a source compiled with `-d:naclAhcExperiment`, no extra argument placeholders are required. Use `--path` to point to the desired checkout. A new build uses an isolated cache and executable. Resume reuses the exact binary; changing it is rejected.

Source `tools/ahc/ahc_preview.vim` in a trial session. If the keys are free, `,b` starts a batch and `,p` starts tuning in the background; existing mappings have priority. `:NaclAhcStop` stops the active job, `:NaclAhcResume` resumes it in the same session, `:NaclAhcReport` opens the completed HTML. Unsaved buffers are not written by this runner. The result directory defaults to `~/.local/state/nacl-ahc`; use `g:nacl_ahc_results_dir` to choose a different location. Across sessions use the stored paths with `preview.py <mode> <source> <sidecar> <output> --resume`. Existing `,s` and `,d` remain the correctness and single-trace tools.
