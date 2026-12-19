import atcoder/extra/graph/[mincostflow_lowerbound,mincostflow_generalized]
import std/options
var g=initMinCostFlowLowerBound[int64,int64,GRAPHTYPE_POSITIVEEDGE](7)
let cap = int64.high
let price = int64.high-1
# Max flow is int64.high. Terminal phase has three large products;
# the disconnected forced circulation offsets the entire terminal cost.
for v in 0..2: g.add_edge(v,v+1,0,cap,price)
g.add_edge(4,5,cap,cap,-price)
g.add_edge(5,6,cap,cap,-price)
g.add_edge(6,4,cap,cap,-price)
doAssert g.can_flow(0,3)
doAssert g.max_flow(0,3).get==(cap,0'i64)
echo "int128 path phases and Int256 objective cancel exactly"
