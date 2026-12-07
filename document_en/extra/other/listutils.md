# Split and join doubly linked lists

Relink standard `DoublyLinkedList` nodes to split/join in O(1), without copying values into a snapshot.

`split(f,nd)` returns nd and its suffix, leaving the preceding nodes in f. nd must be non-nil and belong to f. Splitting at the head empties f.

`merge(f,t)` appends t to f but **does not clear t**. Afterwards t still refers to the same nodes and must not be mutated as an independent list. If f is nonempty, t must also be nonempty. Do not merge a list with itself or with overlapping nodes. Lifetimes follow standard linked-list nodes. Use sets/maps or balanced trees when ordered searches are needed.

## Minimal example

```nim
import std/lists
import atcoder/extra/other/listutils
var a = initDoublyLinkedList[int]()
a.append 1
a.append 2
var b = a.split(a.head.next)
doAssert a.head.value == 1 and a.tail.value == 1
doAssert b.head.value == 2
a.merge(b)
doAssert a.head.value == 1 and a.tail.value == 2
```
