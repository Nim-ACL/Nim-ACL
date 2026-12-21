import std/[algorithm, random]
import atcoder/extra/graph/hungarian

proc checkBoundaries() =
  for cost in [high(int) div 2, high(int) div 2 + 1, high(int), -high(int)]:
    let (total, assignment) = hungarian(@[@[cost]])
    doAssert total == cost and assignment == @[0]
  let sentinel = high(int) div 2
  let (minimal, exactAssignment) = hungarian(@[@[0,0], @[sentinel+1,sentinel+1]])
  doAssert minimal == sentinel+1
  doAssert exactAssignment.len == 2 and exactAssignment[0] != exactAssignment[1]
  let (bounded, permutation) = hungarian(@[@[sentinel, sentinel+2], @[1,1]])
  doAssert bounded == sentinel+1 and permutation == @[0,1]

  var rng = initRand(43)
  for size in 1..6:
    for trial in 0..<24:
      var costs = newSeq[seq[int]](size)
      for i in 0..<size:
        costs[i] = newSeq[int](size)
        for j in 0..<size: costs[i][j] = rng.rand(40)-20
      let (found, assignment) = hungarian(costs)
      var order = newSeq[int](size)
      for i in 0..<size: order[i] = i
      var best = high(int)
      while true:
        var sum = 0
        for i,j in order: sum += costs[i][j]
        best=min(best,sum)
        if not order.nextPermutation(): break
      var sum=0
      var seen=newSeq[bool](size)
      for i,j in assignment:
        doAssert j in 0..<size and not seen[j]
        seen[j]=true
        sum+=costs[i][j]
      doAssert sum==found and found==best
  echo "bounded finite costs and 144 permutation oracles"

checkBoundaries()
