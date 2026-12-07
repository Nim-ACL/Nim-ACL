# Floor and ceiling integer division

Round a quotient toward negative or positive infinity, including negative operands. Ordinary Nim `div` truncates toward zero.

## Minimal example

```nim
import atcoder/extra/other/divutils
doAssert (-7 /. 3) == -3
doAssert (-7 /^ 3) == -2
doAssert (-7 %. 3) == 2
doAssert (-7 %^ 3) == -1
doAssert ceilDiv(7, -3) == -2
doAssert ceilMod(7, -3) == 1
```

## API and contracts

`ceilDiv` / `/^` return the ceiling quotient. `ceilMod` / `%^` return its paired remainder, so mathematically `a = ceilDiv(a,b)*b + ceilMod(a,b)`. A nonzero ceiling remainder has the opposite sign to the divisor. `/.` and `%.` delegate to standard `floorDiv` and `floorMod`.

Use two operands of the same integer type and a nonzero divisor. `ceilDiv(low(T), -1)` for a signed type raises an explicit `OverflowDefect`; the remainder for that pair is zero. Unsigned ceiling quotients work, but a nonzero ceiling remainder is negative and raises `RangeDefect`. Standard floor operations keep the standard-library contract.

Each operation takes O(1) time and space. Computing the displayed identity yourself can still overflow in the intermediate product. Use these operations for integer counts and periods; use standard `ceil` / `floor` for real numbers and predicate binary search for monotone boundaries.
