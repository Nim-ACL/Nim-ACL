# Integrated local stress debugging

Import `atcoder/extra/debug/debug_case` inside `when defined(naclStress)`. Place the normal stdin entry point in the other branch.

```nim
proc solve(x: seq[int]): int =
  for a in x: result += a

when defined(naclStress):
  import atcoder/extra/debug/debug_case
  proc naive(x: seq[int]): int =
    for a in x: result += a
  proc generate(rng: var Rand): seq[int] =
    rng.randomArray(rng.rand(0..10), -10..10)
  debugCase(generate, solve, naive)
else:
  echo solve(@[1, 2, 3])
```

Solvers accept a single JSON-round-trippable value and return a JSON-round-trippable output. Package multiple arguments in a tuple or a thin adapter. Use fresh deterministic solver state; do not mutate shared input. A validator (`valid`) is required for constrained inputs. Structural shrinking covers int, string (bytes), sequences and tuples; supply `simpler` for domain-specific candidates. The optional comparator returns an empty string for agreement or a failure reason; shrinking preserves the reason by default. `formatInput` optionally renders actual problem stdin. Shrinking is bounded and does not guarantee a globally minimal input. Catchable fast-solver exceptions are reported; oracle exceptions and invalid generated inputs abort the test.

Run `python3 tools/local_trace/stress_preview.py main.nim --repo /path/to/Nim-ACL`. Options include `--seed`, `--trials`, `--attempts`, `--timeout`, `--no-open`, and `--replay-report`. The runner creates a fresh workspace per invocation, compiles with no tracing for the search, then replays the saved shrunk input in separate processes with tracing enabled. It verifies the replay outputs before linking trace HTML. Existing explicit checkpoints and file trace APIs can provide logical and physical observations. No internal cause is inferred from output or event order alone. The normal branch contains no executed stress code.

For Neovim, source `tools/local_trace/stress_preview.vim` in a trial session, optionally set `g:nacl_stress_repo`, then press `,s`. An existing mapping is retained. Unsaved buffers must be saved explicitly. The runner does not consume problem stdin, edit the source, or change editor configuration.
