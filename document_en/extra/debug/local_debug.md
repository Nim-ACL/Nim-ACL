# Local stress testing and DP traces

`atcoder/extra/debug/stress_test` generates arrays, permutations, byte
strings, labeled trees, simple graphs, and query sequences from an explicit
`Rand`. Array modes include constants, monotone sequences, repeats and
boundary values. Tree modes include uniform Prüfer trees, paths, stars and
recent-parent trees. A connected graph consists of a spanning tree and added
edges; the distribution on connected graphs is unspecified. Graph candidate
enumeration uses quadratic space. Edge count controls density, and the final
vertices can be isolated. DAG and bipartite modes preserve those constraints.

Use `stressTest(generator, fast, reference, seed=7)`. An optional comparison
returns the first difference label or an empty string on success. Use it for
tolerances or predicates for multiple valid answers. Failure JSON records
human-readable values, seed, the zero-based trial and timings. Replay using
the same generator, Nim environment and seed with `replayInput`. Run untrusted
or potentially nonterminating solver processes under an external timeout.


To compare runtime failures as well as values, optionally wrap each solver
with `captureTestOutcome(proc(): T = solve(input))`. The result has `ok`,
`value`, `exceptionName` and `message` fields. Two successful outcomes
compare their values; two failures compare exception type and message.
A shrink predicate can require the original exception type to remain.
Use checked builds with catchable panics; the wrapper catches ordinary
exceptions and selected checked defects. Unchecked memory access, process
termination and hangs require external isolation and supervision.

`shrink_case` tries chunk/element deletion and caller-defined value
simplifications. Strings shrink by byte deletion. Graphs support edge deletion
and vertex deletion with renumbering. Provide a validity predicate and a
predicate that reproduces the desired failure. The attempt budget bounds work
and the result has no global minimality guarantee.

`traceDP(log, dp)` traces statement-form assignments, additions, and
chmax/chmin and routine-based `.max=`/`.min=` assignments on explicit one- or two-dimensional cells. Each write gets its own
version. Direct reads record their observed source version and value. The
original chmax/chmin operation is invoked, including user-defined updates.
Instrumentation evaluates each destination index once for routine updates.
Templates, macros or ambiguous update operators execute unchanged and invalidate
tracked history, since they can evaluate their arguments differently. Value and
index formatting with `$` must have no side effects. Avoid RHS calls that reallocate the
DP storage, aliased or shadowed DP names, expression-form chmax/chmin and var
arguments. Expression-form updates run unchanged; invalidate the history before
subsequent traced accesses when they write DP state. Alias, routine and macro
internals are outside automatic tracking.
Use `traceUpdate` for explicit sources and `invalidateDP` for opaque writes.
Pass a reconstructed list of event IDs to `saveDOT` to highlight a solution
path. Modint values are displayed as residues without inferring reachability.

Compile with `-d:naclTraceDP` to use the recorder, JSON and DOT. The event
limit and key-prefix filter bound retained updates. With the define disabled,
the wrapper expands to its original body. Check the individual contest rules
when considering use during a contest.

Pass the caller-reconstructed event IDs to `saveExecution(path, chosen)` to display the explicit path in the local viewer. Other dependencies are observations, not automatically selected optimal transitions.

`traceDPFile(dp):` is a convenience for a complete DP block. It creates a
bounded recorder and writes `dp.trace.json` when the block finishes normally.
Without a tracing define the wrapper expands to its original body.

For compressed DP, use `checkpointDP(log, step, key, value)` after a logical
transition or phase. The step is an integer chosen by the caller, and the key
identifies the logical state across implementations. The viewer compares unique
shared `(step, key)` pairs in step/key order, reports missing and duplicate
observations independently, and links a mismatch to the recorded event time.
Checkpoints store the displayed value, with a separate count limit equal to the
update limit. Supply side-effect-free expressions and value formatting that
uniquely represents the values of interest. A checkpoint expression is omitted
entirely when tracing is disabled. Opaque or aliased writes still require explicit
history invalidation. Explicit checkpoints compare logical states across implementations.

