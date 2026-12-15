import std/random
import atcoder/extra/heuristic/[acceptance,sampling]

var rng = initRand(52)
var reference = initRand(52)
let exact = 9_007_199_254_740_992'i64
doAssert not acceptsTransition(exact,exact+1,minimize,0.0,rng)
doAssert acceptsTransition(exact,exact+1,maximize,0.0,rng)
doAssert float(exact)==float(exact+1)
doAssert rng.next==reference.next
doAssert not acceptsTransition(low(int64),high(int64),minimize,1.0,rng)
discard reference.next
doAssert rng.next==reference.next
doAssert not acceptsTransition(high(int64),low(int64),maximize,1.0,rng)
discard reference.next
doAssert rng.next==reference.next
doAssert acceptsTransition(high(uint64),0'u64,minimize,0.0,rng)
doAssert not acceptsTransition(0'u64,high(uint64),minimize,0.0,rng)
doAssert rng.next==reference.next

for weights in [@[0.0,4,0,1,3,0], @[1e308,1.0,1e308], @[1.0,1e-100,0.0]]:
  let prepared = prepareWeights(weights)
  for i in 0..<4096:
    doAssert chooseWeighted(rng,prepared)==chooseWeighted(reference,weights)
  doAssert rng.next==reference.next
