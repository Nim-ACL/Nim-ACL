import atcoder/extra/math/modint_montgomery
import atcoder/extra/math/combination_table
useDynamicMontgomery(M, 44)
for p in [7, 11, 7, 13]:
  M.setMod(p)
  doAssert M.C(5, 2).val == 10 mod p, "Pascal modulus " & $p
  doAssert M.fact(5).val == 120 mod p, "factorial modulus " & $p
useDynamicMontgomery(OtherM, 45)
OtherM.setMod(17)
doAssert OtherM.C(5, 2).val == 10
M.setMod(7)
doAssert M.C(5, 2).val == 3
doAssert OtherM.C(5, 2).val == 10
useStaticMontgomery(StaticM, 19)
doAssert StaticM.C(5, 2).val == 10