For a row of compressed DP, `checkpointDPRow(log, step, dp)` records all
zero-based positions with keys `"0"`, `"1"`, and so on. Use an identical
step and optional string prefix in each implementation (including a full DP
row in a reference implementation). The call is removed when tracing is off.
The viewer compares the selected execution against each other execution; a
missing or duplicated checkpoint in a third execution does not hide a valid
mismatch. Comparison counts refer to execution pairs and logical states.
Physical-key comparisons remain separate.

For one-dimensional storage, combine an existing traced body and the row
observation using `traceDPRow(log, step, dp): ...`. The step is evaluated
once after normal completion of the body, and is not evaluated with tracing
off. For a 2D reference or separate rolling arrays, add a row checkpoint
with an explicit physical prefix such as `physicalPrefix="[2]["` or
`physicalPrefix="even["`. Logical keys are independent of physical keys.

A checkpoint can optionally associate with a traced cell through the
`physicalKey` or `physicalPrefix` argument. The viewer links to the last
observed write of that cell at the checkpoint's time, not to the last
unrelated update of the row. Initial, unrecorded and unmapped values are
labelled separately. The link is an observation, not proof of causation.
Opaque mutations or aliasing require explicit invalidation; skipped writes
invalidate the affected retained cell. Side-effectful observation arguments
and string conversion remain outside the trace contract.


To observe a proposed value explicitly, wrap the entire value expression on
an instrumented update in `candidateDP`, for example
`chmax(dp[w], candidateDP(dp[w-weight] + value))`. The expression is evaluated
once and the original update routine is called. Use an ordinary, independently
typed value expression with a side-effect-free `$`; the marker is unsuitable for
expressions relying on contextual conversion, var/lent identity or special move
semantics. Outside a supported update or when tracing is disabled the marker
expands to its argument. The viewer displays the source statement, proposed
value when observed, and whether the displayed value changed. A change alone
does not establish which branch or transition a user-defined routine selected.

Direct nested single-index accesses such as `dp[i][j][k]` are recognized at any depth. For three or more indices, the viewer shows a filterable state list. The existing value, index, alias and storage-lifetime restrictions apply at every depth.

`traceDPChoice(log, dp, accepted):` surrounds one supported update whose actual decision is available to the caller. If exactly one update is recorded without omission, the side-effect-free decision expression is observed immediately afterwards. This distinguishes accepting a tie from rejecting a proposal with an unchanged value. Omitted observations never annotate earlier updates. When disabled, the wrapper expands to the original statement and does not evaluate the decision expression.

The viewer supports dimension filtering using an index pattern such as `1,*,3`, where `*` and empty fields are wildcards. The state list displays at most 200 matching states per page, with navigation and a total count. All retained events remain available for selecting a state. Set a recording limit separately when collecting large traces.

`traceDPSelect(log, dp, accepted):` applies to a selection update that installs the exact candidate on acceptance or retains the prior value on rejection. Mark the whole candidate with `candidateDP` and provide the actual decision. The recorder retains candidate read versions on acceptance and the prior value's version on rejection, separately from the full observed dependency list. Inconsistent displayed values leave selection provenance unknown. The viewer can follow these selected-value dependencies backwards until initial, unknown or unrecorded provenance. The caller guarantees the selection contract and the usual restrictions on aliasing, values and formatting still apply.

For multiple independent DP storage variables, pass a tuple of identifiers such as `traceDP(log, (even, odd)):`. Their keys are name-prefixed (`even[2]`, `odd[2]`), and observed reads can link writes across arrays. The same argument form works with `traceDPFile`, `traceDPChoice` and `traceDPSelect`. Use consistent array names and spelling within one recorder. Aliased storage, storage swaps or reallocation, and shadowing retain the existing explicit-invalidation restrictions. Dimension and text filters also work with array-prefixed keys.

