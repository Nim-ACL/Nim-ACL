# Annealing search history

Wrap a search loop with `traceAnnealingFile(log)` and call `sampleAnnealing(log, elapsedMs, current, best, temperature, neighborhood, accepted, improved, worsened, newBest)` once per proposal. Improved and worsened describe the proposal compared with the previous score, independently of acceptance.

`traceAnnealingFile(log, path, limit, every)` customizes the file, event cap and sampling interval. The first and every Nth proposal are recorded; intervening proposals contribute to cumulative counts. The final proposal may be unobserved. `annealingSnapshot(log, label, stateString)` explicitly records an application-specific state.

Enable with `-d:naclTraceGraph` and use the common HTML viewer. Disabled tracing removes observation calls and their arguments. Enabled tracing can change the iteration count of a timed search. Use fixed iteration counts for semantic comparisons and multiple seeds for performance comparisons.

The optional `gain` is a float oriented so positive means improvement. Accepted gains are accumulated per neighborhood, with observation coverage and overflow flagged. Aggregates are approximate; omitted or non-finite gains are unobserved. Clock and score expressions are evaluated only for a recordable sample. Use a bounded set of neighborhood labels.

The tracer works with handwritten searches. It does not import `annealing` or require an annealing score object. Pass existing scores, temperature and outcomes without changing the original acceptance or RNG.
