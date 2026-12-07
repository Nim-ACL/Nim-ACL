# Min-plus convolution

For each k, minimize the sum of two elements whose indices add to k. These operations differ from the multiply-and-sum operations of ordinary convolution; this is not an NTT interface.

```text
answer[k] = min(a[i] + b[j])  (i+j=k)
```

## Minimal example

```nim
import atcoder/extra/math/min_plus_convolution
let convex = @[0'i64,1,4]
let arbitrary = @[3'i64,0]
let expected = @[3'i64,0,1,4]
doAssert minPlusConvolutionConvexArbitrary(convex, arbitrary) == expected
doAssert minPlusConvolutionArbitraryConvex(arbitrary, convex) == expected
doAssert minPlusConvolution(convex, arbitrary) == expected
```

## Recommended API

- `minPlusConvolution(a,b)` accepts two arbitrary sequences and uses a double loop.
- `minPlusConvolutionConvexArbitrary(convex,arbitrary)` is the faster version for a discrete-convex first input.
- `minPlusConvolutionArbitraryConvex(arbitrary,convex)` accepts a convex second input. It swaps the inputs and delegates to the existing first-convex implementation.

All three accept `openArray[int64]` and return a new `seq[int64]` of length n+m-1 without changing the inputs. If either input is empty, they return an empty sequence **before** checking convexity.

## Preconditions and exceptions

A discrete-convex sequence has nondecreasing adjacent differences; its values need not increase. With two nonempty inputs, a failed convexity check in the faster versions raises `ValueError`.

**Both candidate sums and adjacent differences used by the convexity check must fit int64.** The sum of the lengths must fit int and be allocatable. Negative values are allowed. Large integers used as infinity sentinels receive no special treatment; their ordinary additions/subtractions must also avoid overflow.

## Complexity and alternatives

Let n be the convex length and m the arbitrary length. The first-convex version takes O(m log(n+m)+n+m) time and O(n+m) space including output. Swap the roles of the lengths for the second-convex version. The general version takes O(nm) time and O(n+m) output space.

Do not use a convex-input version without its convexity precondition. [Monotone Minima](../dp/monotone_minima.html) finds row minima in a more general setting with monotone optimal positions. Use [Convolution](../../convolution.html) for ordinary coefficient convolution.

## Verification

The example, empty inputs, convexity exceptions and 200 small instances are compared against independent enumeration of all index pairs on Nim 1.6.20/2.2.4/2.2.10, C++/refc/checked. The existing implementation is unchanged. This is not certification of all integer boundaries or arbitrary coefficient rings.
