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

Use `initBigInt` for decimal text, `$` for formatting, and the usual arithmetic operators. Addition and subtraction are linear in the number of base-10⁹ limbs. Small multiplication uses a direct limb product, while multiplication with more than 128 limbs on both sides uses [Convolution Int128](convolution_int128.html), which has known incorrect results. The example checks small limb counts. See [Int128](../numeric/int128.html) when a fixed-width bound is known.
