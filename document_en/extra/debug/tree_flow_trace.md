# Experimental tree and flow tracing

Import tree_trace or flow_trace and wrap calls with traceTreeFile(tree) or traceFlowFile(graph).
Compile with -d:naclTraceGraph. Without the define the body executes without the observation code.
Use explicit distinct JSON paths for multiple scopes. The existing local trace viewer supports the logs.
Tree metadata is captured after construction. HLD intervals are actual callback arguments; the viewer does not infer noncommutative results.
Dinic records reverse-DFS residual updates, not inferred complete augmenting paths. Use traceFlowCut on an explicitly computed cut.
Min-cost flow records CSR residual indices, computed reduced costs, potentials, and slope points. Existing input restrictions apply.
Nonbuilt-in numeric values are opaque. Limits are 250 metadata vertices/edges and 4000 events by default. Missing data is not a reconstructed state.
This is an isolated prototype; full tree-construction/diameter tracing, complete augmenting paths and logical comparison of multiple flow calls remain future work.
