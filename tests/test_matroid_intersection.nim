import std/[bitops, random]
import atcoder/extra/graph/matroid_intersection

type Independence = proc (selected: openArray[bool]): bool

proc verify(n: int, first, second: Independence) =
  var selected = newSeq[bool](n)
  let answer = maximumCommonIndependentSet(n,first,second)
  var previous = -1
  for x in answer:
    doAssert x > previous and x < n
    selected[x] = true
    previous = x
  doAssert first(selected) and second(selected)

  var best = 0
  for mask in 0..<(1 shl n):
    let count = countSetBits(mask)
    if count <= best: continue
    for i in 0..<n: selected[i] = ((mask shr i) and 1) != 0
    if first(selected) and second(selected): best = count
  doAssert answer.len == best

var rng = initRand(399)
for count in 0..10:
  for sample in 0..<71:
    var edges = newSeq[(int,int)](count)
    var colorA = newSeq[int](count)
    var colorB = newSeq[int](count)
    for i in 0..<count:
      edges[i] = (rng.rand(4),rng.rand(4))
      colorA[i]=rng.rand(3)
      colorB[i]=rng.rand(3)
    let capA = [rng.rand(3), 1, 2, 1]
    let capB = [1, rng.rand(3), 0, 2]
    let first: Independence = proc (set: openArray[bool]): bool =
      var freq: array[4,int]
      for i,x in set:
        if x: inc freq[colorA[i]]
      for j,count in freq:
        if count > capA[j]: return false
      true
    let second: Independence = proc (set: openArray[bool]): bool =
      var freq: array[4,int]
      for i,x in set:
        if x: inc freq[colorB[i]]
      for j,count in freq:
        if count > capB[j]: return false
      true
    let forest: Independence = proc (set: openArray[bool]): bool =
      var labels = [0,1,2,3,4]
      for i,x in set:
        if not x: continue
        let (a,b)=edges[i]
        let initial=labels[a]
        let replacement=labels[b]
        if initial==replacement: return false
        for label in labels.mitems:
          if label==initial: label=replacement
      true
    verify(count, first, second)
    verify(count, first, forest)
    verify(count, forest, first)

# Greedy can get stuck at edge (0,0). An exchange yields the off-diagonal pair.
let ids = [(0,0),(0,1),(1,0)]
let left: Independence = proc (set: openArray[bool]): bool =
  var seen: array[2,bool]
  for i,x in set:
    if x:
      if seen[ids[i][0]]: return false
      seen[ids[i][0]] = true
  true
let right: Independence = proc (set: openArray[bool]): bool =
  var seen: array[2,bool]
  for i,x in set:
    if x:
      if seen[ids[i][1]]: return false
      seen[ids[i][1]] = true
  true
doAssert maximumCommonIndependentSet(3,left,right) == @[1,2]
echo "2343 brute-force oracle comparisons plus an exchange example"