For an opaque write whose affected namespace is known, `invalidateDP(log, "even")` invalidates earlier versions of that named array while retaining other arrays' histories. If storage aliases other tracked names, invalidate every affected namespace or use `invalidateDP(log)` for all histories. These calls are erased when tracing is disabled.

For large DP traces, `initDPTrace(limit=1000, prefix="even[", axes="*,3", firstUpdate=10, lastUpdate=200)` narrows recording. The axis pattern matches leading indices, with `*` and empty fields as wildcards. Update numbers are one-based attempts recognized by the recorder. Earlier omitted writes make provenance unknown. The viewer reports when the recording limit has been reached. Checkpoints retain their independent count limit and are not restricted by the update window.

## Lazy Segment Tree operation observations (prototype)

`atcoder/extra/debug/lazy_trace` is an independent adapter enabled by
`-d:naclTraceDS`. It observes the existing physical `d` and `lz` arrays
before and after one operation, without changing the tree implementation.

Use `traceLazyOperation(log, tree, step, maxNodes):` around the original
operation statement. For an already computed query result, use
`checkpointOperation(log, step, "sum", answer.sum)`. Save the existing
execution trace and open it with the same viewer. The step is a unique
logical operation number. The node bound is a physical index cutoff.

The tree and log arguments must be variable names. Observation requires
side-effect-free value formatting and copying. The tree and log must not
be unexpectedly changed through aliases during the wrapped operation.
Escaping declarations, return and break are outside the supported scope.
The before/after node observations do not record the internal ordering of
pushes or prove causal dependencies. The disabled adapter expands to the
original operation and does not evaluate the observation arguments.

### Internal operation observations (extended prototype)

Within the same `traceLazyOperation` scope, the adapter records actual
push, mapping, composition, pull and tag reset operations and normalized
half-open ranges. It does not call extra tree queries or user operations.
The scope targets the same tree variable and is restored on exceptions.

The viewer shows physical node intervals and highlights overlap with the
operation range. Executions with the same operation key, statement and
internal event sequence can be compared at their first observed internal
difference. Missing or different event sequences are not matched by guess.
The observation is not a proof of mathematical causality.

`atcoder/extra/debug/lazy_laws` adds `diagnoseLazyAction` and
`shrinkLazyActionFailure`, using the existing finite-sample algebra check
and shrinker. Diagnostics distinguish value and action monoid failures.
The shrinker preserves the first failed law; optional simplifiers must
preserve the valid domain. Neither finite-sample checking nor shrinking
establishes a mathematical proof or global minimality.

### Graph search (prototype)

Import `atcoder/extra/debug/graph_trace`, wrap the search in
`traceGraphFile(g):`, and compile locally with `-d:naclTraceGraph`.
Without that flag, the body is retained and trace statements are erased.
BFS, Dijkstra, 0-1 BFS, and Bellman-Ford already expose observed search events.
Use `graphFinal(log, v, graphDistance(d[v]))` for explicit logical distance
checkpoints, with `true` as the second argument to `graphDistance` for BFS.
Use `graphTarget` and `graphPath` to record a target and a path already
recovered by the algorithm, for finite reachable vertices only.

Run `python3 tools/local_trace/viewer.py dp.trace.json -o graph.html`
for an offline graph, timeline, queue observations, and history.
Comparison uses distance checkpoints; distinct equal-cost paths are valid.
Contiguous integer vertex IDs and pure string formatting are assumed. Weighted graphs with custom ID mappings require explicit observations. Only materialized
adjacency is inspected automatically; implicit neighbor callbacks are never
replayed. Use explicit observations for custom algorithms such as DFS.
Identical parallel edges and heap-internal order are not individually tracked.
Truncation is reported, and drawing is capped at 60 vertices and 200 edges.

For large graphs, automatic topology observations use at most one quarter
of the event budget (up to 1000 entries). The remaining budget is available
for search events. The viewer supports a lower vertex-ID filter.

### Union Find (prototype)

