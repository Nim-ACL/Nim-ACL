import atcoder/extra/math/modint_literals

proc `%`(a,b:int):int = a+b
block:
  type M = modint998244353
  useModint(M)
  const half = 1'm / 2'm
  const third = 1'm / 3'm
  const big = 9223372036854775807'm
  const huge = 1000000000000000000000000000000000000000000000000000001'm
  doAssert (half*2'm).val == 1 and (third*3'm).val == 1
  doAssert (%(-3)).val == M.init(-3).val
  doAssert (-3'm).val == M.init(-3).val
  doAssert huge.val == 255158772
  doAssert big.val == M.init(high(int64)).val
  doAssert (5 % 3) == 8
  doAssert (5'm + 3'm * 2'm - 2'm).val == 9
  block:
    type N = modint1000000007
    useModint(N)
    doAssert 5'm is N and %5 is N
  doAssert 5'm is M
static: doAssert not compiles(%3)
echo "negative literals, signed boundary, scope and compile-time division"
