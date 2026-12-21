import atcoder/extra/string/rolling_hash

const modulus = (1'u shl 61) - 1

proc multiply(a, b: uint): uint =
  var addend = a
  var multiplier = b
  while multiplier > 0:
    if (multiplier and 1'u) != 0:
      result = (result + addend) mod modulus
    addend = (addend + addend) mod modulus
    multiplier = multiplier shr 1

proc check(base: static[uint]) =
  let empty = initRollingHash("", base)[0 ..< 0]
  let one = empty & 1'u
  let values = [0'u, 255'u, modulus - 1, modulus, modulus + 1,
    high(uint) div 2, high(uint) - 1, high(uint)]
  for x in values:
    let residue = x mod modulus
    doAssert (empty & x).h.uint == residue
    doAssert (x & empty).h.uint == residue
    let append = (base + residue) mod modulus
    doAssert (one & x).h.uint == append
    var mutable = one
    mutable &= x
    doAssert mutable.len == 2 and mutable.h.uint == append
    doAssert (x & one).h.uint == (multiply(residue, base) + 1) mod modulus
    for y in values:
      let expected = (multiply(residue, base) + y mod modulus) mod modulus
      doAssert ((empty & x) & y).h.uint == expected
      doAssert (x & (empty & y)).h.uint == expected

check(37'u)
check(1_000_000_007'u)
check(modulus - 1)
