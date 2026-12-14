# Elementary functions over nim-decimal

## Example requiring nim-decimal

Use the existing libmpdec 4.0.1. Check the patched tree against line 2 of tools/decimal-mp-binding/identity.txt.

```sh
git clone https://github.com/status-im/nim-decimal.git decimal-binding
git -C decimal-binding checkout --detach d29d8425392167307231f6e0f7834703e0ecaf3b
git -C decimal-binding apply --index "$PWD/tools/decimal-mp-binding/owner.patch"
git -C decimal-binding write-tree
nim c -r --noNimblePath --path:src --path:decimal-binding \
  -d:decimalSystemMpdec -d:naclOwnerObjectEvaluation \
  --passC:-I/opt/homebrew/include --passL:-L/opt/homebrew/lib example.nim
```

```nim
import decimal/[decimal, decimal_lowlevel]
import atcoder/extra/other/decimal_mp
DecimalType.initPrec(30)
let angle = arctan2(newDecimal(0), newDecimal(-1))
doAssert abs(angle - calcPi[DecimalType]()) <= newDecimal("1e-28")
```

## Contract and alternatives

Assignment shares a reference and clone makes an independent copy. The compatibility change covers raw ref identity and assignment, raw proc parameters and results, typed constructor procs, generic constraints, internal pointer slots, and seq[ptr mpd_t]. Use DecimalType in annotations and containers. Arbitrary writes to internal pointer slots have no safe replacement. A raw borrow is valid only while its owner is alive. Iteration count depends on precision and inputs. Tested on Apple Silicon. Intel Mac, Linux and Windows are unverified for this path. Formal performance is unmeasured.

```nim
let original: DecimalType = newDecimal("2.5")
let shared: DecimalType = original
let independent = original.clone()
let values: seq[DecimalType] = @[shared, independent]
proc keep(value: DecimalType): DecimalType = value
let make: proc(s: string): DecimalType = newDecimal
proc preserve[T: DecimalType](value: T): T = value
```

The pinned binding's ownership path was checked with refc and ORC on Apple Silicon using Nim 1.6.20, 2.2.4 and 2.2.10. Assignment shares a reference, and the shared owner keeps the C payload alive until the last reference is released. Use clone for an independent value. Repeated ORC runs accumulated no allocations. In tagged refc runs, retained allocations from earlier batches were released in later collections.
