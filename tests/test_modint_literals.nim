import atcoder/extra/math/modint_literals

block:
  type mint = modint998244353
  useModint(mint)
  let x = 5
  let y = 8
  let a = %3
  let b = 5'm
  let c = %x
  let d = %(x + y)
  const half = 1'm / 2'm
  const third = 1'm / 3'm
  const sample = [2'm,half,third]
  doAssert [a.val,b.val,c.val,d.val] == [3,5,5,13]
  doAssert (1_000'm).val == 1000
  doAssert (half*2'm).val == 1 and (third*3'm).val == 1
  doAssert sample[0].val == 2
  doAssert (%(-1)).val == 998244352
  block:
    type mint2 = modint1000000007
    useModint(mint2)
    doAssert 5'm is mint2
    doAssert (%(-1)).val == 1000000006
  doAssert 5'm is mint

block:
  type dynamicMint = modint
  useModint(dynamicMint)
  dynamicMint.setMod(7)
  doAssert (16'm).val == 2
  dynamicMint.setMod(11)
  doAssert (16'm).val == 5 and (%16).val == 5
