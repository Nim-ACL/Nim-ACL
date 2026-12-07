# Factorials and binomial coefficients

Cache factorials and inverse factorials, growing geometrically as needed. The implementation also uses `T.mod`: the structural `FieldElem` constraint does not make this a routine for every mathematical field. Normally use Modint with prime modulus p.

## API and index conditions

The APIs are `T.fact(k)`, `T.rfact(k)` / `T.invfact(k)`, and `T.inv(k)`. Factorial-table indices require 0≤k<p, while inv(k) requires 1≤k<p. The factorial being inverted must be a unit. This is not a general composite-modulus or Lucas-theorem implementation.

For nonnegative n, `P(n,r)`, `C(n,r)`, and `H(n,r)` are permutations, combinations, and combinations with replacement. P/C return zero for r<0 or r>n; H returns one for r=0. Every factorial-table index used by the ordinary routines must remain below p.

`C(n,r)` also supports negative n: for n=-m it uses (-1)^r C(m+r-1,m-1). The transformed indices and integer arithmetic must remain valid; negating int.low is invalid.

`P_large`, `C_large`, and `H_large` compute a product without a table through n. For nonnegative n this needs O(r) factors, with an inverse-factorial table through the selected count for C/H. Negative-n C_large uses m-1 factors after the transformation, so its cost is not always O(r).

## Cache and cost

Calls on a type share a global cache for that type. `var cmb: Combination[Mint]` provides a separate cache. An already cached lookup is O(1). Growing a table through K costs O(K) coefficient operations plus one inverse per growth, and O(K) storage. Select the large-n routine when a full table is impractical.

Use `T.resetCombination()` or `cmb.resetCombination()` to clear caches. After changing a DynamicModInt modulus, reset all existing caches; coefficients computed with the previous modulus must not be reused.

## Minimal example

```nim
import atcoder/modint
import atcoder/extra/math/combination
type Mint = modint998244353
doAssert Mint.fact(5) == 120
doAssert Mint.C(5, 2) == 10
doAssert Mint.P(5, 2) == 20
doAssert Mint.H(3, 2) == 6
doAssert Mint.C_large(100, 2) == 4950
doAssert Mint.C(-3, 2) == 6
doAssert Mint(7) * Mint.inv(7) == 1
```
