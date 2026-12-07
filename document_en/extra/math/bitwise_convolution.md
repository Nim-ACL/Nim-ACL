# AND and OR convolution

Compute convolution indexed by bitwise AND or OR, rather than addition of indices.

## Minimal example

```nim
import atcoder/extra/math/bitwise_convolution
let a = @[1, 2, 3, 4]
let b = @[2, 0, 1, 5]
var expectedAnd, expectedOr = newSeq[int](4)
for i in 0 ..< 4:
  for j in 0 ..< 4:
    expectedAnd[i and j] += a[i] * b[j]
    expectedOr[i or j] += a[i] * b[j]
doAssert AndConvolution(a, b) == expectedAnd
doAssert OrConvolution(a, b) == expectedOr
doAssert a == @[1, 2, 3, 4] and b == @[2, 0, 1, 5]
```

## Recommended API

`AndConvolution(a,b)` sums products with i and j=k into result k; `OrConvolution(a,b)` uses i or j=k. Both take equal-length sequences and return that length.

## Preconditions and limitations

n must be a power of two, or both sequences empty. Only equal lengths are asserted; the power-of-two condition is not checked. Coefficients need closed addition, subtraction and bilinear multiplication with commutative addition. There is no division, but inverse transforms require subtraction, so this is not a general semiring API. Integer intermediates must fit. Local copies are transformed; the input sequences are preserved.

## Complexity and choosing an alternative

O(n log n) time and O(n) extra space. These are the existing AND/OR operations, not an added XOR alias.

[Convolution/FPS/recurrence guide](../../guide/polynomials.html) · [Verification-problem mapping](../../guide/library_checker_coverage.html)
