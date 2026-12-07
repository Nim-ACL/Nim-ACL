# Generate solution routines and compare output

`solveProc` packages a solution body into a named routine returning captured text. The implementation recognizes the sections `Check`, `Naive`, `Test` and `Generate`.

## Reading the existing implementation

A declaration beginning with `solveProc solve(n: int):` puts its body into the generated routine. A parameter `output_stdout` controls stdout emission. For output comparison alone, use `compare_answer_string(s, t, error)`. The default NaN compares complete strings. A supplied tolerance compares lines and tokens, using a tolerance for tokens parsed as numbers. Capture and comparison cost depend on output length. The solution’s own complexity depends on the user algorithm.

## Verification scope

This macro is frozen. This reference was checked against the source. Expansion and execution were skipped. For simple contest input, see [the contest header](../../header.html). For query output, see [solveInteractive](interactive.html).

For a runnable example of ordinary contest I/O, see the [basic header](../../header.html). This page does not provide a standalone example for the frozen macro.

The related reference below may have different prerequisites or a different API. [basic header](../../header.html)
