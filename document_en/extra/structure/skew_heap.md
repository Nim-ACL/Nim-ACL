# Skew Heap

Meld priority queues and lazily add a value to every element.

## Minimal example

```nim
import atcoder/extra/structure/skew_heap
let heap = initSkewHeap[int, int]()
var first = heap.makeheap()
var second = heap.makeheap()
heap.push(first, 8)
heap.push(first, 3)
heap.push(second, 5)
heap.add(first, 2)
var root = heap.merge(first, second)
doAssert heap.top(root) == 5
doAssert heap.pop(root) == 5
doAssert heap.pop(root) == 5
doAssert heap.pop(root) == 10
doAssert heap.empty(root)
```

## Recommended API

`initSkewHeap[T,E]()` selects the minimum; rev=true selects the maximum. The heap object holds operations, while `makeheap()` returns a root. Keep roots separately: push/pop update a var root. Assign `merge(a,b)` to the new root and use `top(root)`, `pop(root)`, `empty(root)` and `add(root, lazy)`.

## Preconditions and cost

Do not call top/pop on an empty root. The default T/E must support addition, and E must accept and compare with zero. The constructor also accepts g/h, but the lazy identity is still fixed at zero. The action g must preserve key ordering, and h must compose actions correctly; arbitrary operation tuples are not automatically valid.

Meld, push and pop are amortized O(log n), with an O(n) worst case. Top, add and empty take O(1), counting comparisons/actions as O(1). Recursive meld can use stack space proportional to the worst-case height.

## Ownership and alternatives

Nodes are references. Meld and propagation modify existing nodes; old roots are not independent snapshots. Never meld overlapping roots or reuse a removed root through an alias. For one ordinary priority queue without meld or bulk actions, std/heapqueue is simpler.
