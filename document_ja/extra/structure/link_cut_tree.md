# 動的森のパス集約（Link-Cut Tree）

森の辺を追加・削除しながら、つながっている二頂点間のパスを集約します。辺が変わる場合に使います。固定した木のパスや部分木が対象なら [Heavy-Light Decomposition](../tree/heavy_light_decomposition.html) も参照してください。

## v0.5.3 のコンパイル失敗を再現する

この経路はv0.5.3ではノードの代入をコンパイルできません。木が固定なら [Heavy-Light Decomposition](../tree/heavy_light_decomposition.html) の例を使用できます。

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。

```nim
import atcoder/extra/structure/link_cut_tree

proc merge(a, b: int): int = a + b
var forest = initLinkCutTree(merge, 0)
let a = forest.alloc(2)
let b = forest.alloc(3)
let c = forest.alloc(5)
forest.link(a, b)
forest.link(b, c)

forest.evert(a)
forest.expose(c)
doAssert c.sum == 10
forest.evert(b)
forest.cut(c)
doAssert forest.get_root(a) != forest.get_root(c)
```

## 使い方と前提

`alloc(x)` で各頂点を作り、`link(child,parent)` で異なる木を結びます。結ぶ前に必要に応じて `evert(child)` で child を根にしてください。`cut(child)` は現在の根から見た child とその親の辺を外します。対象の辺が分かっている場合は親側を根にしてから切断できます。森に閉路を作らないこと、切る辺が現にあることが前提です。

同じ木のパス u→v を集約するには `evert(u)`、`expose(v)` の順で呼び、`v.sum` を読みます。必要なら `get_root` で連結を先に判定します。集約演算は結合的で、単位元が必要です。パスの向きに依存する演算には、反転に対応する関数も渡します。`link`・`cut`・`evert`・`expose` はsplayによる償却 O(log n)、頂点の保存領域は O(n) です。

検証問題は [頂点加算とパス和](https://judge.yosupo.jp/problem/dynamic_tree_vertex_add_path_sum) です。

[辺が変わるグラフと過去の連結性を扱うライブラリの選び方](../../guide/trees.html)

## 根付き問い合わせ

`get_root(x)` は現在の根付き木の根を返します。`get_kth(x,k)` は x を0番目として根方向に k 辺進んだ祖先を返し、範囲外では nil です。`lca(u,v)` は同じ木の最深共通祖先を、別の木では nil を返します。これらの修正版は Nim 1.6.20・2.2.4・2.2.10 のランダム動的森で確認しています。
