# Modular arithmetic for odd moduli (Montgomery Modint)

Represent integer residues and perform arithmetic in Montgomery form. The standard [Modint](../../modint.html) exposes similar operations with a different representation and modulus contract.

## Minimal example

```nim
import atcoder/extra/math/modint_montgomery

type Mint = modint_montgomery_998244353
let a = Mint.init(-2)
let b = Mint.init(3)
doAssert (a*b).val() == 998244347
doAssert (b*b.inv()).val() == 1

type DynamicMint = modint_montgomery
DynamicMint.setMod(11)
doAssert (DynamicMint.init(7)*DynamicMint.init(8)).val() == 1
```

## Usage and requirements

Use a fixed-modulus type such as `modint_montgomery_998244353`, or call `setMod` before constructing values of a dynamic type. Construct residues with `init` and read the ordinary residue with `val`. This module assumes a 64-bit target and a positive odd modulus below `2^30`. Changing a dynamic modulus invalidates existing values that share that type identifier.

Addition, subtraction and multiplication use a constant number of fixed-width operations. Powering uses binary exponentiation for nonnegative exponents. Inversion uses `pow(mod - 2)`, so use a prime modulus and a nonzero divisor for inversion or division. See [Modint for 2⁶¹−1](modint61.html) for that fixed modulus.
