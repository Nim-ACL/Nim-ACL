# Segment Tree operation tracing

Import atcoder/extra/debug/seg_trace and wrap operations on an initialized ordinary Segment Tree with traceSegFile(tree). Compile with -d:naclTraceDS or -d:naclTraceAll. Disabled tracing removes all observation code. The usual stdout is preserved; seg.trace.json can be converted to HTML with tools/local_trace/viewer.py.

The events cover set/get/prod/all_prod/max_right/min_left, actual node reads and writes, half-open intervals, operands in their actual fold order, and the predicate decisions already evaluated by the boundary search. No additional op, identity, or predicate calls are performed. Built-in scalar values and simple tuple elements are displayed; arbitrary objects are opaque. The initial snapshot is limited to 128 nodes, and total events to 4000 by default, with missing records explicitly indicated.

Use a stable initialized tree for the scope. Reinitialization or relocation within a scope and combined physical state for several tree instances are outside this interface; use distinct trace files. Logical checkpoints compare outputs, while differences of physical state are observations and need not imply a wrong answer.
