discard """
  cmd: "nim cpp -r $file"
"""
import std/unittest
import atcoder/modint
import atcoder/extra/math/matrix
import atcoder/extra/other/operator
useDynamicModInt(DM, 330)

test "power applied to a vector, static dynamic and input copies":
  type Mint = modint998244353
  type D = DynamicMatrixType(Mint)
  type S = StaticMatrixType(Mint)
  let a = D.init([[1, 1], [1, 0]])
  let s = S.init([[1, 1], [1, 0]])
  let v = D.initVector([1, 0])
  let sv = S.initVector([1, 0])
  for k in [0, 1, 2, 10, 1000]:
    check a.pow(k, v) == (a^k) * v
    check s.pow(k, sv) == (s^k) * sv
  check a.pow(10'u64, v) == D.initVector([89, 55])
  var c = a.pow(0, v)
  c[0] = 7
  check v == D.initVector([1, 0])
  check a == D.init([[1, 1], [1, 0]])
  check D.init(0).pow(0, D.initVector(0)).len == 0
  check D.init(0).pow(7, D.initVector(0)).len == 0
  check S.init(0).pow(7, S.initVector(0)).len == 0
  expect AssertionDefect: discard a.pow(-1, v)
  expect AssertionDefect: discard a.pow(1, D.initVector(3))
  expect AssertionDefect: discard D.init(2, 3).pow(0, D.initVector(3))
  static: doAssert not compiles(S.init(2, 3).pow(0, S.initVector(3)))

test "integer float and composite modulus need no division":
  type I = StaticMatrixType(int)
  check I.init([[1, 1], [1, 0]]).pow(10, I.initVector([1, 0])) == [89, 55]
  type F = DynamicMatrixType(float)
  check F.init([[1.0, 1.0], [1.0, 0.0]]).pow(10, @[1.0, 0.0]) == @[89.0, 55.0]
  DM.setMod(8)
  type C = DynamicMatrixType(DM)
  check C.init([[1, 1], [1, 0]]).pow(10, C.initVector([1, 0])) == C.initVector([1, 7])

test "Boolean reachability semiring":
  const op = getOperator(bool):
    zero() = false
    unit() = true
    add(a, b) = a or b
    mult(a, b) = a and b
  type D = DynamicMatrixType(bool, op)
  type S = StaticMatrixType(bool, op)
  let a = D.init([[false, true], [true, false]])
  check a.pow(1000000000000000001'u64, @[true, false]) == @[false, true]
  check S.init([[false, true], [true, false]]).pow(2, [true, false]) == [true, false]

test "Min Plus and Max Plus retain custom zero and unit":
  const inf = 1_000_000
  const minPlus = getOperator(int):
    zero() = inf
    unit() = 0
    add(a, b) = min(a, b)
    mult(a, b) = (if a == inf or b == inf: inf else: a + b)
  const maxPlus = getOperator(int):
    zero() = -inf
    unit() = 0
    add(a, b) = max(a, b)
    mult(a, b) = (if a == -inf or b == -inf: -inf else: a + b)
  type MinM = DynamicMatrixType(int, minPlus)
  type MaxM = StaticMatrixType(int, maxPlus)
  let a = MinM.init([[inf, 3], [2, inf]])
  check a.pow(2, @[0, inf]) == @[5, inf]
  check a.pow(0, @[0, inf]) == @[0, inf]
  let b = MaxM.init([[-inf, 3], [2, -inf]])
  check b.pow(2, [0, -inf]) == [5, -inf]
