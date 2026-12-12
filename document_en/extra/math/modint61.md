# Modular arithmetic modulo 2^61−1 (Modint61)

Add, subtract, multiply and invert residues modulo the fixed Mersenne prime 2^61−1. Use [Modint](../../modint.html) when the modulus has to vary by type or at runtime.

## Minimal example

> The integer conversion fails on Nim 1.6.20 with v0.5.3. The example passes on Nim 1.6.20, 2.2.4 and 2.2.10 with [the master fix](https://github.com/Nim-ACL/Nim-ACL/commit/81e8f9c477d4f0455ade439fd51d9d7fa9ac3af4).

```nim
import atcoder/extra/math/modint61 as mersenne
type Mint61 = mersenne.modint61

let x = Mint61.init(-1)
let one = Mint61.init(1)
doAssert $(x + one) == "0"
doAssert x * x == one
doAssert Mint61.init(3) * Mint61.init(3).inv() == one
```

## Usage and requirements

Construct a residue with `Mint61.init(x)` and use the arithmetic operators. The module and the type share a name, so the example gives the import an alias. `getMod` returns the fixed modulus. Use a nonzero divisor for `inv` or division, and a nonnegative exponent with `pow`.

This module assumes a 64-bit target. Addition, subtraction and multiplication use a constant number of fixed-width operations. Powering takes logarithmically many operations in the exponent, and inversion uses Euclid’s algorithm. The compiler error in the conversion from `uint64` to `uint` affects v0.5.3 on Nim 1.6.20. The example above covers the current implementation.
