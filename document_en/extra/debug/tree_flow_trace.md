# Experimental tree and flow tracing

Import tree_trace or flow_trace and wrap calls with traceTreeFile(tree) or traceFlowFile(graph).
Compile with -d:naclTraceGraph. Without the define the body executes without the observation code.
Use explicit distinct JSON paths for multiple scopes. The existing local trace viewer supports the logs.
Tree metadata is captured after construction. HLD intervals are actual callback arguments; the viewer does not infer noncommutative results.
Dinic records source-reaching paths from its actual reverse-DFS stack. Residual changes remain the actual aggregated updates on recursion return. Use traceFlowCut on an explicitly computed cut.
Min-cost flow records CSR residual indices, computed reduced costs, potentials, and slope points. Existing input restrictions apply.
Nonbuilt-in numeric values are opaque. Limits are 250 metadata vertices/edges and 4000 events by default. Missing data is not a reconstructed state.
This is an isolated prototype; live tree-construction tracing, complete augmenting paths and logical comparison of multiple flow calls remain future work.

Euler Tour records its already constructed walk and intervals. Pass a previously computed diameter result to traceTreeDiameter, and pass already evaluated logical values to traceTreeCheckpoint(step,key,value). Use a stable tree variable or mutable flow graph.

queryDirected(u,v,identity,q,op,edge=false) uses q(l,r,reverse) to fold each interval in the specified direction and combines in u-to-v order. Legacy query is unchanged. The trace records actual interval and accumulator values for supported scalar, tuple and array elements, and opaque values for other types. Flow residual IDs distinguish real parallel and antiparallel edges. MCF records marginal costs and slope points.
