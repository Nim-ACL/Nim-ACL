import std/strutils
import atcoder/extra/string/rolling_hash

const
  p = (1'u shl 61) - 1
  base = high(uint)-9
let h = initRollingHash(repeat(char(255), 3), base)
# (2^64-10) modulo (2^61-1) is p-2, so compute the reference via safe multiplication.
var expected = 0'u
for i in 0..<3:
  expected = (p - (2*expected mod p) + 255) mod p
doAssert h[0..<3].h.uint == expected

proc oracle(text: string, base: uint): uint =
  for c in text:
    var value = result
    var multiplier = base mod p
    result = uint(c)
    while multiplier > 0:
      if (multiplier and 1) != 0: result = (result + value) mod p
      value = (value + value) mod p
      multiplier = multiplier shr 1

proc check(base: static[uint]) =
  let text = repeat("\xff\x00\xfeabc", 19)
  let full = initRollingHash(text, base)
  let empty = full[0..<0]
  var appended = empty
  for c in text: appended &= c
  doAssert appended == full[0..<text.len]
  for l in 0..text.len:
    for r in l..text.len:
      let value = full[l..<r]
      doAssert value.h.uint == oracle(text[l..<r], base)
      doAssert (full[0..<l] & value).h.uint == full[0..<r].h.uint

check(p)
check(p + 1)
check(high(uint))
check(high(uint) - 9)
