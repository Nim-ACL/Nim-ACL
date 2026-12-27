import atcoder/extra/heuristic/experiment_parameters
var calls = 0
proc key(): string =
  inc calls
  "start"
let x = experimentParameter(key(), 3.0)
let n = experimentParameter("n", 4'i16)
let flag = experimentParameter("flag", false)
let choice = experimentParameter("schedule", "linear")
let seed = experimentSeed(42'i64)
when defined(naclAhcExperiment):
  doAssert calls == 1
  doAssert x in [3.0, 12.25] and n in [4'i16, -5'i16]
  doAssert choice in ["linear", "geometric"] and seed in [42'i64, 73'i64]
  if flag:
    doAssert x == 12.25 and n == -5 and choice == "geometric" and seed == 73
  var rejected = false
  try: discard experimentParameter("n", 1'u8)
  except ValueError: rejected = true
  doAssert rejected == flag
else:
  doAssert calls == 0 and x == 3.0 and n == 4 and not flag and choice == "linear" and seed == 42
echo "experiment parameters PASS"
