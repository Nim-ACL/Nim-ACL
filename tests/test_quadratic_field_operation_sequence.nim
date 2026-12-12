discard """
  cmd: "nim cpp -r $file"
"""

import atcoder/modint
import atcoder/extra/math/quadratic_field

type
  Mint = StaticModInt[11]
  Extension = Mint{2}
  Pair = tuple[a, b: int]

func residue(n: int): int = (n mod 11 + 11) mod 11
func reduce(a, b: int): Pair = (residue(a), residue(b))
func product(x, y: Pair): Pair = reduce(x.a*y.a + 2*x.b*y.b, x.a*y.b + x.b*y.a)

proc check(value: Extension, expected: Pair) =
  doAssert value.a.val == expected.a
  doAssert value.b.val == expected.b

for a in -1..2:
  for b in -1..2:
    let x = Extension.init(a, b)
    let refX = reduce(a, b)
    check(x, refX)
    check(-x, reduce(-a, -b))
    doAssert $Extension.init(0) == "0"
    let z = Mint.init(2)
    check(x + 2, reduce(a+2,b))
    check(2 + x, reduce(a+2,b))
    check(x - 2, reduce(a-2,b))
    check(2 - x, reduce(2-a,-b))
    check(x * 2, reduce(a*2,b*2))
    check(2 * x, reduce(a*2,b*2))
    check(x / 2, reduce(a*6,b*6))
    check(x + z, reduce(a+2,b))
    check(z + x, reduce(a+2,b))
    check(x - z, reduce(a-2,b))
    check(z - x, reduce(2-a,-b))
    check(x * z, reduce(a*2,b*2))
    check(z * x, reduce(a*2,b*2))
    check(x / z, reduce(a*6,b*6))
    let y = Extension.init(Mint.init(2), Mint.init(1))
    let refY = (2,1)
    var inverse: Pair
    for u in 0..<11:
      for v in 0..<11:
        if product(refY,(u,v))==(1,0): inverse=(u,v)
    check(y.inv(), inverse)
    check(x + y, reduce(a+2,b+1))
    check(x - y, reduce(a-2,b-1))
    check(x * y, product(refX,refY))
    check(x / y, product(refX,inverse))
    var mutated = x
    mutated += y
    check(mutated, reduce(a+2,b+1))
    mutated -= y
    check(mutated, refX)
    mutated *= y
    check(mutated, product(refX,refY))
    mutated /= y
    check(mutated, refX)
    mutated += 2
    mutated -= 2
    mutated *= 2
    mutated /= 2
    check(mutated, refX)
    mutated += z
    mutated -= z
    mutated *= z
    mutated /= z
    check(mutated, refX)
    if refX != (0,0):
      var refInverse: Pair
      for u in 0..<11:
        for v in 0..<11:
          if product(refX,(u,v))==(1,0): refInverse=(u,v)
      check(2 / x, product((2,0),refInverse))
      check(z / x, product((2,0),refInverse))
    var refPower: Pair = (1,0)
    for exponent in 0..7:
      check(x.pow(exponent), refPower)
      check(x ^ exponent, refPower)
      refPower = product(refPower,refX)
    check(x, refX)
