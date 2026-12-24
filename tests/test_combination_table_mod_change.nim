import std/random
import atcoder/modint
import atcoder/extra/math/combination_table

type Mint = modint
useDynamicModInt(Other, 17)

Mint.setMod(7)
doAssert Mint.C(5,2).val == 3
doAssert Mint.fact(5).val == 1
Mint.setMod(11)
doAssert Mint.C(5,2).val == 10
doAssert Mint.fact(5).val == 10

proc check[T](rng: var Rand, modulus: int) =
  T.setMod(modulus)
  let n = rng.rand(0..25)
  var pascal = newSeq[int](n+1)
  pascal[0] = 1 mod modulus
  var factorial = 1 mod modulus
  for i in 0..n:
    if i > 0:
      factorial = factorial*i mod modulus
      for j in countdown(i,1):
        pascal[j] = (pascal[j]+pascal[j-1]) mod modulus
    doAssert T.fact(i).val == factorial
    for j in 0..i:
      doAssert T.C(i,j).val == pascal[j]

var rng = initRand(192)
for pass in 0..<200:
  check[Mint](rng,rng.rand(1..100))
  check[Other](rng,rng.rand(1..100))
  doAssert int.C(5,2) == 10
  doAssert modint998244353.C(5,2).val == 10
echo "400 dynamic modulus sequences plus static and int controls"
