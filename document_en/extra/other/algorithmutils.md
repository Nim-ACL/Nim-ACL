# Algorithm utilities

Select an order statistic, combine sorted multisets and use existing enumeration wrappers.

## Minimal example

```nim
import atcoder/extra/other/algorithmutils
var values = @[5,1,4,2,3]
values.nth_element(2)
doAssert values[2] == 3
doAssert setUnion(@[1,1,3], @[1,2,2]) == @[1,1,2,2,3]
var destination = newSeq[int](3)
copy(@[10,20,30,40], 1..3, destination)
reverse(destination, 0..2)
doAssert destination == @[40,30,20]
var permutationsCount = 0
for p in permutation(@[1,2,3]):
  doAssert p.len == 3
  inc permutationsCount
doAssert permutationsCount == 6
```

## Recommended API and intervals

`values.nth_element(nth)` rearranges the sequence so the selected position has its sorted value; it does not sort both sides completely or preserve equal-element order. Overloads accept a strict-weak-order comparator and/or `first,nth,last`, with last **exclusive**. Use a valid selected position `0 <= first <= nth < last <= len` when reading the result. Sorting remains clearer when all ranks are needed.

`copy(source,closedSlice,destination,destinationStart=0)` copies into existing slots. Provide valid source indices and enough destination space. `reverse(sequence,closedSlice)` reverses that inclusive subrange through std/algorithm. Copying is not a memmove/snapshot contract for overlapping aliases; use a temporary if the original source must be retained.

## Multiset union and enumeration

`setUnion(u,v)` requires ascending sequences. For each value it preserves the **maximum multiplicity** from the two inputs, like a sorted multiset union; it does not remove every duplicate. The example distinguishes this from a mathematical set. Use deduplication or an ordinary set when unique values are required. Element comparisons/copies must satisfy the chosen ordered-value semantics.

Singular `permutation(values)` and `combination(values,r)` are compatibility iterators delegating to [itertools](itertools.html); they do not implement a second enumeration algorithm. The canonical plural names are in that module. Input positions remain distinct even for equal values. An invalid r yields nothing, while r=0 yields one empty sequence. Value retention and reference payloads follow the canonical iterator contract.

## Complexity and compatibility

Selection is typically average O(n) comparisons, but this deterministic median-of-three implementation has no worst-case linear guarantee and can take O(n²). Copy/reverse take O(k) for the selected interval, union O(len(u)+len(v)) with O(result length) output space. Full permutation enumeration costs output count times O(n), and combinations output count times O(r), including copied outputs.

The example runs on Nim 1.6.20/2.2.4/2.2.10. Use std/algorithm when its operations suffice; retain this module for its existing selection and compatibility interfaces. No new aliases or shared-algorithm redesign are added by this documentation update.
