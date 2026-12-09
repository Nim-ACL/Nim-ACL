import atcoder/extra/math/bigint

proc checkNative[T: SomeInteger](value: T) =
  let actual = initBigInt(value)
  # Ask the standard numeric formatter explicitly. The library converter
  # is also visible to overload resolution on older Nim.
  let expected = when T is SomeSignedInt: system.`$`(int64(value))
                 else: system.`$`(uint64(value))
  doAssert $actual == expected
  doAssert actual == initBigInt(expected)
  if value == T(0):
    doAssert not actual.neg

proc checkBounds[T: SomeInteger](_: typedesc[T]) =
  checkNative(low(T))
  checkNative(high(T))
  checkNative(T(0))
  checkNative(T(1))

checkBounds(int8)
checkBounds(int16)
checkBounds(int32)
checkBounds(int64)
checkBounds(int)
checkBounds(uint8)
checkBounds(uint16)
checkBounds(uint32)
checkBounds(uint64)
checkBounds(uint)
