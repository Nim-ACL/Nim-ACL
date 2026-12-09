import atcoder/extra/structure/convex_hull_trick_add_monotone

proc check(inputs: seq[tuple[a,b:int64]]) =
  for reverse in [false,true]:
    for isMin in [false,true]:
      var h=initConvexHullTrickAddMonotone[int64](isMin)
      for i in 0..<inputs.len:
        let point=inputs[if reverse: inputs.len-1-i else: i]
        h.add(point.a,point.b)
      var lo=h
      var hi=h
      for x in -10'i64..10'i64:
        var lowValue=int64.high
        var highValue=int64.low
        for (a,b) in inputs:
          lowValue=min(lowValue,a*x+b)
          highValue=max(highValue,a*x+b)
        doAssert h.query(x)==(if isMin:lowValue else:highValue)
        doAssert lo.query_monotone_inc(x)==(if isMin:lowValue else:highValue)
      for x in countdown(10'i64,-10'i64):
        var lowValue=int64.high
        var highValue=int64.low
        for (a,b) in inputs:
          lowValue=min(lowValue,a*x+b)
          highValue=max(highValue,a*x+b)
        doAssert hi.query_monotone_dec(x)==(if isMin:lowValue else:highValue)
check(@[(0'i64,0'i64),(0'i64,0'i64),(0'i64,1'i64),(1'i64,-3'i64),(1'i64,-2'i64),(2'i64,-6'i64)])
check(@[(-2'i64,8'i64),(-1'i64,4'i64),(0'i64,0'i64),(1'i64,-4'i64),(2'i64,-8'i64)])
check(@[(0'i64,3'i64),(0'i64,3'i64),(0'i64,4'i64)])
var h = initConvexHullTrickAddMonotone[int](false)
h.add(int.low,int.low)
doAssert h.query(0) == int.low
