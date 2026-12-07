# Zip sequences and collect repeated tuple expressions

`zip` materializes a sequence of tuples. `unzip` repeatedly evaluates tuple expressions and collects one sequence per column.

## Minimal example

```nim
import atcoder/extra/other/zip
let xs = @[1, 2]
let ys = @["a", "b"]
doAssert zip(xs, ys) == @[(1, "a"), (2, "b")]
let columns = unzip(3, (7, "x"))
doAssert columns == (@[7, 7, 7], @["x", "x", "x"])
```

## Contracts

`zip(a,b,...)` uses the first argument's length, not the shortest length. Supply at least one input; every later input must be at least as long. Element types are obtained from `a[0].type`; empty sequences can work, but zero-length fixed arrays whose index zero is invalid need separate consideration.

Input expressions appear in length and repeated indexing expressions. Store side-effectful expressions in a local first. For n rows and k columns, time and materialized result space are O(nk); this is not a lazy iterator. Standard-library zip may suffice for other contracts.

`unzip(n,(expr1,expr2,...))` does **not** unpack an existing sequence of tuples. It evaluates n once, then evaluates each expression in row/column order into separate sequences. n must be nonnegative and allocation must fit. Reference elements are not deeply cloned.
