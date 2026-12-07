# 二分木の走査と順位

左右の子と親を参照できる二分木で、中順の前後のノードや順位を求めます。自作の木で、探索結果から隣のノードへ移動したいときに使えます。

## 最小例

頂点2個の木を作り、中順では左のノードが根の直前になることを確認します。

```nim
import atcoder/extra/structure/binary_tree_node_utils

type Node = ref object
  l, r, p: Node
  cnt: int

let leaf = Node()
leaf.l = leaf
leaf.r = leaf
let root = Node(r: leaf, cnt: 2)
let left = Node(l: leaf, r: leaf, p: root, cnt: 1)
root.l = left

doAssert root.leftMost() == left
doAssert left.succ() == root
doAssert root.pred() == left
doAssert left.index() == 0
doAssert root.index() == 1
doAssert left.distance(root) == 1
doAssert root.succ().isNil
```

## 仕様と前提

実ノードの `l` と `r` は有効なノードまたは番兵を参照し、根の `p` は `nil` にします。番兵の `l` は自分自身を指します。`succ` と `pred` は前後にノードがなければ `nil` を返します。`index` と `distance` を使うには、各ノードの `cnt` を部分木の要素数に保ち、番兵の `cnt` を0にしてください。`distance(a,b)` は同じ木の順位の差 `b.index - a.index` です。

## 計算量・使い分け

木の高さを `h` とすると、端点、前後のノード、順位は各 `O(h)` です。`+=` と `-=` は1ノードずつ進みます。移動先は有効範囲内にしてください。スライスの `items` は中順で先に現れるノードから、到達可能な終端までを両端込みで列挙します。このモジュールは木を構築・平衡化しません。順序付き集合が必要なら [Splay Tree](splay_tree.html) も参照してください。
