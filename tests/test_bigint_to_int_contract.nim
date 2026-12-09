import atcoder/extra/math/bigint

# Use the native formatter as the independent input for the public conversion.
for value in [low(int), low(int) + 1, -1_000_000_000, -1, 0, 1,
              1_000_000_000, high(int) - 1, high(int)]:
  let decimal = system.`$`(value)
  let fromDecimal = initBigInt(decimal)
  doAssert fromDecimal.to_int() == value
  let fromNative = initBigInt(value)
  doAssert fromNative.to_int() == value
