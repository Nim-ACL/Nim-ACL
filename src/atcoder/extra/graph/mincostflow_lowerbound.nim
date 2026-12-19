when not declared ATCODER_MINCOSTFLOW_LOWERBOUND_HPP:
  const ATCODER_MINCOSTFLOW_LOWERBOUND_HPP* = 1
  import atcoder/maxflow
  import atcoder/extra/graph/mincostflow_generalized
  import std/options
  
  type MinCostFlowLowerBound*[Cap, Cost] = object
    flow: MCFGraph[Cap, Cost, GRAPHTYPE_POSITIVEEDGE]
    in_cap: seq[Cap]
    userEdges: seq[int]
    up_cap: seq[Cap]
    X, Y, V:int
    sourceDemand, sinkDemand: seq[int]
    sum:Cap
  
  proc initMinCostFlowLowerBound*[Cap, Cost, GraphType](V:int):MinCostFlowLowerBound[Cap, Cost] =
    MinCostFlowLowerBound[Cap, Cost](V:V, flow:initMCFGraph[Cap, Cost, GraphType](V + 2), X:V, Y:V + 1, sum:Cap(0), in_cap:newSeq[Cap](V))
  
  proc add_edge*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], src, dst:int, low, high: Cap, cost:Cost) =
    doAssert src != dst
    self.userEdges.add(self.flow.add_edge(src, dst, high - low, cost))
    self.in_cap[src] -= low
    self.in_cap[dst] += low
    self.up_cap.add(high)
  
  proc build*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost]) =
    if self.sourceDemand.len == 0:
      self.sourceDemand = newSeq[int](self.V)
      self.sinkDemand = newSeq[int](self.V)
      for i in 0..<self.V:
        self.sourceDemand[i] = -1
        self.sinkDemand[i] = -1
    self.sum = Cap(0)
    for i, balance in self.in_cap:
      let incoming = if balance > 0: balance else: Cap(0)
      let outgoing = if balance < 0: -balance else: Cap(0)
      self.sum += incoming
      if self.sourceDemand[i] >= 0:
        self.flow.set_edge(self.sourceDemand[i], incoming, Cost(0))
      elif incoming > 0:
        self.sourceDemand[i] = self.flow.add_edge(self.X, i, incoming, Cost(0))
      if self.sinkDemand[i] >= 0:
        self.flow.set_edge(self.sinkDemand[i], outgoing, Cost(0))
      elif outgoing > 0:
        self.sinkDemand[i] = self.flow.add_edge(i, self.Y, outgoing, Cost(0))

  proc satisfyDemand[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost]): bool =
    let ret = self.flow.flow(self.X, self.Y, self.sum)
    echo "base: ", ret
    ret.cap >= self.sum

  proc capacityFeasible[Cap, Cost](self: MinCostFlowLowerBound[Cap, Cost],
                                  source, sink: int): bool =
    var graph = maxflow.initMaxFlow[Cap](self.V + 2)
    for edgeId in self.userEdges:
      let edge = self.flow.get_edge(edgeId)
      maxflow.add_edge(graph, edge.src, edge.dst, edge.cap)
    var demand = Cap(0)
    for i, balance in self.in_cap:
      if balance > 0:
        maxflow.add_edge(graph, self.X, i, balance)
        demand += balance
      elif balance < 0:
        maxflow.add_edge(graph, i, self.Y, -balance)
    if source >= 0:
      # A feasible path decomposition never needs more than the total demand
      # through the artificial return edge.
      maxflow.add_edge(graph, sink, source, demand)
    maxflow.flow(graph, self.X, self.Y, demand) == demand

  proc can_flow*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost]): bool =
    ## Test the original circulation using only capacities and lower bounds.
    self.capacityFeasible(-1, -1)

  proc can_flow*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], s, t: int): bool =
    ## Test a nonnegative s-to-t flow without solving a cost problem.
    assert s in 0..<self.V and t in 0..<self.V and s != t
    self.capacityFeasible(s, t)

  proc prepareCostFlow[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], s, t: int): bool =
    assert s != t
    self.build()
    self.flow.add_edge(t, s, self.sum, Cost(0))
    self.satisfyDemand()

  proc max_flow*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], s, t:int):Option[(Cap, Cost)] =
    if self.prepareCostFlow(s, t):
#      self.flow.reset
      return self.flow.flow(s, t).some
    else:
      return result.T.none
  
  proc slope*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], s, t:int):Option[seq[(Cap, Cost)]] =
    if self.prepareCostFlow(s, t):
#      self.flow.reset
  #    return self.flow.slope(s, t).some
      return self.flow.slope(s, t).some
    else:
      return result.T.none
  
  
  #flow_t min_flow(int s, int t) {
  #  if(can_flow(s, t)) {
  #    auto ret = flow.INF - latte->cap;
  #    latte->cap = malta->cap = 0;
  #    return ret - flow.max_flow(t, s);
  #  } else {
  #    return -1;
  #  }
  #}
  #
  #void output(int M) {
  #  vector< flow_t > ans(M);
  #  for(int i = 0; i < flow.graph.size(); i++) {
  #    for(auto &e : flow.graph[i]) {
  #      if(!e.isrev && ~e.idx) ans[e.idx] = up[e.idx] - e.cap;
  #    }
  #  }
  #  for(auto &p : ans) cout << p << endl;
  #}
  
  
  
