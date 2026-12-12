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
