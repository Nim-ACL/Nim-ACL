import std/[math, random]
import atcoder/extra/heuristic/[acceptance, temperature, sampling]

proc mustReject(operation: proc() {.closure.}) =
  var rejected = false
  try: operation()
  except ValueError: rejected = true
  doAssert rejected

mustReject(proc() = discard objectiveGain(-1.0e308, 1.0e308, maximize))
mustReject(proc() = discard objectiveGain(1.0e308, -1.0e308, minimize))
mustReject(proc() = discard objectiveGain(1.0e308, -1.0e308, maximize))
mustReject(proc() = discard objectiveGain(-1.0e308, 1.0e308, minimize))
mustReject(proc() = discard temperatureFromLoss(1.0e308, 0.9999999999999999))
var rng = initRand(91)
var control = initRand(91)
# A tiny positive temperature is a valid domain, even when the ratio overflows.
doAssert not acceptsMetropolis(-1.0e308, 1.0e-308, rng)
discard uniform01(control)
doAssert rand(rng, 1000000) == rand(control, 1000000)
echo "FLOAT_DOMAINS_OK"
