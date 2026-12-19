import std/rationals
import atcoder/extra/math/simplex

type Q = Rational[int]
converter fromInt(value: int): Q = value // 1
proc getEps(_: typedesc[Q]): Q = 0 // 1
proc clone(value: Q): Q = value
proc q(value: int): Q = value // 1

let fixed = twoStageSimplex(@[@[q(-1)]], @[q(0)], @[q(-1)])
let falseOptimum = twoStageSimplex(@[@[q(-1),q(0)],@[q(1),q(1)]],
                                   @[q(0),q(1)], @[q(-1),q(0)])
echo "one-row=", fixed.status, " two-row=", falseOptimum.status,
     " v=",falseOptimum.v, " x=",falseOptimum.x
doAssert fixed.status==OPTIMAL and fixed.v==q(0) and fixed.x== @[q(0)], "artificial variable left in basis"
doAssert falseOptimum.status==OPTIMAL and falseOptimum.v==q(0) and falseOptimum.x== @[q(0),q(1)]

let duplicated=twoStageSimplex(@[@[q(1)],@[q(2)],@[q(0)]],@[q(1),q(2),q(0)],@[q(3)])
doAssert duplicated.status==OPTIMAL and duplicated.v==q(3) and duplicated.x== @[q(1)]
let inconsistent=twoStageSimplex(@[@[q(1)],@[q(1)]],@[q(1),q(2)],@[q(1)])
doAssert inconsistent.status==NOSOLUTION
let negativeRhs=twoStageSimplex(@[@[q(1)]],@[q(-1)],@[q(1)])
doAssert negativeRhs.status==NOSOLUTION
let unbounded=twoStageSimplex(@[@[q(1),q(-1)]],@[q(0)],@[q(-1),q(0)])
doAssert unbounded.status==UNBOUNDED
let redundantOnly=twoStageSimplex(@[@[q(0)]],@[q(0)],@[q(-1)])
doAssert redundantOnly.status==UNBOUNDED
let degenerate=twoStageSimplex(@[@[q(1),q(1)]],@[q(0)],@[q(-1),q(0)])
doAssert degenerate.status==OPTIMAL and degenerate.x== @[q(0),q(0)]
let near=twoStageSimplex(@[@[q(1),q(1)],@[q(1),1025//1024]],
                        @[q(1),2049//2048], @[q(-1),q(0)])
doAssert near.status==OPTIMAL and near.x== @[1//2,1//2] and near.v== -1//2
echo "exact Phase I oracle passed"
