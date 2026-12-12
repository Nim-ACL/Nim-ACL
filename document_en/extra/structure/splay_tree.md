# Range aggregation in editable sequences (Splay Tree)

Insert or delete elements at arbitrary positions and aggregate a range in the resulting order. Use a [Segment Tree](../../segtree.html) when indices and the sequence length are fixed, or a [Link-Cut Tree](link_cut_tree.html) to link and cut edges of a forest.

## Minimal example

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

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

## Usage and requirements

Pass an associative operation and its identity to `initSplayTree(merge, identity)` to enable aggregation. `insert_index(i,x)` inserts before i. Use the current length to append. `erase_index(i)` removes an element at a valid index. `prod(l ..< r)` excludes the right endpoint. A query may reshape the internal tree through splaying.

The basic operations take amortized O(log n) time and O(n) storage. For reversal or lazy updates, select a constructor that supports those operations and supply compatible callbacks. The example was run on Nim 2.2.4 and 2.2.10 under refc and ORC. Nim 1.6.20 fails to resolve the aggregate procedure in this example.

## Default node initialization

Use the owning tree’s `initNode()` to create a detached node with key zero for a type that accepts zero. The explicit-key overload is also available.

```nim
import atcoder/extra/structure/splay_tree
var tree = initSplayTree[int]()
let first = tree.initNode()
tree.push_front_node(tree.root, first)
doAssert first.key == 0 and tree.toSeq() == @[0]
```
