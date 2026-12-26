# Local Lazy Segment Tree operation tracing

`atcoder/extra/debug/lazy_trace` is an operation observation module enabled by `-d:naclTraceDS` (or `-d:naclTraceAll`). See [Local stress testing and DP traces](./local_debug.html) for usage.

## Observation range

<!-- NIM_ACL_TUNING_PARAMETER: maxNodes -->

- **Meaning**: `maxNodes` in `traceLazyOperation(log, tree, step, maxNodes)` bounds the observed physical node index, using the tree's one-based indices.
- **Correctness**: the original operation still executes normally. The observation range does not change the tree result. Unobserved state or causal relationships are not guessed. Value formatting and copying must be free of side effects.
- **Too small**: deeper node updates may be unobserved. With zero, the adapter records operation-level events without observing nodes.
- **Too large**: observation is capped by the actual tree size, but observing more nodes increases formatting time and memory. The trace event limit applies independently.
- **Default**: this argument is required. Supply a nonnegative integer strictly less than `int.high`.
