# Type-based monoids, groups and actions

Bind operations and identities to types for segment trees and related structures. Existing names and argument orders remain available.

## Minimal example: range addition and range sums

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/monoid/monoid
proc addInt(a, b: int): int = a + b
proc zeroInt(): int = 0
proc negateInt(x: int): int = -x
type
  Sum = MonoidOf(int, addInt, zeroInt)
  AddGroup = GroupOf(int, addInt, zeroInt, negateInt)
  SumLen = tuple[sum, len: int]
proc combine(a, b: SumLen): SumLen =
  (sum: a.sum + b.sum, len: a.len + b.len)
proc empty(): SumLen = (sum: 0, len: 0)
proc addRange(f: int; x: SumLen): SumLen =
  (sum: x.sum + f * x.len, len: x.len)
type
  Values = MonoidOf(SumLen, combine, empty)
  AddAction = ActedMonoidOf(Values, Sum, addRange)
doAssert Sum.op(2, 3) == 5 and Sum.e() == 0
doAssert AddGroup.inv(3) == -3
doAssert AddAction.mapping(7, (sum: 10, len: 2)) == (sum: 24, len: 2)
doAssert AddAction.composition(4, 5) == 9
let a: SumLen = (sum: 2, len: 1)
let b: SumLen = (sum: 5, len: 3)
doAssert AddAction.mapping(3, AddAction.op(a, b)) ==
  AddAction.op(AddAction.mapping(3, a), AddAction.mapping(3, b))
doAssert AddAction.mapping(3, AddAction.e()) == AddAction.e()
# Scalar x+f is not an action on scalar addition for range sums.
doAssert (2 + 5) + 3 != (2 + 3) + (5 + 3)
```

## Recommended APIs and existing names

Use `MonoidOf(E,op,e)`, `GroupOf(E,op,e,inv)` and `ActedMonoidOf(MS,MF,mapping)`. Existing MonoidType/ActedMonoidType construct the same tags. useMonoid/useGroup/useActedMonoid provide named declarations.

```nim
useMonoid(NamedSum, int, addInt, zeroInt)
useGroup(NamedGroup, int, addInt, zeroInt, negateInt)
# Bind the same operations to separately named tags.
```

Read `value_type`, `op`, `e` and `inv` from the tag. Action tags provide `S`, `F`, `mapping`, `composition` and `id`. A GroupOf supplies inverses, without asserting commutativity.

<!-- NIM_ACL_ACTION_MONOID_FACADE_START -->
## Action-parameter order

The public useActionMonoid presents **action F before value S**.

```nim
useActionMonoid(NamedAction, Sum, Values, addRange)
# The compatibility entry point retains value S before action F.
useActedMonoid(CompatAction, Values, Sum, addRange)
```

MF.op becomes composition. Define MF.op(f,g) to apply g first, then f. An additive example alone cannot test noncommutative order; make the order explicit for affine transformations and similar actions.
<!-- NIM_ACL_ACTION_MONOID_FACADE_END -->

<!-- COMMUTATIVE-MONOID-DOC:BEGIN -->
## Commutativity tags

> **Nim version or configuration restriction** The v0.5.3 check failed with Nim 1.6.20. It ran with Nim 2.2.4, 2.2.10 (C++, ORC, checks enabled).

```nim
import atcoder/extra/monoid/monoid
proc addInt(a, b: int): int = a + b
proc zeroInt(): int = 0
type CommutativeSum = CommutativeMonoidOf(int, addInt, zeroInt)
doAssert CommutativeSum.e() == 0
doAssert CommutativeSum.op(2, 3) == 5
```

CommutativeMonoidType wraps an existing monoid; useCommutativeMonoid gives it a name. Use CommutativeGroupOf/CommutativeGroupType/useCommutativeGroup when inverses are also required. These tags express caller-supplied properties, not mathematical proofs by the compiler.
<!-- COMMUTATIVE-MONOID-DOC:END -->

## Algebraic requirements

A monoid needs an associative operation and a two-sided identity; a group also needs inverses. Check identity actions, compatibility between composition and mapping, and `mapping(f,op(x,y))=op(mapping(f,x),mapping(f,y))`. Check empty/padded nodes under the contract of the selected structure. Concepts only validate expression types.

**Scalar x+f is not an action on scalar addition for range-add/range-sum aggregation.** The former example demonstrated delegation but failed that law. SumLen now retains a segment length and handles the len=0 identity correctly. Integer overflow, floating-point rounding and external reference mutations need separate consideration.

## Cost, choice and versions

Tag construction/selection occurs at compile time; calls cost the supplied operations. Tags themselves store no element sequence or runtime operation closure. This is not a universal zero-cost guarantee for specialization and optimization. An ACL-style segment tree is sufficient for simple point changes/range folds. Actions, commutative groups, semirings and fields have different requirements and should not be merged into one contract.

These minimal action and commutativity examples pass with Nim 2.2.4/2.2.10, C++/refc/checked. The current Nim 1.6.20 module fails during import because value_type overload matching is ambiguous. This is an existing baseline failure; independent compatibility candidates remain partial and unintegrated. For 1.6, consider passing operations directly to the standard segtree/lazysegtree APIs. Do not extrapolate these examples to every family. [Version scope](../../guide/version_compatibility.html) · [Choosing range queries](../../guide/range_queries.html) · [AAL coverage](../../guide/atcoder_algorithm_lectures_coverage.html)

`useMonoid` accepts a nullary function or a constant of the carrier type as its identity. The monoid for the lazy action can declare its composition identity in the same way.
