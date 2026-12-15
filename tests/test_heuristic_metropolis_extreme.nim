import std/random
import atcoder/extra/heuristic/[acceptance, sampling]
var rng = initRand(91)
var control = initRand(91)
doAssert not acceptsMetropolis(-1.0e308, 1.0e-308, rng)
discard uniform01(control)
doAssert next(rng) == next(control)
echo "METROPOLIS_EXTREME_OK"
