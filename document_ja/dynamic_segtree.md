# DynamicSegTree

一点更新・区間集約を行うSegment Treeです。`op`と`e`を**実行時の関数**として渡します。
長さは初期化時に固定されます。`dynamic`は演算の指定方法を表し、座標を追加できる疎な木という意味ではありません。

<a id="runtime-segtree-example"></a>

## 最小限の使用例 / Example

```nim
import atcoder/dynamic_segtree

proc add(a, b: int): int = a + b
proc zero(): int = 0
var st = initSegTree[int](@[1, 2, 3, 4, 5], add, zero)
doAssert st.prod(1..<4) == 9  # [1,4): 2+3+4
doAssert st.prod(1..3) == 9   # 同じSlice
st.set(2, 10)
doAssert st.get(2) == 10
doAssert st.all_prod() == 22
doAssert st.prod(2..<2) == 0  # 空区間
```

## import

```nim
import atcoder/dynamic_segtree
```

## コンストラクタ / Constructors

```nim
initSegTree[S](v: seq[S], op: proc(a, b: S): S, e: proc(): S)
initSegTree[S](n: int, op: proc(a, b: S): S, e: proc(): S)
```

列v、または長さnの単位元列から構築します。`n >= 0`、opの結合則、eの単位元則が必要です。
構築・メモリはO(max(1,n))。要素のコピーとop/eをO(1)とした計算量です。
木を使っている間、callbackの演算・単位元の意味を保ってください。

## set

`st.set(p, x)`は一点をxへ更新します。`0 <= p < n`、O(log n)。

## get

`st.get(p)`は一点の値を返します。`0 <= p < n`、O(1)。

## prod

`st.prod(l..r)`は**閉区間**、`st.prod(l..<r)`は**半開区間**を集約します。
Nimの`l..<r`が`l .. (r-1)`というSliceを作るため、両方使えます。

- 閉区間では`0 <= l <= r < n`。
- 半開区間では`0 <= l <= r <= n`。`l == r`は空区間でeを返します。
- 内部の条件は`0 <= p.a <= p.b+1 <= n`。O(log n)。
- 要素の順序を保つので、結合的であれば可換でなくても使えます。
- このmoduleの引数は`Slice[int]`です。他moduleの`^1`等の拡張を無条件に適用しません。

## all_prod

`st.all_prod()`は全体の集約をO(1)で返します。n=0ではeです。

## max_right / min_left

```nim
st.max_right(l: int, f: proc(s: S): bool): int
st.min_left(r: int, f: proc(s: S): bool): int
```

`max_right(l,f)`はfを満たす区間`[l,r)`の最大右端rを返し、
`min_left(r,f)`は`[l,r)`の最小左端lを返します。いずれも端点は0..nで、O(log n)です。
`f(e()) == true`、同じ入力へ同じ判定を返すことと、端点を伸ばす際の単調性が必要です。
例えば非負の和と上限判定は使えますが、負数が混ざる和には単調性があるとは限りません。

<a id="runtime-segtree-contracts"></a>

## 注意と使い分け / Contracts

[通常のSegTree](segtree.html)は演算を型へ静的に指定します。
この木は実行時callbackを保持します。速度差は使用型・callback・compilerに依存します。
区間更新には[LazySegTree](lazysegtree.html)、モノイド型の部品には
[Monoid SegTree](extra/structure/monoid_segtree.html)も比較してください。
既存APIの削除や名前の一律置換はしていません。

文字列結合等でop自体がO(1)でない場合、その費用を別途乗じてください。
スコア等が参照を持つ場合、要素の所有権・deep cloneは演算側の契約です。
[区間クエリの選択ガイド](guide/range_queries.html)と
[点加算・区間和](https://judge.yosupo.jp/problem/point_add_range_sum)も参照してください。
