# Persistent Array

Retain old versions and branch updates from any retained version.

## Minimal example

```nim
import atcoder/extra/structure/persistent_array
var first = initPersistentArray[int](@[3, 1, 4, 1, 5])
var second = first
first[2] = 7
second[3] = 9
doAssert first[2] == 7 and second[2] == 4
doAssert first[3] == 1 and second[3] == 9
# Snapshot retains references inside T; it is not a recursive deep copy.
type Payload = ref object
  value: int
let payload = Payload(value: 2)
let refs = initPersistentArray[Payload](@[payload])
let snapshot = refs
payload.value = 8
doAssert refs[0].value == 8 and snapshot[0].value == 8
var sparse = initPersistentArray[int](@[])
sparse[int.high] = 42
doAssert sparse[int.high] == 42
```

## Recommended API and ownership

Use `initPersistentArray[T](seq)`, `a[k]` and `a[k]=value`. `var b=a` shares a root in O(1); an update copies only its path. Updating b therefore preserves the array values in a. This does not recursively clone references/pointers inside T: direct payload mutations remain visible through both versions. Direct changes to public roots/nodes bypass persistence guarantees.

## Preconditions and cost

No length is stored. A nonnegative indexed write constructs its path, including indices beyond the initial sequence. Reading an unconstructed position can dereference nil. Negative indices are outside the contract. Track 0..<the initial length yourself when using it as an ordinary dense array. An empty structure can start with a write.

This is an eight-way trie (LOG=3). Building takes O(n log n) time and O(n) nodes. Reads and updates take O(log_8(k+1)+1); updates allocate that many path nodes. Retaining a version costs O(1) for its root. The former log_3 description did not match the branching factor.

## Alternatives

Use it for branching array versions. Prefer seq if only the latest state matters, or a persistent segment tree when range aggregation is required.
