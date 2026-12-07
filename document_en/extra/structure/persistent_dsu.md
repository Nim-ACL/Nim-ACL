# Persistent DSU

Retain connectivity versions and branch subsequent unions.

## Minimal example

```nim
import atcoder/extra/structure/persistent_dsu
let original = initPersistentDSU(4)
let one = original.merge(0, 1)
let two = one.merge(1, 2)
doAssert original.leader(0) != original.leader(1)
doAssert one.leader(0) == one.leader(1)
doAssert one.leader(0) != one.leader(2)
doAssert two.size(0) == 3 and one.size(0) == 2
let branch = one.merge(2, 3)
doAssert branch.size(2) == 2 and one.size(2) == 1
```

## Recommended API

`initPersistentDSU(n)` starts with n singleton components. Use `leader(v)` and `size(v)`. **merge(a,b) returns a new PersistentDSU**: write `d=d.merge(a,b)` to advance, or `let next=d.merge(a,b)` to branch. Its return value differs from ordinary DSU. There is no public same procedure; compare `d.leader(a)==d.leader(b)`. The constructor has no type parameter.

## Preconditions and complexity

Require n>=0 and vertices in 0..<n. Union by size is used without history-destroying path compression. Each parent traversal reads a persistent array, so leader/size/merge take O(log² n); a merge allocates O(log n) path nodes. Initialization takes O(n log n) time/O(n) nodes. Merging an already-connected pair returns the existing version.

## Versions and alternatives

Assignment shares persistent roots while allowing each returned merge result to be retained independently. The example branches twice from one. Ordinary DSU is lighter for current-state online connectivity. Consider a rollback structure when the workload only needs unions and undo along an exploration tree.

[Ordinary DSU](../../dsu.html)

[Choosing how to query changing graphs and past connectivity](../../guide/trees.html)
