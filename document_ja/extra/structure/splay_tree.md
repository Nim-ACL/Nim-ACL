# 挿入・削除できる列の区間集約（Splay Tree）

列の途中で要素を挿入・削除し、その時点での並び順に沿って区間を集約します。要素数と添字を固定できる場合は、より単純な [Segment Tree](../../segtree.html) が使えます。森の辺を連結・切断する場合は [Link-Cut Tree](link_cut_tree.html) を参照してください。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/extra/structure/splay_tree

proc merge(a, b: int): int = a + b
var tree = initSplayTree(merge, 0)
tree.insert_index(0, 2)
tree.insert_index(1, 5)
tree.insert_index(1, 3)
doAssert tree.prod(0 ..< 3) == 10
tree.erase_index(1)
doAssert tree.prod(0 ..< 2) == 7
```

## 使い方と前提

集約つきの `initSplayTree(merge, identity)` に結合的な演算と単位元を渡します。`insert_index(i,x)` は位置 i の直前に挿入し、末尾への追加には現在の長さを指定します。`erase_index(i)` は有効な位置の要素を削除します。`prod(l ..< r)` の右端は含みません。読み取りでもsplayにより木の内部形状が変化します。

基本操作は償却 O(log n)、保存領域は O(n) です。反転や遅延更新が必要な場合は対応する型のコンストラクタを選び、演算・反転・更新を整合させます。掲載例はNim 2.2.4／2.2.10のrefc・ORCで実行済みです。Nim 1.6.20では、この集約procの型解決で失敗します。

## 引数なしのノード初期化

ゼロを受け付けるキー型では、所有する木の `initNode()` でキーがゼロの未挿入ノードを作れます。キーを明示するoverloadも利用できます。

```nim
import atcoder/extra/structure/splay_tree
var tree = initSplayTree[int]()
let first = tree.initNode()
tree.push_front_node(tree.root, first)
doAssert first.key == 0 and tree.toSeq() == @[0]
```