With `-d:naclTraceDS`, wrap an operation with
`traceDSUOperation(log, dsu, "operation"):` from
`atcoder/extra/debug/dsu_trace`. The raw parent/size entries are observed
before and after without additional path compression. Negative entries
represent roots and negative component sizes. Full-array observation is
intended for small debugging inputs.

Use `checkpointDSU(log, dsu, step)` to compare partitions regardless of
representative choice or tree shape. Each component is labeled by its minimum
vertex without path compression. Physical parent entries remain observable.

### Fenwick Tree (prototype)

Import `atcoder/extra/debug/fenwick_trace` and use `-d:naclTraceDS`.
Wrap ordinary operations with `traceFenwickOperation(log, "add"):`.
Use `observeFenwick(log, tree)` for a direct initial storage snapshot.
Updates, prefix reads and accumulator changes are recorded; cell i (one-based)
covers the zero-based half-open interval [i-lowbit(i), i). Internal values
are shown in their actual storage representation. Logical original-array
values are not inferred; record known values with
`checkpointFenwick(log, step, key, value)`. Non-numeric internal values
are opaque; explicit logical checkpoints support numbers and strings.

Prefix accumulators have distinct keys from physical cells, and actual range
results are recorded. Unobserved updates are not reconstructed after truncation.

### File scopes for data structures

Import the corresponding `lazy_trace`, `dsu_trace` or `fenwick_trace`
module and wrap existing operations with `traceLazyFile(tree):`,
`traceDsuFile(uf):` or `traceFenwickFile(bit):`. Use `-d:naclTraceDS`
locally. Initialization, operation numbering and saving are automatic.
The default files are lazy.trace.json, dsu.trace.json and fenwick.trace.json,
with 4000 events per scope. An explicit second argument selects another
filename. Use distinct filenames for multiple targets; nested scopes of the
same kind temporarily select the inner target. Bind a stable storage variable
and initialize or reallocate it outside the scope.

Lazy traces observe actual apply/prod/get/set and max_right/min_left calls
using existing internal hooks, with up to 64 physical nodes. The automatic
formatter displays standard numeric/string-like types and tuple fields,
and leaves other types opaque instead of invoking custom formatting.
The detailed traceLazyOperation API retains its pure-formatting contract.
all_prod and direct storage mutations are outside automatic tracing.

Union Find observes merge/leader/same/size/groups, coalesces internal leader
calls, and compares canonical component labels without path compression.
Fenwick identifies the selected backing storage and observes add/sum.
Empty backing storage cannot be uniquely identified, so its automatic
operations are omitted. Original array values are never inferred.

Both enabled and disabled variants use the same lexical block.
Use explicit labels to escape an outer loop. Return and exception unwinding
restore the scope and save in finally; debug I/O can fail. Disabled builds
erase observation, file creation and evaluation of the trace target.

To leave event room for actual operations on large inputs, automatic DSU
snapshots record up to 64 entries and the initial Fenwick snapshot records
up to 1000 entries. Partial snapshots and omitted counts are explicit;
unobserved components and cells are not reconstructed.

## Infinity display

The shared HTML viewer has a per-run infinity display selector. Auto mode
uses numeric type hints from DP, graph and ordinary Segment Tree traces.
For signed integer types the thresholds are high div 2 and its negation;
unsigned integer types use the positive threshold only. Floating-point
Inf, -Inf and NaN are distinct. Tooltips and selected-state details
retain the raw recorded value.

For old logs without numeric hints, integer types are never inferred from
their values. Select a signed/unsigned integer width, floating-point,
a custom positive symmetric threshold, or raw display per run. Integer
and decimal threshold comparisons do not round through JavaScript Number.
Known text and composite values are not guessed to be numeric. Missing
observations remain distinct from infinity.

Hints and display transformations do not modify the recorded strings,
algorithm results, logical comparisons or shrinking. Values that both
render as infinity can still disagree in their original recorded values.
The generic stress report retains the actual input and output strings.

User-defined numeric types are not inferred automatically. Explicit profile
selection can format their scalar output.
