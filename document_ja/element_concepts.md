# 要素型の代数的要件 / Element Concepts

`RingElem`や`FieldElem`で、generic関数が必要とする演算を型検査します。
**演算の存在を調べる構造的なconceptであり、結合則、逆元の存在、modの素数性を証明しません。**

<a id="element-concepts-example"></a>

## 最小限の使用例 / Example

```nim
import atcoder/[element_concepts, modint]

proc quotient[T: FieldElem](a, b: T): T =
  a / b

doAssert quotient(6.0, 2.0) == 3.0
let a = modint998244353.init(6)
let b = modint998244353.init(2)
doAssert quotient(a, b).val == 3
```

分母が逆元を持つことは呼出し側の条件です。ゼロ除算を検査するAPIではありません。
完全な実行例は`tests/documentation/algebra_contracts.nim`に保存しています。
このtestはローカル統合用branchのファイルであり、公開masterに存在するとは限りません。

<a id="element-concepts-api"></a>

## API

| API | 検査する条件 |
|---|---|
| `HasInitInt` | `T.init(0)`を記述できる |
| `HasIntConverter` | `T(0)`を記述できる |
| `AdditiveGroupElem` | `x+y`、`x-y`、`-x`がT、上の整数構築のどちらかを満たす |
| `MultiplicativeGroupElem` | `x*y`、`x/y`がT、整数構築が可能 |
| `RingElem` | 加減乗・単項マイナスと`+=`、`-=`、`*=`、整数構築が可能 |
| `FieldElem` | `RingElem`に加えて`x.inv()`と`x/y`がT、`x/=y`を記述できる |
| `FiniteFieldElem` | `FieldElem`に加えて`T.mod`を記述できる |
| `hasInf` | `T(Inf)`を記述できる |

`HasInitInt`と`HasIntConverter`は構築式の存在を確認するだけです。
`FiniteFieldElem`も、有限性や`T.mod`の素数性・値域・返り値型を証明しません。
浮動小数点向けの`inv(a)`は`T(1)/a`、`T.init(a)`は通常の数値変換です。
`ATCODER_ELEMENT_CONCEPTS_HPP`はimportの重複を避けるguard定数です。

<a id="element-concepts-contracts"></a>

## 仕様・前提条件・計算量 / Contracts

- `int`は`RingElem`を満たしますが、通常の除算は同じ整数型へ閉じないため`FieldElem`ではありません。オーバーフローしない範囲は別途必要です。
- `float`は`FieldElem`を満たします。IEEE浮動小数点の丸め、非結合性、NaN/Infやゼロ除算の扱いはなくなりません。
- `modint998244353`だけでなく`StaticModInt[12]`も構造上`FiniteFieldElem`を満たします。mod12上の5は逆元を持ちますが、6は持ちません。体を必要とする消去法等へ合成数modを無条件に渡せません。
- 減算を持たないBoolean・min-plus等のsemiringを、`RingElem`へ無理に合わせません。演算と単位元を受け取れるライブラリでは、その既存の設定方法を選びます。
- conceptはコンパイル時の制約です。要素の演算自体の計算量、検査設定、コピー、数値安定性を変更するものではありません。

## 類似ライブラリとの使い分け / Related

[element concepts](element_concepts.html)は要素型の演算を確認します。
[Monoid](monoid.html)は演算・単位元・作用等をまとめ、Segment Tree等へ渡すための別の層です。
[Matrix](extra/math/matrix.html)や[FPS](extra/math/formal_power_series.html)の個別演算に必要な条件も確認してください。

関連学習: [区間クエリの使い分け](guide/range_queries.html)、
[AAL対応表](guide/atcoder_algorithm_lectures_coverage.html)。
