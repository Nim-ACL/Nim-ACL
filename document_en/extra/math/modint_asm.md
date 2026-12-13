# Legacy modular arithmetic with fixed or dynamic modulus

Represent residues with a fixed or dynamic modulus. Fixed-type arithmetic has a known type constraint issue.

## Limitation reproducer

> **Known library failure** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10. Use [DynamicModInt](../../modint.html) for a runtime modulus.

```nim
import atcoder/extra/math/modint_asm

let a = initModInt(-3, 17)
let b = initModInt(5, 17)
doAssert $(a*b) == "2"
```

## Contract and alternatives

`initModInt` constructs a fixed-modulus value and `setMod` configures a dynamic modulus. Arithmetic uses fixed-width integers. Dynamic reduction has separate ARM and non-ARM paths. The multiplication below fails to compile on all three tested Nim versions because `ModIntC` cannot access the private field `v`. Use [standard Modint](../../modint.html) for general arithmetic.

The related reference below may have different prerequisites or a different API. [standard Modint](../../modint.html)

## ARM dynamic residues

For a positive modulus, `fastMod` returns a residue in `0 ..< m` on ARM, including for negative inputs. Execution was verified on Apple Silicon. x86 and 32-bit ARM remain unverified.

```nim
import atcoder/extra/math/modint_asm

when defined(arm) or defined(arm64):
  doAssert fastMod(-36, 17'u32) == 15'u32
```
