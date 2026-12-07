# Sliding Window Aggregation (SWAG)

Append at the back, remove at the front, and fold the queue in order.

## Minimal example

```nim
import atcoder/extra/structure/sliding_window_aggregation
proc combine(a, b: string): string = a & b
proc identity(): string = ""
var window = initSlidingWindowAggregation[string](combine, identity)
doAssert window.empty and window.fold_all == ""
for word in ["a", "b", "c"]: window.push(word)
doAssert window.len == 3 and window.fold_all == "abc"
window.pop()
window.push("d")
doAssert window.fold_all == "bcd"
for i in 0 ..< 3: window.pop()
doAssert window.empty and window.fold_all == ""
```

## Recommended API

Use `initSlidingWindowAggregation[T](op, e)`, `push(x)`, `pop()`, `fold_all()`, `len` and `empty`. pop removes the front without returning it. Folding an empty queue returns e().

## Requirements and cost

op must be associative and e a two-sided identity; commutativity is unnecessary. The example checks the order using string concatenation. Push and pop take amortized O(1), but one pop can take O(n); fold_all/len/empty take O(1). These bounds count an operation and a T copy as O(1); actual string concatenation has its own cost. Do not pop an empty queue. Initialize the operation and identity rather than using a default object.

## Ownership and alternatives

Two stacks retain values and partial folds. Mutating a reference payload externally can invalidate cached folds. This is not a deep snapshot facility. Use SWAG for a moving queue, and a segment tree for arbitrary point changes and range folds. A standard deque alone does not maintain aggregates.

[Choosing range-query structures](../../guide/range_queries.html)
