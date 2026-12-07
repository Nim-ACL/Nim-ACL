# 区間クエリの選び方

## 目的から選ぶ

| 目的 | ライブラリ | 選ぶ条件 |
|---|---|---|
| 一点加算・区間和 | [Fenwick Tree](../fenwicktree.html) | 可換な加算群。差を取る区間和には逆元が必要。 |
| 一点代入・区間集約 | [Segment Tree](../segtree.html) | 結合則と単位元。非可換演算も区間の順序を保つ。 |
| 区間更新・区間集約 | [Lazy Segment Tree](../lazysegtree.html) | 作用の合成順序とmappingの整合性を確認する。 |
| 更新なし・冪等な区間集約 | [Sparse Table](../extra/structure/sparse_table.html) | min/max等。同じ値を重複して集約できる演算。 |
| 更新なし・一般の区間集約 | [Disjoint Sparse Table](../extra/structure/disjoint_sparse_table.html) | 冪等性は不要。 |
| 先頭を除き、末尾に足す窓の集約 | [SWAG](../extra/structure/sliding_window_aggregation.html) | 区間の左右端が前へ進む場合。任意位置の変更は不要。 |
| 密な二次元の一点更新・矩形集約 | [DenseSegTree2D](../extra/structure/dense_segtree_2d.html) | 二次元版は可換モノイドを要求する。 |
| 疎な二次元の一点加算・矩形和 | [CompressedFenwickTree2D](../extra/structure/compressed_fenwicktree_2d.html) | 更新座標を先に登録する。 |
| 二次元の矩形加算・一点取得 | [CompressedDualFenwickTree2D](../extra/structure/compressed_dual_fenwicktree_2d.html) | 可換群。更新矩形を先に登録する。 |

## 同じ集約でも更新方法で選ぶ

- 数列が固定で、和のように二つのprefixの差を取れるなら累積和を使います。一点に差分を足す操作が加わる場合はFenwick木の `add(i, delta)` と `sum(l ..< r)` を使います。
- 各点を**置き換える**場合や逆元を持たない集約にはSegment Treeの `set` と `prod` を使います。区間全体の更新が必要ならLazy Segment Treeで、集約への作用と作用の合成も定義します。
- 静的な最小値ならSparse Tableの `prod(l ..< r)` を使います。更新がなく、結合的だが冪等でない演算ならDisjoint Sparse Tableの `prod(l, r)` を選びます。どちらも右端は含みません。
- 窓が末尾追加と先頭削除だけで動くなら、SWAGの `push`、`pop`、`fold_all` を使います。窓以外の任意区間に移るクエリはSegment Treeや静的表の方が自然です。

同じデータをランダムアクセスの区間和として更新する例と、順序を保つ窓として集約する例です。文字列連結は順序に依存するため、SWAGの左右が逆になる誤りを検出できます。実行時間は連結する文字数にも依存します。

```nim
import atcoder/fenwicktree
import atcoder/extra/structure/sliding_window_aggregation

var tree = initFenwickTree[int](4)
tree.add(1,3)
tree.add(3,5)
doAssert tree.sum(1 ..< 3) == 3
doAssert tree.sum(1 ..< 4) == 8

proc concat(a,b: string): string = a & b
proc emptyText(): string = ""
var window = initSlidingWindowAggregation(concat, emptyText)
window.push("ab")
window.push("c")
doAssert window.fold_all() == "abc"
window.pop()
window.push("d")
doAssert window.fold_all() == "cd"
```

## 前提条件と使い分け

添字は0始まりです。Nim-ACLのSegment Tree／Lazy Segment Treeでは `prod(l ..< r)` のように半開Sliceを渡します。閉区間 `l .. r` や末尾相対添字は個別仕様を確認してください。木の所有権やsnapshotは実装ごとに異なり、代入を永続化やdeep copyとみなしてはいけません。

更新のない数列で区間和だけなら累積和、更新が一点加算なら Fenwick 木が第一候補です。一点への代入や、順序を保つ行列積のような集約にはセグメント木を選びます。静的な最小値には Sparse Table、静的な一般のモノイドには Disjoint Sparse Table を使えます。どちらも前処理後は区間を定数回の演算で集約します。右端への追加と左端からの削除だけなら、SWAG の各操作は償却 O(1) 回の演算で済みます。Lazy Segment Tree は区間更新があり、集約値への作用と作用同士の合成を定義できるときに使います。

## 使用例と詳細仕様

各リンク先の最小例・型指定・計算量を参照してください。

[ライブラリ索引](../index.html)

[個数制約付きDPとAlien Trickの学習例](penalty_dp.html)

## 作用を設計する：区間アフィン変換・区間和

[AtCoder practice2 K](https://atcoder.jp/contests/practice2/tasks/practice2_k)では、
各要素への `x -> a*x+b` と区間和を扱います。集約値Sには和だけでなく要素数を保存します。
区間全体へbを加える効果は `b*len` になるためです。

```nim
import atcoder/[lazysegtree, modint]

type
  Mint = modint998244353
  S = tuple[sum: Mint, len: int]
  F = tuple[a, b: Mint]
proc op(x, y: S): S = (x.sum + y.sum, x.len + y.len)
proc e(): S = (Mint(0), 0)
proc mapping(f: F, x: S): S = (f.a * x.sum + f.b * Mint(x.len), x.len)
proc composition(newer, older: F): F =
  (newer.a * older.a, newer.a * older.b + newer.b)
proc id(): F = (Mint(1), Mint(0))

var tree = initLazySegTree[S, F](
  @[(Mint(1), 1), (Mint(2), 1), (Mint(3), 1), (Mint(4), 1)],
  op, e, mapping, composition, id)
tree.apply(1 ..< 4, (Mint(2), Mint(1)))
doAssert tree.prod(0 ..< 4).sum == Mint(22)
tree.apply(2 ..< 4, (Mint(3), Mint(4)))
doAssert tree.prod(0 ..< 4).sum == Mint(62)
doAssert tree.prod(2 ..< 2) == e()
```

`composition(newer, older)` は「古い作用の後で新しい作用を適用」です。
例では `2*x+1` の後に `3*x+4` を適用すると `6*x+7`、逆順では `6*x+9` です。
非可換な作用で順序を確認してください。Sの結合則・単位元、Fの合成・恒等作用に加え、
`mapping(f, op(x,y)) == op(mapping(f,x), mapping(f,y))` が必要です。
この例のa=0も代入作用として有効で、逆元は必要ありません。

構築O(N)、更新・集約O(log N)、記憶領域O(N)です。係数演算をO(1)としています。
`tests/documentation/range_affine_sum.nim` は同じ例に32回の更新と480個の
素朴配列との集約比較を加えています。これはローカルの使用例検証で、オンラインACや
Nim 1.6における全Monoid／2D APIの対応宣言とは区別します。
