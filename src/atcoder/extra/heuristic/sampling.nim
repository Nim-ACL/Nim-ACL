## Sampling helpers using an explicit std/random.Rand owned by the caller.
## Determinism assumes the same Nim RNG implementation and same call sequence.

import std/[random, math]

proc finiteWeight(value: float): bool {.inline.} =
  classify(value) notin {fcNan, fcInf, fcNegInf}

proc uniform01*(rng: var Rand): float {.inline.} =
  ## A 53-bit uniform variate in [0,1), including 0 and excluding 1.
  float(next(rng) shr 11) * (1.0 / 9007199254740992.0)

proc chooseWeighted*(rng: var Rand; weights: openArray[float]): int =
  ## O(number of weights). Zero weights are never selected. Normalize by the
  ## largest weight so several large finite weights cannot overflow the sum.
  ## Very small relative weights may underflow to zero in floating point.
  if weights.len == 0:
    raise newException(ValueError, "weights must not be empty")
  var maximum = 0.0
  for weight in weights:
    if not finiteWeight(weight) or weight < 0.0:
      raise newException(ValueError, "weights must be finite and nonnegative")
    maximum = max(maximum, weight)
  if maximum == 0.0:
    raise newException(ValueError, "at least one weight must be positive")
  var total = 0.0
  var lastPositive = -1
  for i, weight in weights:
    let scaled = weight / maximum
    total += scaled
    if scaled > 0.0:
      lastPositive = i
  let target = uniform01(rng) * total
  var cumulative = 0.0
  for i, weight in weights:
    cumulative += weight / maximum
    if weight > 0.0 and target < cumulative:
      return i
  # Guard only against summation/product rounding, never select a zero weight.
  lastPositive

type PreparedWeights* = object
  cumulative: seq[float]
  total: float
  lastPositive: int

proc prepareWeights*(weights: openArray[float]): PreparedWeights =
  ## O(k) time and space. Rebuild only after changing weights.
  var maximum = 0.0
  for weight in weights:
    if not finiteWeight(weight) or weight < 0.0:
      raise newException(ValueError, "weights must be finite and nonnegative")
    maximum = max(maximum, weight)
  if maximum == 0.0:
    raise newException(ValueError, "at least one weight must be positive")
  result.cumulative = newSeq[float](weights.len)
  for i, weight in weights:
    let scaled = weight / maximum
    result.total += scaled
    result.cumulative[i] = result.total
    if scaled > 0.0:
      result.lastPositive = i

proc chooseWeighted*(rng: var Rand; weights: PreparedWeights): int =
  ## One draw and O(log k) lookup. Use the same rounding fallback as the
  ## direct overload: the last positive scaled weight, including tiny weights
  ## whose addition does not change the rounded cumulative sum.
  if weights.cumulative.len == 0:
    raise newException(ValueError, "weights must be prepared")
  let target = uniform01(rng) * weights.total
  var lo = 0
  var hi = weights.cumulative.len
  while lo < hi:
    let mid = lo + (hi - lo) div 2
    if target < weights.cumulative[mid]:
      hi = mid
    else:
      lo = mid + 1
  if lo == weights.cumulative.len: weights.lastPositive else: lo
