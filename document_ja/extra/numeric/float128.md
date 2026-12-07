# 128ビットのソフトウェア浮動小数点数（Float128）

`Float128` はIEEE 754のbinary128形式で浮動小数点演算を行います。正規化数の仮数精度は113ビットです。十進文字列との変換、特殊値の分類、ビット列の操作も利用できます。平方根と融合積和も利用できます。

## 最小例

```nim
import atcoder/extra/numeric/float128

let x = parseFloat128("1.5")
let y = x * toFloat128(2.0)
doAssert y.toFloat64 == 3.0
doAssert nextUp(x).toShortestString != x.toShortestString
doAssert parseFloat128(x.toShortestString).sameBits(x)
```

## 使い方と前提

十進文字列は `parseFloat128` で直接読み込みます。すでに丸められた値を `toFloat128` で拡幅しても、丸めで失われた桁は戻りません。不正な書式は `ValueError` になります。`fromBits` と `toBits` でビット列を扱い、`classify` で特殊値を分類します。符号付きゼロやNaNを区別したい場合は数値比較とビット比較 `sameBits` を使い分けてください。

基本演算は固定幅のソフトウェア演算です。文字列変換は入力や出力の桁数にも依存します。`toShortestString` は同じ形式に読み戻すための十進表現を返します。`float64` に縮小すると精度や範囲を失う場合があります。別の精度が必要な場合は [Float256](float256.html) を参照してください。

## インポート

```nim
import atcoder/extra/numeric/float128
```

## 公開 API

| 種別 | シンボル | source line |
|---|---|---:|
| `const` | `Float128ExponentBits` | 15 |
| `const` | `Float128FractionBits` | 16 |
| `const` | `Float128PrecisionBits` | 17 |
| `const` | `Float128ExponentBias` | 18 |
| `type` | `Float128` | 28 |
| `type` | `Float128Class` | 33 |
| `const` | `positiveZeroFloat128` | 42 |
| `const` | `negativeZeroFloat128` | 45 |
| `const` | `positiveInfinityFloat128` | 48 |
| `const` | `negativeInfinityFloat128` | 51 |
| `const` | `canonicalQuietNaNFloat128` | 54 |
| `const` | `canonicalSignalingNaNFloat128` | 57 |
| `func` | `fromBits` | 60 |
| `func` | `toBits` | 64 |
| `func` | `sameBits` | 68 |
| `func` | `signBit` | 72 |
| `func` | `biasedExponent` | 75 |
| `func` | `fractionHighBits` | 78 |
| `func` | `fractionLowBits` | 81 |
| `func` | `isZero` | 87 |
| `func` | `isSubnormal` | 90 |
| `func` | `isNormal` | 93 |
| `func` | `isInfinite` | 97 |
| `func` | `isNaN` | 101 |
| `func` | `isQuietNaN` | 105 |
| `func` | `isSignalingNaN` | 109 |
| `func` | `isFinite` | 113 |
| `func` | `classify` | 116 |
| `func` | `withSign` | 133 |
| `func` | `negateSign` | 141 |
| `func` | `nextUp` | 175 |
| `func` | `nextDown` | 204 |
| `func` | `copySign` | 233 |
| `func` | `totalOrder` | 258 |
| `func` | `nextAfter` | 333 |
| `func` | `totalOrderMag` | 361 |
| `func` | `minimum` | 369 |
| `func` | `maximum` | 399 |
| `func` | `minimumNumber` | 429 |
| `func` | `maximumNumber` | 450 |
| `func` | `minimumMagnitude` | 471 |
| `func` | `maximumMagnitude` | 501 |
| `func` | `minimumMagnitudeNumber` | 531 |
| `func` | `maximumMagnitudeNumber` | 552 |
| `func` | `zeroFloat128` | 573 |
| `func` | `infinityFloat128` | 579 |
| `func` | `toFloat128` | 731 |
| `proc` | `tryToUInt128` | 1018 |
| `proc` | `tryToInt128` | 1045 |
| `proc` | `tryToUInt256` | 1081 |
| `proc` | `tryToInt256` | 1108 |
| `func` | `toFloat32` | 1390 |
| `func` | `toFloat64` | 1411 |
| `func` | ``-`` | 1805 |
| `func` | ``+`` | 1813 |
| `func` | ``*`` | 1823 |
| `func` | ``/`` | 1923 |
| `func` | ``==`` | 2054 |
| `func` | ``<`` | 2070 |
| `func` | ``<=`` | 2107 |
| `func` | `sqrt` | 2141 |
| `func` | `fusedMultiplyAdd` | 2236 |
| `func` | `toHexString` | 2435 |
| `proc` | `tryParseHexFloat128` | 2456 |
| `proc` | `tryParseFloat128` | 2839 |
| `proc` | `parseFloat128` | 3051 |
| `func` | `toScientificString` | 3213 |
| `func` | `remainder` | 3962 |
| `func` | `fmod` | 3965 |
| `func` | `toShortestString` | 4768 |

## 検証

関連する tracked test / contract:

- `tests/extra/numeric/float128_add_sub_contract.nim`
- `tests/extra/numeric/float128_bits_contract.nim`
- `tests/extra/numeric/float128_comparison_contract.nim`
- `tests/extra/numeric/float128_decimal_parser_contract.nim`
- `tests/extra/numeric/float128_division_contract.nim`
- `tests/extra/numeric/float128_downconversion_contract.nim`
- `tests/extra/numeric/float128_float_conversion_contract.nim`
- `tests/extra/numeric/float128_fma_contract.nim`
- `tests/extra/numeric/float128_hex_text_contract.nim`
- `tests/extra/numeric/float128_ieee_extra_contract.nim`
- `tests/extra/numeric/float128_ieee_packet_two_a_contract.nim`
- `tests/extra/numeric/float128_ieee_packet_two_b_contract.nim`
- `tests/extra/numeric/float128_integer_conversion_contract.nim`
- `tests/extra/numeric/float128_multiplication_contract.nim`
- `tests/extra/numeric/float128_scientific_formatter_contract.nim`
- `tests/extra/numeric/float128_shortest_contract.nim`
- `tests/extra/numeric/float128_sqrt_contract.nim`
- `tests/extra/numeric/float128_to_integer_conversion_contract.nim`
- `tests/extra/numeric/float256_float128_interop_contract.nim`

## ソース

- `src/atcoder/extra/numeric/float128.nim`
