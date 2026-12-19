# Modint

`StaticModInt[M]` and `DynamicModInt[Id]` store an integer modulo a positive modulus. Import `atcoder/modint`; a full contest header is optional.

## Constructor

Use `Mint.init(integer)` to reduce a signed or unsigned integer modulo `Mint.mod`. A default variable (`var x: Mint`) stores zero. `init` also accepts a value of the same Modint type. `char` and `bool` require an explicit conversion to an integer.

```nim
import atcoder/modint

type Mint = modint998244353
var total = Mint.init(0)
for x in [1, -2, 5]: total += x
doAssert total.val == 4
doAssert Mint.init(-1).val == 998244352
doAssert Mint.mod == 998244353
```

The built-in types are `modint998244353`, `modint1000000007`, and `modint` (`DynamicModInt[-1]`). They also provide an implicit converter from Nim `int`; `Mint.init` works without declaring a converter for a custom type. `useStaticModInt(Name, M)` / `useDynamicModInt(Name, Id)` declare a type and its `int` converter when needed.

## set_mod

`Mint.setMod(m)` sets a dynamic modulus in O(1). The shared ACL contract is `1 <= m <= 2_000_001_000`. Set it before constructing values, and do not reuse old values after changing it. Each `Id` has independent state. Static moduli are compile-time positive integer parameters within the ACL range.

```nim
import atcoder/modint

type Mint = DynamicModInt[0]
Mint.setMod(11)
let x = Mint.init(10)
doAssert (x * 1234).val == 9
doAssert Mint.getMod.int == 11
```

## mod

`Mint.mod` returns the modulus as Nim `int`. `getMod` is also available; its return type is `int` for static types and `uint32` for dynamic types.

## val

`x.val` returns the canonical residue as Nim `int`, in `0 ..< Mint.mod`. `$x` formats that value. These operations take O(1).

## Operations

Unary `-`, binary `+`, `-`, `*`, `/`, comparisons `==` / `!=`, and assignment operators `+=`, `-=`, `*=`, `/=` are available. Integers can occur on either side. Use `inc` / `dec` (or the existing `++` / `--` aliases) for increment and decrement. Nim has no C++ postfix increment syntax.

Division `a / b` requires `gcd(b.val, Mint.mod) == 1`, including composite moduli. Modint is not a field when the modulus is composite. Division takes O(log mod); other arithmetic takes O(1).

```nim
import atcoder/modint

type Mint = modint998244353
var x = Mint.init(3)
x += 2
x *= 4
x -= 1
x /= 19
doAssert x == 1
x.inc
x.dec
doAssert (2 + x).val == 3
doAssert (-x + x).val == 0
doAssert Mint.init(3).pow(5).val == 243
doAssert Mint.init(3).inv() * 3 == 1
doAssert Mint.init(0).pow(0) == 1
```

## pow

`x.pow(k)` (also `x ^ k`) computes a power in O(log k) for nonnegative integer `k`; `0^0` is one, reduced modulo the modulus. The existing Nim extension accepts a negative exponent when `x` is invertible and `-k` is representable. ACL's shared contract uses nonnegative exponents.

## inv

`x.inv()` requires `gcd(x.val, Mint.mod) == 1` and takes O(log mod). The implementation does not diagnose every non-unit input. A returned value outside this precondition is not an inverse guarantee.

## raw

`Mint.raw(x.uint32)` skips reduction for an already-reduced integer variable. The current implementation requires this explicit conversion when the variable is not `uint32`. The caller must ensure `0 <= x < Mint.mod`; this precondition is not checked. Use `init` when the value is not already reduced.

```nim
import atcoder/modint

type Mint = modint1000000007
var sum = Mint.init(0)
for i in 0 ..< 100: sum += Mint.raw(i.uint32)
doAssert sum.val == 4950
```

## Tips (other mod / multiple mods)

```nim
import atcoder/modint

type Other = StaticModInt[1000000009]
type A = DynamicModInt[0]
type B = DynamicModInt[1]
A.setMod(11)
B.setMod(13)
doAssert A.init(12).val == 1
doAssert B.init(12).val == 12
doAssert Other.init(1000000010).val == 1
```

The arithmetic contract follows [ACL Modint](https://atcoder.github.io/ac-library/production/document_en/modint.html). Nim names, construction, integer conversion, and `getMod` types follow this implementation.

## estimateRational

Use `x.estimateRational(ub)` to display a small fraction congruent to a static or dynamic Modint. It considers reduced fractions with positive denominators up to `ub` (default `int(sqrt(modulus))`). For each denominator it uses the centered numerator in `(-m/2, m/2]` for modulus `m`, then minimizes `(abs(numerator) + denominator, numerator, denominator)` in lexicographic order. Use `ub >= 1` and keep intermediate integers representable. Recovering a particular original fraction requires a uniqueness bound on the candidate fractions.

```nim
import atcoder/modint

type Mint = modint998244353
let x = Mint.init(-2) / Mint.init(3)
doAssert x.estimateRational(10) == "-2/3"
```

## @{keyword.examples}

@{example.modint_usage}

### Implementation for static prime moduli

Linux x86-64 builds using GCC use a fixed-exponent Fermat power for static ModInt with modulus 998244353 or 1000000007. The type determines the modulus at compile time. The existing contracts for `inv` and division are preserved, including the legacy result of zero for a zero argument under these two moduli. Other builds, other moduli, and dynamic ModInt use the existing extended Euclidean path.
