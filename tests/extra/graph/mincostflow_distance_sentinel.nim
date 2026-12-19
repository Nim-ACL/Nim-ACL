import atcoder/extra/graph/mincostflow_generalized
when defined(baseline):
  var g=initMCFGraph[int8,int8,GRAPHTYPE_POSITIVEEDGE](2)
  g.add_edge(0,1,1,int8.high)
  let value=g.flow(0,1)
  echo "expected (1,127); actual ",value
  doAssert value==(1'i8,int8.high), "Cost.high was treated as unreachable"
else:
  template direct(I: typedesc) =
    block:
      var g=initMCFGraph[I,I,GRAPHTYPE_POSITIVEEDGE](6)
      g.add_edge(0,1,1,I.high)
      g.add_edge(1,2,1,I(0))
      g.add_edge(0,3,1,I(2))
      g.add_edge(3,2,1,I.high)
      g.add_edge(4,5,1,I(0))
      doAssert g.slope(0,2,I(1))== @[(I(0),I(0)),(I(1),I.high)]
      g.reset()
      doAssert g.flow(4,5)==(I(1),I(0))
      g.reset()
      doAssert g.flow(0,5)==(I(0),I(0))
  direct(int8)
  direct(int)
  block:
    var g=initMCFGraph[int8,int8,GRAPHTYPE_DAG](3)
    g.add_edge(0,1,1,-4)
    g.add_edge(1,2,1,4)
    doAssert g.slope(0,2)== @[(0'i8,0'i8),(1'i8,0'i8)]
  block:
    var g=initMCFGraph[int8,int8,GRAPHTYPE_POSITIVEEDGE](4)
    g.add_edge(0,1,1,2)
    g.add_edge(1,2,1,int8.high)
    doAssert g.flow(0,3)==(0'i8,0'i8)
    var tooWide=false
    try: discard g.flow(0,2)
    except OverflowDefect as e: tooWide=e.msg=="min-cost-flow residual distance exceeds Cost"
    doAssert tooWide
  echo "Reachability, zero, highest finite distance and reduced-cost cancellation passed"
