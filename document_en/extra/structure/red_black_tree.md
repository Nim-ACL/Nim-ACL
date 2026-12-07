# Red-black tree node operations

Insert, erase, split or join by node position in a red-black tree.

## Minimal example

```nim
import atcoder/extra/structure/red_black_tree

var tree: RedBlackTree[int]
tree.init()
doAssert tree.leaf.color == Color.black
doAssert tree.leaf.cnt == 0
```

## Contract and alternatives

Initialize the leaf sentinel with `init` before using `insert`, `erase`, `split` or `join`. The API takes node positions, while a sorted set typically takes search keys. Operations rebalance along tree paths and require valid red-black invariants and node ownership. The example checks initialization and sentinel properties. See [binary tree traversal and ranks](binary_tree_node_utils.html) for in-order navigation.
