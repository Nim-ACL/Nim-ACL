# Arbitrary-precision integers (BigInt)

Read decimal integers beyond fixed-width ranges and perform integer arithmetic.

## Minimal example

```nim
import atcoder/extra/math/bigint

let a = initBigInt("100000000000000000000")
doAssert $(a + initBigInt(2)) == "100000000000000000002"
doAssert $(a * initBigInt(-3)) == "-300000000000000000000"
```

## Contract and alternatives

Use `initBigInt` for decimal text, `$` for formatting, and the usual arithmetic operators. Addition and subtraction are linear in the number of base-10⁹ limbs. Small multiplication uses a direct limb product, while multiplication with more than 128 limbs on both sides uses [Convolution Int128](convolution_int128.html), whose v0.5.3 incorrect results were corrected in [the master fix](https://github.com/Nim-ACL/Nim-ACL/commit/81e8f9c477d4f0455ade439fd51d9d7fa9ac3af4). That commit also fixes native integer boundaries. BigInt has a known plain/embed expansion limitation; use bundle expansion. The example checks small limb counts. See [Int128](../numeric/int128.html) when a fixed-width bound is known.

The native integer constructor accepts signed minima and the full range of unsigned inputs. Use `to_int` only when the value fits Nim `int`, including `low(int)`.

## Canonical zero

Signed decimal zero and an empty magnitude use the same nonnegative zero. This keeps formatting, comparison and integer conversion consistent. Use bundle expansion for BigInt where plain or embed loses the Int128 module qualifier.

```nim
import atcoder/extra/math/bigint
let fromText = initBigInt("-000")
let fromLimbs = initBigInt(true, newSeq[int32]())
doAssert fromText == fromLimbs and fromLimbs.to_int == 0
doAssert $fromText == "0"
```
