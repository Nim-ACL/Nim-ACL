import std/[random, sequtils]
import atcoder/segtree
import atcoder/extra/debug/seg_trace
proc sum(a,b:int):int=a+b
proc zero():int=0
proc concat(a,b:string):string=a&b
proc empty():string=""
var rng=initRand(42042)
var count=0
for n in 0..32:
  for trial in 0..<15:
    var a=newSeq[int](n)
    var b=newSeq[string](n)
    for i in 0..<n:
      a[i]=rng.rand(0..9)
      b[i]= $i & ";"
    var t=initSegTree[int](a,sum,zero)
    var s=initSegTree[string](b,concat,empty)
    when defined(naclTraceDS) or defined(naclTraceAll):
      var log=initExecutionTrace(300)
    traceSeg(log,t):
      for step in 0..<80:
        let l=rng.rand(0..n)
        let r=rng.rand(l..n)
        let limit=rng.rand(0..100)
        if n>0 and step mod 3==0:
          let p=rng.rand(0..<n)
          let value=rng.rand(0..9)
          t[p]=value
          a[p]=value
          doAssert t[p]==value
        else:
          var expected=0
          for i in l..<r:expected+=a[i]
          doAssert t.prod(l..<r)==expected
          if r>l:doAssert t.prod(l..r-1)==expected
        var all=0
        for x in a:all+=x
        doAssert t.all_prod()==all
        var expectedRight=l
        var accumulated=0
        while expectedRight<n and accumulated+a[expectedRight]<=limit:
          accumulated+=a[expectedRight]
          inc expectedRight
        doAssert t.max_right(l,proc(x:int):bool=x<=limit)==expectedRight
        var expectedLeft=r
        accumulated=0
        while expectedLeft>0 and a[expectedLeft-1]+accumulated<=limit:
          dec expectedLeft
          accumulated+=a[expectedLeft]
        doAssert t.min_left(r,proc(x:int):bool=x<=limit)==expectedLeft
        inc count
    traceSeg(log,s):
      for step in 0..<50:
        let l=rng.rand(0..n)
        let r=rng.rand(l..n)
        if n>0 and step mod 3==0:
          let p=rng.rand(0..<n)
          b[p]="Z" & $step
          s.set(p,b[p])
          doAssert s.get(p)==b[p]
        else:
          var expected=""
          for i in l..<r:expected.add b[i]
          doAssert s.prod(l..<r)==expected
        if n>0:doAssert s[^1]==b[^1]
        inc count
echo count," integer/noncommutative operation rounds PASS"
