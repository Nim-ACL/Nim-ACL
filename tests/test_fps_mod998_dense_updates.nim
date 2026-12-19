import std/sequtils
import atcoder/modint
import atcoder/extra/math/formal_power_series
for n in [0,1,3,4,5,8,9,59,60,61,63,64,65,129,65536,131073]:
  type Mint=modint998244353
  var a,b: seq[Mint]
  for i in 0..<n:
    a.add(Mint.init(i+1))
    if i mod 2==0: b.add(Mint.init(-2*i-1))
  for sign in [1,-1]:
    for swapInputs in [false,true]:
      let lhs=if swapInputs: b else: a
      let rhs=if swapInputs: a else: b
      let lhsSaved = lhs.mapIt(it.val)
      let rhsSaved = rhs.mapIt(it.val)
      let result = if sign==1: lhs+rhs else: lhs-rhs
      var dest=newSeq[Mint](lhs.len)
      for i,x in lhs: dest[i]=x
      if sign==1: dest+=rhs
      else: dest-=rhs
      doAssert dest==result and dest.len==max(lhs.len,rhs.len)
      for i in 0..<dest.len:
        let x=if i<lhs.len: lhsSaved[i] else: 0
        let y=if i<rhs.len: rhsSaved[i] else: 0
        doAssert dest[i]==Mint.init(x+sign*y)
      doAssert lhs.mapIt(it.val)==lhsSaved and rhs.mapIt(it.val)==rhsSaved
  var both = newSeq[Mint](n)
  for i in 0..<n: both[i]=a[i]
  both += both
  for i in 0..<n: doAssert both[i]==a[i]*2
  var shared=both
  both -= shared
  for x in both: doAssert x==Mint.init(0)
echo "target oracles PASS"
