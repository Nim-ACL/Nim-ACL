# Binary Tree Traversal and Ranks

Find in-order neighbors and ranks in a binary tree with child and parent links. Use these helpers when a search in a custom tree needs to continue at an adjacent node.

## Minimal example

Build a two-node tree and check that the left child immediately precedes the root in order.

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

## Contract and requirements

The `l` and `r` fields of real nodes point to valid nodes or a sentinel. Set the root’s `p` to `nil` and the sentinel’s `l` to itself. `succ` and `pred` return `nil` when no neighbor exists. For `index` and `distance`, keep `cnt` equal to the subtree size, with zero for the sentinel. `distance(a,b)` is `b.index - a.index` for nodes in the same tree.

## Complexity and alternatives

For a tree of height `h`, each endpoint, neighbor or rank query takes `O(h)`. The `+=` and `-=` operators advance one node at a time. Keep the destination within the tree. The `items` iterator on a node slice walks in order from its first endpoint to its reachable last endpoint, inclusive. This module supplies traversal helpers. See [Splay Tree](splay_tree.html) for an ordered tree container.
