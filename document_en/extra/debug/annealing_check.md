# Annealing delta and rollback validation

`checkAnnealingMove` validates one proposal using an independent total score, a delta, apply and undo callbacks. A kept proposal remains applied; a rejected proposal is undone and checked. Repeated calls validate a sequence. Discard a state after a reported failure.

The snapshot callback must provide an independently owned representation of all relevant logical state and caches. Optional validity, score comparison and snapshot comparison callbacks support tolerances and alternative logical representations. Built-in integer addition is checked before apply; unsigned scores cannot represent negative deltas.

Use the API inside a `debugCase` fast solver and a `moveOK` reference result to reuse existing input shrinking, replay and comparison HTML. This is an explicit offline validator. Keep its use under a compile-time debug condition when writing a contest solution.

[Registration helpers for delta and fused updates](annealing_debug_case.html)
