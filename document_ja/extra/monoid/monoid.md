# モノイド・群・作用を型でまとめる

演算と単位元を型へ結び付け、Segment Treeや2Dデータ構造へ渡します。既存の名前・演算順を保ちます。

## 最小実行例：区間加算と区間和

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/monoid/monoid
proc addInt(a, b: int): int = a + b
proc zeroInt(): int = 0
proc negateInt(x: int): int = -x
type
  Sum = MonoidOf(int, addInt, zeroInt)
  AddGroup = GroupOf(int, addInt, zeroInt, negateInt)
  SumLen = tuple[sum, len: int]
proc combine(a, b: SumLen): SumLen =
  (sum: a.sum + b.sum, len: a.len + b.len)
proc empty(): SumLen = (sum: 0, len: 0)
proc addRange(f: int; x: SumLen): SumLen =
  (sum: x.sum + f * x.len, len: x.len)
type
  Values = MonoidOf(SumLen, combine, empty)
  AddAction = ActedMonoidOf(Values, Sum, addRange)
doAssert Sum.op(2, 3) == 5 and Sum.e() == 0
doAssert AddGroup.inv(3) == -3
doAssert AddAction.mapping(7, (sum: 10, len: 2)) == (sum: 24, len: 2)
doAssert AddAction.composition(4, 5) == 9
let a: SumLen = (sum: 2, len: 1)
let b: SumLen = (sum: 5, len: 3)
doAssert AddAction.mapping(3, AddAction.op(a, b)) ==
  AddAction.op(AddAction.mapping(3, a), AddAction.mapping(3, b))
doAssert AddAction.mapping(3, AddAction.e()) == AddAction.e()
# Scalar x+f is not an action on scalar addition for range sums.
doAssert (2 + 5) + 3 != (2 + 3) + (5 + 3)
```

## 推奨APIと既存名

`MonoidOf(E,op,e)`、`GroupOf(E,op,e,inv)`、`ActedMonoidOf(MS,MF,mapping)`を使います。従来のMonoidType/ActedMonoidTypeも同じ型を作る既存入口です。名前付き宣言ならuseMonoid/useGroup/useActedMonoidも使えます。

```nim
useMonoid(NamedSum, int, addInt, zeroInt)
useGroup(NamedGroup, int, addInt, zeroInt, negateInt)
# 上のSum/AddGroupと同じ演算を別名のtagへまとめます。
```

タグから`value_type`, `op`, `e`, `inv`、作用タグから`S`, `F`, `mapping`, `composition`, `id`を呼びます。GroupOfは逆元を付けますが可換性までは要求・証明しません。

<!-- NIM_ACL_ACTION_MONOID_FACADE_START -->
## 作用の型parameter順序

公開のuseActionMonoidは**作用F、値S**の順です。

```nim
useActionMonoid(NamedAction, Sum, Values, addRange)
# 互換入口は値S、作用Fの順を維持します。
useActedMonoid(CompatAction, Values, Sum, addRange)
```

MF.opをcompositionとして使うため、MF.op(f,g)を「先にg、次にf」となるよう定義します。加算の例だけでは非可換な合成順を検証できないので、アフィン作用等では順序を明示してください。
<!-- NIM_ACL_ACTION_MONOID_FACADE_END -->

<!-- COMMUTATIVE-MONOID-DOC:BEGIN -->
## 可換性のtag

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/monoid/monoid
proc addInt(a, b: int): int = a + b
proc zeroInt(): int = 0
type CommutativeSum = CommutativeMonoidOf(int, addInt, zeroInt)
doAssert CommutativeSum.e() == 0
doAssert CommutativeSum.op(2, 3) == 5
```

既存型を包むCommutativeMonoidType、名前付きuseCommutativeMonoidもあります。逆元も必要な場合はCommutativeGroupOf/CommutativeGroupType/useCommutativeGroupを選びます。これらは利用者が保証する性質のtagであり、compilerによる数学的証明ではありません。
<!-- COMMUTATIVE-MONOID-DOC:END -->

## 代数的な条件・注意

Monoidではopの結合則とeの両側単位元、Groupではinvによる逆元が必要です。作用はidの恒等性、compositionとmappingの整合性、`mapping(f,op(x,y))=op(mapping(f,x),mapping(f,y))`を確認します。空区間・余白nodeへの作用も、利用する構造の契約に合わせて確認してください。conceptは呼出しと型を検査するだけです。

**スカラーの和に対するx+fだけでは、区間加算・区間和の作用になりません。** 旧例は型の委譲は示せてもこの法則を満たさないため、区間長lenを保持するSumLenへ訂正しました。len=0の単位元も正しく扱います。整数overflow、浮動小数点の丸め、参照payloadの外部変更は別に考慮します。

## 費用・使い分け・対応版

型の生成・選択はコンパイル時、各呼出しの費用は与えた演算次第です。tag自体に要素列や実行時の演算closureを保持しません。最適化・特殊化の費用まで一律0とは保証しません。単純な一点更新/区間積はACL形式のsegtreeでも十分です。作用、可換群、semiring/fieldは必要な演算が異なり、一つの契約へ無理にまとめません。

この最小例と可換tagの例はNim 2.2.4/2.2.10のC++/refc/checkedで通過しました。現行Nim 1.6.20ではmoduleのvalue_type照合が曖昧となり、import段階でcompile FAILします。既存baseline由来で、専用互換候補は部分改善のまま未統合です。1.6では標準segtree/lazysegtreeへ演算を直接渡す方法も検討してください。最小例の結果と全familyの対応は区別します。[バージョンの範囲](../../guide/version_compatibility.html) · [区間クエリの選び方](../../guide/range_queries.html) · [AAL対応表](../../guide/atcoder_algorithm_lectures_coverage.html)

`useMonoid` の単位元には、引数なしの関数か係数型の定数を渡せます。作用を構成する場合は、作用の合成側のMonoidにも同様に単位元を指定できます。
