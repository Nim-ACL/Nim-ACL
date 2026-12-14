# Randomized binary tree with parent links

Store a sequence in order and split or join it at positions or nodes.

## Verified sequence example

```nim
import atcoder/extra/structure/randomized_binary_search_tree_with_parent

var tree = initRandomizedBinarySearchTree[int]()
tree.build(@[3, 1, 4])
doAssert tree.len == 3
doAssert tree.to_vec(tree.root) == @[3, 1, 4]
```

## Contract and alternatives

Initialize with `initRandomizedBinarySearchTree` and build the sequence with `build`. `split` and `merge` follow randomized tree paths and take expected O(log n) time. The typed variants add aggregates and lazy actions. Treat splits as mutations, rather than assuming retained nodes preserve a snapshot. See the [ordered-container reference](set_map_by_randomized_binary_search_tree.html) for key-based lookup.

Node-based split keeps parent links consistent with the two resulting trees. The subsequent merge leaves the result root without a parent. Pass only nodes owned by the input tree.

The parent RBST and the sorted-set wrapper share one binary-tree utility module. Importing both modules preserves the existing types and avoids duplicate generic overload declarations. This was checked in both import orders.
