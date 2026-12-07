# Lookup helpers for ordered binary trees

Look up bounds and ranks in a compatible ordered set or map backed by a binary tree.

## Limitation reproducer

> **Known library failure** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10.

```nim
import atcoder/extra/structure/[binary_tree_utils, set_map_by_randomized_binary_search_tree]

var s = initSortedSet[int]()
s.incl 4
s.incl 9
doAssert s.contains(4)
doAssert not s.contains(7)
doAssert s.getKey(s.lower_bound(7)) == 9
```

## Contract and alternatives

Apply `lower_bound`, `upper_bound`, `contains` or `kth_element` to a compatible tree. Search cost depends on tree height and any splaying implemented by its backend. The backend defines node layout and comparison. The example combining these helpers with the older RBST set fails generic instantiation on all three tested Nim versions. For in-order neighbors of a custom node, see [binary tree traversal and ranks](binary_tree_node_utils.html).

The related reference below may have different prerequisites or a different API. [ordered sets](sorted_set_map.html)
