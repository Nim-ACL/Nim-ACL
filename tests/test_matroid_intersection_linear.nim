import std/[bitops, random]
import atcoder/extra/graph/matroid_intersection

type Column = array[4, int]

proc linearOracle(columns: seq[Column], p: int): proc (selected: openArray[bool]): bool =
  result = proc (selected: openArray[bool]): bool =
    var rows: array[4, Column]
    var pivot: array[4, bool]
    for index, yes in selected:
      if not yes: continue
      var vector = columns[index]
      var inserted = false
      for j in 0..3:
        if vector[j] == 0: continue
        if pivot[j]:
          let quotient = vector[j]
          for k in j..3:
            vector[k] = (vector[k] - quotient * rows[j][k] + p*p) mod p
        else:
          let scale = vector[j] # Every nonzero element is self-inverse in F2 and F3.
          for k in j..3: rows[j][k] = vector[k]*scale mod p
          pivot[j] = true
          inserted = true
          break
      if not inserted: return false
    return true

proc independentBrute(columns: seq[Column], mask,p: int): bool =
  var indices: seq[int]
  var cases=1
  for i in 0..<columns.len:
    if ((mask shr i) and 1) == 1:
      indices.add(i)
      cases *= p
  if indices.len>4: return false
  for encoded in 1..<cases:
    var code=encoded
    var sum: Column
    for index in indices:
      let factor=code mod p
      code=code div p
      for j in 0..3: sum[j]=(sum[j]+factor*columns[index][j]) mod p
    if sum == [0,0,0,0]: return false
  return true

var rng = initRand(409)
for p in [2,3]:
  for n in 0..8:
    for trial in 0..<16:
      var a,b = newSeq[Column](n)
      for i in 0..<n:
        for j in 0..3:
          a[i][j]=rng.rand(p-1)
          b[i][j]=rng.rand(p-1)
      let left=linearOracle(a,p)
      let right=linearOracle(b,p)
      let answer=maximumCommonIndependentSet(n,left,right)
      var received, previous = 0
      previous = -1
      for i in answer:
        doAssert i>previous and i<n
        received = received or (1 shl i)
        previous = i
      doAssert independentBrute(a,received,p) and independentBrute(b,received,p)
      var best=0
      for mask in 0..<(1 shl n):
        let count=countSetBits(mask)
        if count>best and independentBrute(a,mask,p) and independentBrute(b,mask,p):
          best=count
      doAssert answer.len==best
echo "288 linear matroid intersections checked with independent coefficient enumeration"
