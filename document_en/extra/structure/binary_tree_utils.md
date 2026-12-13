# Lookup helpers for ordered binary trees

Look up bounds and ranks in a compatible ordered set or map backed by a binary tree.

## Limitation reproducer

> **v0.5.3 history** The example with the old RBST wrapper failed on Nim 1.6.20, 2.2.4 and 2.2.10. The current example uses `sorted_set_map` and passed with those three versions.

```nim
import atcoder/extra/structure/[binary_tree_utils, sorted_set_map]

var orderedValues = initSortedSet[int]()
discard orderedValues.insert(4)
discard orderedValues.insert(9)
doAssert orderedValues.contains(4)
doAssert not orderedValues.contains(7)
doAssert orderedValues.getKey(orderedValues.lower_bound(7)) == 9
```

## Contract and alternatives

Apply `lower_bound`, `upper_bound`, `contains` or `kth_element` to a compatible tree. Search cost depends on tree height and any splaying implemented by its backend. The backend defines node layout and comparison. The old RBST wrapper has its own API and does not provide the `incl` call used in the old example. For in-order neighbors of a custom node, see [binary tree traversal and ranks](binary_tree_node_utils.html).

The related reference below may have different prerequisites or a different API. [ordered sets](sorted_set_map.html)
