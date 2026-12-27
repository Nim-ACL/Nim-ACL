# Offline experiment parameters

Use `let temperature = experimentParameter("temperature", 200.0)` or `randomize(experimentSeed(42'i64))` in an existing solver. Only `-d:naclAhcExperiment` reads `NACL_AHC_PARAMETERS` (a JSON object) and `NACL_AHC_SEED` (a signed 64-bit integer). Ordinary builds expand the calls to their default expressions. Neither the RNG nor the search loop is managed by the module.

Parameters support integers, floating-point values, booleans and strings. The default determines the return type. Integer values are limited to JSON's signed 64-bit representation and the target type's range. Missing keys use the default; type or range violations raise `ValueError`. The application validates problem-specific constraints such as positive temperatures and probability sums. Existing command-line parameter handling works equally well with the offline evaluator.
