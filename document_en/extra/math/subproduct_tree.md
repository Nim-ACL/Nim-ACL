# Subproduct tree

Build a binary product tree of linear factors(x-xs[i]).

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
import atcoder/extra/math/subproduct_tree
let xs = initFormalPowerSeries[Mint](@[1, 2])
let tree = subproduct_tree(xs)
doAssert tree.len == 4
doAssert tree[1] == initFormalPowerSeries[Mint](@[2, -3, 1])
doAssert tree[2] == initFormalPowerSeries[Mint](@[-1, 1])
doAssert tree[3] == initFormalPowerSeries[Mint](@[-2, 1])
doAssert subproduct_tree(newSeq[Mint]())[1] == @[Mint.init(1)]
```

## Recommended API

Infer the type with `let tree=subproduct_tree(xs)`. Let k be the smallest power of two at least the point count, with minimum 1. The result has length 2k, root tree[1], and leaf i at tree[k+i]. Index 0 is unused; padding leaves contain the constant 1.

## Preconditions and limitations

Coefficient operations follow existing FPS/convolution requirements. For empty points the root is the constant 1. Repeated points are retained. The result is an ordinary sequence, not a dynamic data structure that repairs all nodes after a root/leaf edit.

## Complexity and choosing an alternative

With fast multiplication, O(M(m) log m) time and O(m log m) coefficients for m points. It is a multipoint-evaluation building block; use the root if only the total product is needed.

[Convolution/FPS/recurrence guide](../../guide/polynomials.html) · [Verification-problem mapping](../../guide/library_checker_coverage.html)
