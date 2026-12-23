import atcoder/extra/monoid/monoid

const identityMin = high(int)
template auditZero(): int = 0
useMonoid(SumAudit, int, `+`, auditZero)
useMonoid(MaxAudit, int, max, low(int))
useMonoid(MinAudit, int, min, identityMin)
useGroup(GroupAudit, int, `+`, 0, `-`)
doAssert SumAudit.op(2,3) == 5 and SumAudit.e() == 0
doAssert MaxAudit.op(-3,-5) == -3 and MaxAudit.e() == low(int)
doAssert MinAudit.op(3,5) == 3 and MinAudit.e() == high(int)
doAssert GroupAudit.inv(5) == -5 and GroupAudit.e() == 0
