# Legacy modular arithmetic with fixed or dynamic modulus

Represent residues with a fixed or dynamic modulus.

## Limitation reproducer

This example passes after the fixed-type repair.
```nim
import atcoder/extra/math/modint_asm

let a = initModInt(-3, 17)
let b = initModInt(5, 17)
doAssert $(a*b) == "2"
```

## Contract and alternatives

`initModInt` constructs a fixed-modulus value and `setMod` configures a dynamic modulus. Arithmetic uses fixed-width integers. Dynamic reduction has separate ARM and non-ARM paths. Fixed modulus arithmetic accepts its own residue type. Fixed values format as normalized decimal residues. Dynamic formatting follows the existing type and Nim resolution. Use [standard Modint](../../modint.html) for general arithmetic.

The related reference below may have different prerequisites or a different API. [standard Modint](../../modint.html)

## ARM dynamic residues

For a positive modulus, `fastMod` returns a residue in `0 ..< m` on ARM, including for negative inputs. Execution was verified on Apple Silicon. x86 and 32-bit ARM remain unverified.

```nim
import atcoder/extra/math/modint_asm

when defined(arm) or defined(arm64):
  doAssert fastMod(-36, 17'u32) == 15'u32
```
