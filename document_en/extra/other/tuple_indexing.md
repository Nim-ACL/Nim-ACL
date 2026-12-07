# Tuple indexing for nested containers

Use a positional tuple literal in the released library. Named indices and single-evaluation guarantees are unavailable in this reference to v0.5.3. Use ordinary chained indexing for assignment. A depth-d access performs d standard index operations.

## Minimal example

```nim
import atcoder/extra/other/tuple_indexing
var a = @[@[1, 2], @[3, 4]]
doAssert a[(0, 1)] == 2
a[1][0] = 9
doAssert a[(1, 0)] == 9
```
