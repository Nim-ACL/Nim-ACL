## Small acceptance primitives for maximization and minimization searches.
## All numeric arguments must be finite. A positive gain always means better.
## No random number is consumed for a non-worsening Metropolis move or for
## a zero-temperature rejection. These are research-candidate APIs.

import std/math
import std/random
import atcoder/extra/heuristic/sampling

type
  ObjectiveDirection* = enum
    minimize, maximize

proc requireAcceptanceFinite(value: float; name: string) =
  if classify(value) in {fcNan, fcInf, fcNegInf}:
    raise newException(ValueError, name & " must be finite")

proc objectiveGain*(before, after: float;
                    direction: ObjectiveDirection): float =
  ## Convert two objective values into an oriented gain: positive is better.
  ## Raises ValueError if either score or their difference is not finite.
  requireAcceptanceFinite(before, "before")
  requireAcceptanceFinite(after, "after")
  template difference(): untyped =
    case direction
    of maximize:
      result = after - before
    of minimize:
      result = before - after
  when compileOption("infChecks"):
    # Checked Nim 1.6 reports negative infinity as FloatUnderflowDefect.
    # Preserve this API's ValueError contract without disabling FPU checks.
    try:
      difference()
    except FloatOverflowDefect, FloatUnderflowDefect:
      raise newException(ValueError, "objective gain must be finite")
  else:
    difference()
  requireAcceptanceFinite(result, "objective gain")

proc acceptsGreedy*(gain: float; acceptEqual = false): bool =
  ## Hill climbing. Neutral moves are rejected unless explicitly enabled.
  requireAcceptanceFinite(gain, "gain")
  result = gain > 0.0 or (acceptEqual and gain == 0.0)

proc acceptsMetropolis*(gain, temperature: float;
                        rng: var Rand): bool =
  ## Accept non-worsening moves; accept a worsening move with probability
  ## exp(gain / temperature). At temperature zero, reject worsening moves.
  ## A logarithmic comparison avoids evaluating exp for extreme ratios.
  ## Finite negative temperatures are invalid, rather than greedy mode.
  requireAcceptanceFinite(gain, "gain")
  requireAcceptanceFinite(temperature, "temperature")
  if temperature < 0.0:
    raise newException(ValueError, "temperature must be nonnegative")
  if gain >= 0.0:
    return true
  if temperature == 0.0:
    return false
  # (0,1] avoids ln(0) and avoids an artificial acceptance floor at u=0.
  # Like all finite-precision uniform draws, probabilities below the RNG's
  # resolution are approximated, not represented with arbitrary precision.
  let u = 1.0 - uniform01(rng)
  when compileOption("infChecks"):
    try:
      result = ln(u) < gain / temperature
    except FloatOverflowDefect, FloatUnderflowDefect:
      # Only the negative ratio can be infinite for these finite arguments.
      # Its Metropolis probability is zero; the RNG draw above is retained.
      result = false
  else:
    result = ln(u) < gain / temperature

proc acceptsTransition*[T: SomeInteger](before, after: T;
    direction: ObjectiveDirection; temperature: float; rng: var Rand): bool {.inline.} =
  ## Compare exact scores, then convert only the magnitude of a worsening move.
  ## Checked builds support both endpoints of each built-in integer type.
  let improvesOrTies = if direction == minimize: after <= before else: after >= before
  if improvesOrTies:
    return acceptsMetropolis(0.0, temperature, rng)

  template unsignedBits(value: T): uint64 =
    when T is SomeUnsignedInt: uint64(value)
    else: cast[uint64](int64(value))
  # Unsigned subtraction is modulo 2^64. The mathematical positive distance
  # between either two signed or two unsigned values fits in that width.
  let loss = if direction == minimize:
      unsignedBits(after) - unsignedBits(before)
    else:
      unsignedBits(before) - unsignedBits(after)
  acceptsMetropolis(-float(loss), temperature, rng)
