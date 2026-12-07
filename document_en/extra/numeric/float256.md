# 256-bit software floating point (Float256)

`Float256` represents the project’s binary256-style format with 237 bits of significand precision for normal values. It supports arithmetic, decimal text, conversion and inspection of special encodings.

## Minimal example

```nim
import atcoder/extra/numeric/float256

let x = parseFloat256("1.5")
let y = x * toFloat256(2.0)
doAssert y.toFloat64 == 3.0
doAssert nextUp(x).toShortestString != x.toShortestString
doAssert parseFloat256(x.toShortestString).sameBits(x)
```

## Usage and requirements

Use `parseFloat256` to read a decimal string directly into this format. Use `toFloat256` to widen an existing value. Widening preserves the value already rounded by the input format, so parse the original decimal text when those digits matter. The parser raises `ValueError` for malformed input. For bit-level work, use `fromBits`, `toBits`, `sameBits` and `classify`. Numeric equality and bit identity have different behavior for signed zero and NaNs.

The arithmetic uses fixed-size software representations. Parsing and formatting also depend on the text or requested output length. `toShortestString` gives decimal text intended for round-tripping in the same format. Converting the result to `float64` may lose precision or range. See [Float128](float128.html) for the other format.

## Import

```nim
import atcoder/extra/numeric/float256
```

## Public API

| Kind | Symbol | Source line |
|---|---|---:|
| `const` | `Float256ExponentBits` | 22 |
| `const` | `Float256FractionBits` | 23 |
| `const` | `Float256PrecisionBits` | 24 |
| `const` | `Float256ExponentBias` | 25 |
| `type` | `Float256` | 43 |
| `type` | `Float256Class` | 50 |
| `const` | `positiveZeroFloat256` | 59 |
| `const` | `negativeZeroFloat256` | 67 |
| `const` | `positiveInfinityFloat256` | 75 |
| `const` | `negativeInfinityFloat256` | 83 |
| `const` | `canonicalQuietNaNFloat256` | 91 |
| `const` | `canonicalSignalingNaNFloat256` | 99 |
| `func` | `fromBits` | 107 |
| `func` | `toBits` | 120 |
| `func` | `sameBits` | 135 |
| `func` | `signBit` | 144 |
| `func` | `biasedExponent` | 152 |
| `func` | `fractionHighBits` | 162 |
| `func` | `fractionWord2Bits` | 168 |
| `func` | `fractionWord1Bits` | 173 |
| `func` | `fractionLowBits` | 178 |
| `func` | `isZero` | 191 |
| `func` | `isSubnormal` | 197 |
| `func` | `isNormal` | 203 |
| `func` | `isInfinite` | 212 |
| `func` | `isNaN` | 219 |
| `func` | `isQuietNaN` | 226 |
| `func` | `isSignalingNaN` | 235 |
| `func` | `isFinite` | 244 |
| `func` | `classify` | 250 |
| `func` | `withSign` | 271 |
| `func` | `negateSign` | 291 |
| `func` | `nextUp` | 366 |
| `func` | `nextDown` | 389 |
| `func` | `copySign` | 412 |
| `func` | `totalOrder` | 449 |
| `func` | `nextAfter` | 531 |
| `func` | `totalOrderMag` | 556 |
| `func` | `zeroFloat256` | 565 |
| `func` | `infinityFloat256` | 573 |
| `func` | `toFloat256` | 805 |
| `proc` | `tryToUInt128` | 1053 |
| `proc` | `tryToInt128` | 1084 |
| `proc` | `tryToUInt256` | 1125 |
| `proc` | `tryToInt256` | 1156 |
| `func` | `toFloat32` | 1815 |
| `func` | `toFloat64` | 1838 |
| `func` | `toFloat128` | 2139 |
| `func` | ``-`` | 2897 |
| `func` | ``+`` | 2902 |
| `func` | ``*`` | 3064 |
| `func` | ``/`` | 3198 |
| `proc` | `tryParseHexFloat256` | 3244 |
| `proc` | `tryParseFloat256` | 3811 |
| `proc` | `parseFloat256` | 4109 |
| `func` | `toHexString` | 4135 |
| `func` | `toScientificString` | 4390 |
| `func` | `toShortestString` | 5425 |

## Verification

Related test contracts

- `tests/extra/numeric/float256_add_sub_contract.nim`
- `tests/extra/numeric/float256_binary_float_interop_contract.nim`
- `tests/extra/numeric/float256_core_layout_contract.nim`
- `tests/extra/numeric/float256_division_contract.nim`
- `tests/extra/numeric/float256_float128_interop_contract.nim`
- `tests/extra/numeric/float256_formatting_contract.nim`
- `tests/extra/numeric/float256_integer_conversion_contract.nim`
- `tests/extra/numeric/float256_multiplication_contract.nim`
- `tests/extra/numeric/float256_parsing_contract.nim`

## Source

- `src/atcoder/extra/numeric/float256.nim`
