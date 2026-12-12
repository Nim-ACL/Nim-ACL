discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/extra/numeric/[int128, int256]

let whole = fromUInt64Words(4, 3, 2, 1)
let lower = fromUInt64Words(2, 1)
let upper = fromUInt64Words(4, 3)
doAssert low128(whole) == lower and high128(whole) == upper
doAssert fromUInt128Halves(upper, lower) == whole
for i in 0..3:
  doAssert word64(whole, i) == uint64(i + 1)

const maxWord = high(uint64)
let negative = fromInt256Bits(maxWord, maxWord, maxWord, maxWord - 2)
doAssert low128(negative) == fromUInt64Words(maxWord, maxWord - 2)
doAssert high128(negative) == fromUInt64Words(maxWord, maxWord)
doAssert word64(negative, 3) == maxWord
doAssert asInt256(asUInt256(negative)) == negative
doAssert toInt256(-3'i64) == negative and toInt256(toInt128(-3)) == negative
doAssert toUInt256(lower) == fromUInt64Words(0, 0, 2, 1)
doAssert toInt(negative) == -3 and toInt32(negative) == -3
doAssert isZero(toUInt256(0'u64)) and isZero(toInt256(0'i64))
doAssert isNegative(negative) and not isNegative(toInt256(3'i64))
doAssert abs(negative) == toInt256(3'i64)

let highBit = toUInt256(1'u64) shl 255
let signBit = asInt256(highBit)
doAssert word64(highBit, 3) == (1'u64 shl 63)
doAssert (highBit shr 255) == toUInt256(1'u64)
doAssert (signBit shr 255) == toInt256(-1'i64)
doAssert (toInt256(1'i64) shl 255) == signBit
doAssert cmp(highBit, whole) == 1 and cmp(signBit, negative) == -1
doAssert (highBit and whole) == toUInt256(0'u64)
doAssert (highBit or whole) == (highBit xor whole)
doAssert (not highBit) == (highBit - toUInt256(1'u64))
doAssert (negative and toInt256(7'i64)) == toInt256(5'i64)
doAssert (negative or toInt256(2'i64)) == toInt256(-1'i64)
doAssert (negative xor toInt256(2'i64)) == toInt256(-1'i64)
doAssert (not negative) == toInt256(2'i64)
doAssert rotateLeft(highBit, 1) == toUInt256(1'u64)
doAssert rotateRight(toUInt256(1'u64), 1) == highBit
doAssert countLeadingZeroBits(highBit) == 0
doAssert countTrailingZeroBits(highBit) == 255
doAssert popcount(highBit) == 1

# (2^128 - 1)^2 = 2^256 - 2^129 + 1.
let m = toUInt256(fromUInt64Words(maxWord, maxWord))
let square = m * m
doAssert square == fromUInt64Words(maxWord, maxWord - 1, 0, 1)
doAssert square div m == m and square mod m == toUInt256(0'u64)
doAssert floorDiv(negative, toInt256(2'i64)) == toInt256(-2'i64)
doAssert floorMod(negative, toInt256(2'i64)) == toInt256(1'i64)

var u = toUInt256(maxWord)
inc(u)
doAssert word64(u, 1) == 1 and word64(u, 0) == 0
dec(u)
u += toUInt256(1'u64)
u *= toUInt256(3'u64)
u -= toUInt256(1'u64)
doAssert word64(u, 1) == 2 and word64(u, 0) == maxWord
var s = negative
inc(s)
dec(s)
s += toInt256(7'i64)
s *= toInt256(-2'i64)
s -= toInt256(1'i64)
doAssert s == toInt256(-9'i64)
