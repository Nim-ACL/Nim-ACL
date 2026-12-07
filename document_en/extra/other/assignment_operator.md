# Assignment and comparison-update operators

`max=(a,b)` assigns and returns true when a<b, otherwise false. `min=` reverses the comparison. `>?=` / `<?=` are corresponding entries. Results are discardable and can indicate whether a DP relaxation changed a value. The operand types must support comparison and assignment.

Integer `//` and `%` use Nim's ordinary div and mod. Their negative-operand behavior differs from Python floor division/remainder. Use [divutils](divutils.html) for floor/ceiling conventions.

`generateAssignmentOperator` textually generates integer `op=` routines. Existing invocations include mod/div/and/or/xor/shr/shl. The underlying operation must exist; intermediates, conversions and shift counts must be valid. This does not add general overflow checks or arbitrary-type arithmetic. Scalar cost follows the underlying operation.

## Minimal example

```nim
import atcoder/extra/other/assignment_operator
var best = 3
doAssert `max=`(best, 8)
doAssert not `max=`(best, 5)
doAssert best == 8
doAssert `min=`(best, 2)
doAssert best == 2
doAssert (-7 // 3) == -2
doAssert (-7 % 3) == -1
```
