import atcoder/extra/graph/hungarian

proc check(costs: seq[seq[int]]) =
  let first = costs[0][0] + costs[1][1]
  let second = costs[0][1] + costs[1][0]
  let (best, assignment) = hungarian(costs)
  doAssert assignment == @[0, 1] or assignment == @[1, 0]
  doAssert best == min(first, second)
  doAssert best == costs[0][assignment[0]] + costs[1][assignment[1]]

let sentinel = high(int) div 2
let safe = sentinel div 2
for a in [-safe, -1, 0, 1, safe]:
  for b in [-safe, -1, 0, 1, safe]:
    for c in [-safe, -1, 0, 1, safe]:
      for d in [-safe, -1, 0, 1, safe]:
        check(@[@[a, b], @[c, d]])
for delta in [-1, 0, 1]:
  check(@[@[0, 0], @[sentinel + delta, sentinel + delta]])
  check(@[@[sentinel + delta, sentinel + delta], @[0, 0]])
echo "625 exhaustive 2x2 matrices and six sentinel boundary cases"
