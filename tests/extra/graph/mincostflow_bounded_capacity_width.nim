import std/options
include atcoder/extra/graph/mincostflow_lowerbound

proc wideComponent[C: SomeSignedInt](capacity: C) =
  var g = initMinCostFlowLowerBound[C, int64, GRAPHTYPE_POSITIVEEDGE](6)
  g.add_edge(0, 1, C(1), C(1), 1'i64)
  g.add_edge(0, 1, C(0), C(1), 2'i64)
  g.add_edge(2, 3, C(0), capacity, -1'i64)
  g.add_edge(2, 3, C(0), capacity, -1'i64)
  g.add_edge(4, 5, C(0), capacity, -1'i64)
  g.add_edge(3, 2, C(0), C(3), 0'i64)
  g.add_edge(5, 4, C(0), C(2), 1'i64)
  doAssert g.can_flow(0, 1)
  var witness: seq[C]
  let curve = g.boundedCostSlope(0, 1, witness, true).get
  doAssert curve == @[(C(1), -2'i64), (C(2), 0'i64)]
  doAssert g.max_flow(0, 1).get == (C(2), 0'i64)
  doAssert g.slope(0, 1).get == curve
  var net: array[6, int64]
  var cost = 0'i64
  for i, id in g.userEdges:
    let edge = g.flow.get_edge(id)
    let amount = int64(witness[i])
    doAssert amount in int64(g.lowerBounds[i])..int64(g.lowerBounds[i]+edge.cap)
    net[edge.src] += amount
    net[edge.dst] -= amount
    cost += amount * edge.cost
  doAssert net == [2'i64,-2,0,0,0,0] and cost == 0
  doAssert witness[2] + witness[3] == C(3) and witness[5] == C(3)
  doAssert witness[4] == witness[6]

proc splitOriginalDemand[C: SomeSignedInt](capacity: C) =
  var g = initMinCostFlowLowerBound[C, int64, GRAPHTYPE_POSITIVEEDGE](6)
  g.add_edge(0, 1, C(0), C(1), 1'i64)
  for (u,v) in [(2,3),(4,5)]:
    g.add_edge(u,v,capacity,capacity,0'i64)
    g.add_edge(v,u,C(0),capacity,0'i64)
  doAssert g.can_flow()
  doAssert g.max_flow(0,1).get == (C(1),1'i64)
  doAssert g.slope(0,1).get == @[(C(0),0'i64),(C(1),1'i64)]
  var infeasible = initMinCostFlowLowerBound[C, int64, GRAPHTYPE_POSITIVEEDGE](6)
  for (u,v) in [(2,3),(4,5)]:
    infeasible.add_edge(u,v,capacity,capacity,0'i64)
  doAssert not infeasible.can_flow()
  doAssert infeasible.max_flow(0,1).isNone

proc exactAndExcess[C: SomeSignedInt]() =
  var g = initMinCostFlowLowerBound[C,int64,GRAPHTYPE_POSITIVEEDGE](2)
  g.add_edge(0,1,C(0),C.high,0'i64)
  doAssert g.max_flow(0,1).get == (C.high,0'i64)
  g.add_edge(0,1,C(0),C(1),0'i64)
  for full in [false,true]:
    var overflow = false
    try:
      if full: discard g.slope(0,1)
      else: discard g.max_flow(0,1)
    except OverflowDefect:
      overflow = true
    doAssert overflow and g.can_flow(0,1)

wideComponent(80'i8)
wideComponent(20000'i16)
wideComponent(1_500_000_000'i32)
wideComponent(int64.high)
wideComponent(int.high)
splitOriginalDemand(80'i8)
splitOriginalDemand(int64.high)
exactAndExcess[int8]()
exactAndExcess[int64]()

block:
  var g = initMinCostFlowLowerBound[int8,int8,GRAPHTYPE_POSITIVEEDGE](4)
  g.add_edge(0,1,0'i8,1'i8,1'i8)
  g.add_edge(2,3,0'i8,80'i8,-2'i8)
  g.add_edge(3,2,0'i8,80'i8,0'i8)
  var overflow = false
  try: discard g.max_flow(0,1)
  except OverflowDefect: overflow = true
  doAssert overflow and g.can_flow(0,1)

# Small independent oracle: enumerate original edges, keep only balanced
# solutions, and minimize the original-edge objective at each flow.
block:
  const edges = [(0,1,1,1,1),(0,1,0,1,2),(2,3,0,4,-1),
                 (2,3,0,4,-1),(3,2,0,3,0)]
  var g = initMinCostFlowLowerBound[int8,int8,GRAPHTYPE_POSITIVEEDGE](4)
  for (u,v,lo,hi,c) in edges: g.add_edge(u,v,int8(lo),int8(hi),int8(c))
  var optimum = [int.high,int.high,int.high]
  for a in 0..1:
    for b in 0..4:
      for c in 0..4:
        for d in 0..3:
          if b+c == d:
            optimum[1+a] = min(optimum[1+a], 1+2*a-b-c)
  let curve = g.slope(0,1).get
  doAssert curve == @[(1'i8,int8(optimum[1])),(2'i8,int8(optimum[2]))]
echo "capacity width, residual witness and independent cost verified"
