when not declared ATCODER_MINCOSTFLOW_LOWERBOUND_HPP:
  const ATCODER_MINCOSTFLOW_LOWERBOUND_HPP* = 1
  import atcoder/maxflow
  import atcoder/extra/graph/mincostflow_generalized
  import std/options
  import atcoder/extra/graph/internal/lower_flow_cost
  
  type MinCostFlowLowerBound*[Cap, Cost] = object
    flow: MCFGraph[Cap, Cost, GRAPHTYPE_POSITIVEEDGE]
    in_cap: seq[Cap]
    userEdges: seq[int]
    lowerBounds: seq[Cap]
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
    self.lowerBounds.add(low)
  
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

  proc capacityFeasible[Cap, Cost](self: MinCostFlowLowerBound[Cap, Cost],
                                  source, sink: int): bool =
    var graph = initMaxFlow[Cap](self.V + 2)
    for edgeId in self.userEdges:
      let edge = self.flow.get_edge(edgeId)
      graph.add_edge(edge.src, edge.dst, edge.cap)
    var demand = Cap(0)
    for i, balance in self.in_cap:
      if balance > 0:
        graph.add_edge(self.X, i, balance)
        demand += balance
      elif balance < 0:
        graph.add_edge(i, self.Y, -balance)
    if source >= 0:
      # A feasible path decomposition never needs more than the total demand
      # through the artificial return edge.
      graph.add_edge(sink, source, demand)
    graph.flow(self.X, self.Y, demand) == demand

  proc can_flow*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost]): bool =
    ## Test the original circulation using only capacities and lower bounds.
    self.capacityFeasible(-1, -1)

  proc can_flow*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], s, t: int): bool =
    ## Test a nonnegative s-to-t flow without solving a cost problem.
    assert s in 0..<self.V and t in 0..<self.V and s != t
    self.capacityFeasible(s, t)

  proc feasibleStartingFlow[Cap, Cost](self: MinCostFlowLowerBound[Cap, Cost], s, t: int, minimum: static[bool]): Option[Cap] =
    var demand = Cap(0)
    for balance in self.in_cap:
      if balance > 0: demand += balance
    if demand == 0: return some(Cap(0))
    var graph = initMaxFlow[Cap](self.V + 2)
    for id in self.userEdges:
      let e = self.flow.get_edge(id)
      graph.add_edge(e.src, e.dst, e.cap)
    for v, balance in self.in_cap:
      if balance > 0:
        graph.add_edge(self.X, v, balance)
      elif balance < 0:
        graph.add_edge(v, self.Y, -balance)
    let returnEdge = graph.add_edge(t, s, demand)
    if graph.flow(self.X, self.Y, demand) != demand: return none(Cap)
    let witness = graph.get_edge(returnEdge).flow
    when minimum:
      if witness == 0: return some(witness)
      for id in self.userEdges.len..returnEdge:
        graph.change_edge(id, Cap(0), Cap(0))
      let cancelled = graph.flow(t, s, witness)
      some(witness - cancelled)
    else:
      some(witness)

  proc needsWidePhase[Cap, Cost: SomeSignedInt](self: MinCostFlowLowerBound[Cap,Cost]): bool =
    # Conservative bound for both phases, including an upper bound on all
    # flow contributing to the optimization phase's intermediate objectives.
    var upper = 0'i64
    var maxUnit = 0'i64
    for i, id in self.userEdges:
      let e = self.flow.get_edge(id)
      let edgeUpper = int64(self.lowerBounds[i] + e.cap)
      if upper > int64.high - edgeUpper: upper = int64.high
      else: upper += edgeUpper
      if e.cap == 0: continue
      let unit = int64(e.cost)
      if unit == int64.low: return true
      maxUnit = max(maxUnit, abs(unit))
    let vertices = int64(self.V) + 2
    maxUnit > int64.high div 32 div vertices div vertices div max(1'i64,upper)

  proc boundedCostSlopePhase[Cap, Cost, WorkCost, PhaseTotal](
      self: MinCostFlowLowerBound[Cap, Cost], s, t: int,
      lastWitness: var seq[Cap], checkWitness: static[bool], fullCurve: static[bool], workType: typedesc[WorkCost], totalType: typedesc[PhaseTotal]):
      Option[seq[(Cap, Cost)]] =
    assert s in 0..<self.V and t in 0..<self.V and s != t
    let startingFlow = self.feasibleStartingFlow(s,t,fullCurve)
    if startingFlow.isNone: return none(seq[(Cap, Cost)])
    let start = startingFlow.get
    template liftCost(x: untyped): untyped =
      when WorkCost is BoundedWideDistance: wideDistance(x)
      else: WorkCost(x)

    # Complement variable flow on negative-cost arcs. The demand phase then
    # starts with signed constants and nonnegative costs on all usable arcs.
    var seed = initMCFGraph[Cap, WorkCost, GRAPHTYPE_POSITIVEEDGE](self.V + 2)
    var balances = self.in_cap
    balances[s] += start
    balances[t] -= start
    var complemented = newSeq[bool](self.userEdges.len)
    var simple = true
    for i, id in self.userEdges:
      let edge = self.flow.get_edge(id)
      if self.lowerBounds[i] != 0: simple = false
      if edge.cap == 0:
        seed.add_edge(edge.src, edge.dst, Cap(0), default(WorkCost))
      elif edge.cost < 0:
        simple = false
        complemented[i] = true
        balances[edge.src] -= edge.cap
        balances[edge.dst] += edge.cap
        seed.add_edge(edge.dst, edge.src, edge.cap, (when WorkCost is BoundedWideDistance: distanceNegate(liftCost(edge.cost))
           else: -liftCost(edge.cost)))
      else:
        seed.add_edge(edge.src, edge.dst, edge.cap, liftCost(edge.cost))
    var demand = Cap(0)
    for v, balance in balances:
      if balance > 0:
        seed.add_edge(self.X, v, balance, default(WorkCost))
        demand += balance
      elif balance < 0:
        seed.add_edge(v, self.Y, -balance, default(WorkCost))

    if simple:
      var unusedPotentials: seq[WorkCost]
      let points = internalMcfSlopeWithPotentials(seed,s,t,Cap.high,unusedPotentials,false,totalType)
      when checkWitness:
        lastWitness.setLen(self.userEdges.len)
        for i in 0..<lastWitness.len: lastWitness[i] = seed.get_edge(i).flow
      when WorkCost is Cost:
        return some(points)
      else:
        let first = if fullCurve: 0 else: points.high
        var resultPoints = newSeqOfCap[(Cap,Cost)](points.len-first)
        var costs: LowerFlowCostSum[Cost]
        for i in first..points.high:
          when WorkCost is BoundedWideDistance:
            resultPoints.add((points[i].cap,costs.finishWide(points[i].cap,points[i].cost,default(WorkCost),default(WorkCost))))
          else:
            resultPoints.add((points[i].cap,costs.finish(points[i].cap,points[i].cost,default(WorkCost),default(WorkCost))))
        return some(resultPoints)

    var potentials: seq[WorkCost]
    if demand == 0:
      potentials = newSeq[WorkCost](self.V + 2)
    else:
      let solved = internalMcfSlopeWithPotentials(seed,self.X,self.Y,demand,potentials,true,totalType,false)
      if solved[^1].cap != demand: return none(seq[(Cap, Cost)])

    # Both original residual directions have nonnegative reduced cost under
    # the retained demand-phase potentials. Omit all auxiliary demand arcs.
    var residual = initMCFGraph[Cap, WorkCost, GRAPHTYPE_POSITIVEEDGE](self.V)
    var extra = newSeq[Cap](self.userEdges.len)
    var forward, backward: seq[int]
    when checkWitness:
      forward = newSeq[int](self.userEdges.len)
      backward = newSeq[int](self.userEdges.len)
    var baseCost = Cost(0)
    when Cap is SomeSignedInt and Cost is SomeSignedInt:
      var costs: LowerFlowCostSum[Cost]
    for i, id in self.userEdges:
      let edge = self.flow.get_edge(id)
      let x = seed.get_edge(i).flow
      extra[i] = if complemented[i]: edge.cap - x else: x
      let actual = self.lowerBounds[i] + extra[i]
      when Cap is SomeSignedInt and Cost is SomeSignedInt:
        costs.addTerm(actual,edge.cost)
      else:
        if actual != 0:
          baseCost += Cost(actual) * edge.cost
      when checkWitness:
        forward[i] = -1
        backward[i] = -1
      if extra[i] < edge.cap:
        let reduced =
          when WorkCost is BoundedWideDistance:
            distanceSub(distanceAdd(liftCost(edge.cost),potentials[edge.src]),potentials[edge.dst])
          else: liftCost(edge.cost) + potentials[edge.src] - potentials[edge.dst]
        when WorkCost is BoundedWideDistance: doAssert nonnegativeDistance(reduced)
        else: doAssert reduced >= 0
        let arc = residual.add_edge(edge.src, edge.dst, edge.cap - extra[i], reduced)
        when checkWitness: forward[i] = arc
      if extra[i] > Cap(0):
        let reduced =
          when WorkCost is BoundedWideDistance:
            distanceSub(distanceSub(potentials[edge.dst],potentials[edge.src]),liftCost(edge.cost))
          else: potentials[edge.dst] - potentials[edge.src] - liftCost(edge.cost)
        when WorkCost is BoundedWideDistance: doAssert nonnegativeDistance(reduced)
        else: doAssert reduced >= 0
        let arc = residual.add_edge(edge.dst, edge.src, extra[i], reduced)
        when checkWitness: backward[i] = arc
    var unusedPotentials: seq[WorkCost]
    let curve = internalMcfSlopeWithPotentials(residual,s,t,Cap.high-start,unusedPotentials,false,totalType)
    let firstPoint = if fullCurve: 0 else: curve.high
    var answer = newSeqOfCap[(Cap, Cost)](curve.len - firstPoint)
    for k in firstPoint..curve.high:
      let (amount, cost) = curve[k]
      when WorkCost is BoundedWideDistance:
        answer.add((start + amount,costs.finishWide(amount,cost,potentials[s],potentials[t])))
      elif Cap is SomeSignedInt and Cost is SomeSignedInt:
        answer.add((start + amount,costs.finish(amount,cost,potentials[s],potentials[t])))
      else:
        let correction = if amount == 0: Cost(0)
                         else: (potentials[t] - potentials[s]) * Cost(amount)
        answer.add((start + amount, baseCost + cost + correction))
    when checkWitness:
      lastWitness = self.lowerBounds
      for i in 0..<self.userEdges.len:
        lastWitness[i] += extra[i]
        if forward[i] >= 0: lastWitness[i] += residual.get_edge(forward[i]).flow
        if backward[i] >= 0: lastWitness[i] -= residual.get_edge(backward[i]).flow
    some(answer)

  proc boundedCostSlope[Cap, Cost](
      self: MinCostFlowLowerBound[Cap, Cost], s, t: int,
      lastWitness: var seq[Cap], checkWitness: static[bool], fullCurve: static[bool] = true):
      Option[seq[(Cap, Cost)]] =
    when Cap is SomeSignedInt and Cost is SomeSignedInt:
      if self.needsWidePhase:
        return self.boundedCostSlopePhase(s,t,lastWitness,checkWitness,fullCurve,
                                          BoundedWideDistance,BoundedWideTotal)
      self.boundedCostSlopePhase(s,t,lastWitness,checkWitness,fullCurve,int64,int64)
    else:
      self.boundedCostSlopePhase(s,t,lastWitness,checkWitness,fullCurve,Cost,Cost)

  proc max_flow*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], s, t:int):Option[(Cap, Cost)] =
    var unused: seq[Cap]
    let points = self.boundedCostSlope(s,t,unused,false,false)
    if points.isSome: some(points.get[^1]) else: none((Cap, Cost))

  proc slope*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], s, t:int):Option[seq[(Cap, Cost)]] =
    var unused: seq[Cap]
    self.boundedCostSlope(s,t,unused,false)
