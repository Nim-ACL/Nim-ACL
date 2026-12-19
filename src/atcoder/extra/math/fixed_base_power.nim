type
  FixedBasePowers*[T] = object
    digits: seq[seq[T]]
    identity: T
    bound: uint64
    windowBits: int

proc initFixedBasePowers*[T](base, identity: T; maxExponent: uint64;
                             windowBits = 8): FixedBasePowers[T] =
  ## Requires associative multiplication and a two-sided identity.
  ## Multiplication must preserve the stored values.
  mixin `*`
  if windowBits notin 1..12:
    raise newException(ValueError, "windowBits must be in 1..12")
  result.identity = identity
  result.bound = maxExponent
  result.windowBits = windowBits
  let radix = 1 shl windowBits
  var
    shiftBase = base
    remaining = maxExponent
  while remaining != 0:
    let length = int(min(remaining, uint64(radix - 1))) + 1
    var current = newSeq[T](length)
    current[0] = identity
    for i in 1..<length:
      current[i] = current[i-1] * shiftBase
    remaining = remaining shr windowBits
    if remaining != 0:
      shiftBase = current[^1] * shiftBase
    result.digits.add(move(current))

proc pow*[T](table: FixedBasePowers[T]; exponent: uint64): T =
  mixin `*`
  if table.windowBits == 0 or exponent > table.bound:
    raise newException(ValueError, "invalid fixed-base table or exponent exceeds bound")
  let mask = (1'u64 shl table.windowBits) - 1
  var remaining = exponent
  result = table.identity
  for digit in table.digits:
    if remaining == 0: break
    let index = int(remaining and mask)
    if index != 0:
      result = result * digit[index]
    remaining = remaining shr table.windowBits
