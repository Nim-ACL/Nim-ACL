when not declared ATCODER_MINCOSTFLOW_LOWERBOUND_HPP:
  const ATCODER_MINCOSTFLOW_LOWERBOUND_HPP* = 1
  import atcoder/maxflow
  import atcoder/extra/graph/mincostflow_generalized
  import std/options
  import atcoder/extra/numeric/int128
  import atcoder/extra/graph/internal/lower_flow_cost
  
  type MinCostFlowLowerBound*[Cap, Cost] = object
    flow: MCFGraph[Cap, Cost, GRAPHTYPE_POSITIVEEDGE]
    in_cap: seq[Cap]
    userEdges: seq[int]
    lowerBounds: seq[Cap]
    X, Y, V:int
    sourceDemand, sinkDemand: seq[int]
    sum:Cap
    capacityBudget, lowerBudget: uint64
  
  proc initMinCostFlowLowerBound*[Cap, Cost, GraphType](V:int):MinCostFlowLowerBound[Cap, Cost] =
    MinCostFlowLowerBound[Cap, Cost](V:V, flow:initMCFGraph[Cap, Cost, GraphType](V + 2), X:V, Y:V + 1, sum:Cap(0), in_cap:newSeq[Cap](V))
  
  func addCapacityBudget(total, amount: uint64): uint64 =
    const beyondInt64 = uint64(int64.high) + 1'u64
    if amount >= beyondInt64 - total: beyondInt64
    else: total + amount

  template liftCapacity(Kind: typedesc, amount: untyped): untyped =
    when Kind is Int128: toInt128(amount)
    else: Kind(amount)

  func publishedCapacity[Cap, WorkCap](value: WorkCap, kind: typedesc[Cap]): Cap =
    when Cap is SomeSignedInt:
      when WorkCap is Int128:
        if value > toInt128(Cap.high):
          raise newException(OverflowDefect, "lower-bound flow is outside Cap")
        Cap(cast[int64](value.low64))
      elif WorkCap is Cap:
        value
      else:
        if value > WorkCap(Cap.high):
          raise newException(OverflowDefect, "lower-bound flow is outside Cap")
        Cap(value)
    else:
      value

  proc add_edge*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], src, dst:int, low, high: Cap, cost:Cost) =
    doAssert src != dst
    self.userEdges.add(self.flow.add_edge(src, dst, high - low, cost))
    when Cap is SomeSignedInt:
      self.capacityBudget = addCapacityBudget(self.capacityBudget, uint64(high))
      self.lowerBudget = addCapacityBudget(self.lowerBudget, uint64(low))
      if self.lowerBudget <= uint64(Cap.high):
        self.in_cap[src] -= low
        self.in_cap[dst] += low
    else:
      self.in_cap[src] -= low
      self.in_cap[dst] += low
    self.lowerBounds.add(low)

  proc originalBalances[Cap, Cost, WorkCap](self: MinCostFlowLowerBound[Cap, Cost],
                                            kind: typedesc[WorkCap]): seq[WorkCap] =
    when Cap is SomeSignedInt:
      if self.lowerBudget > uint64(Cap.high):
        result = newSeq[WorkCap](self.V)
        for i, id in self.userEdges:
          let e = self.flow.get_edge(id)
          let lower = liftCapacity(WorkCap, self.lowerBounds[i])
          result[e.src] -= lower
          result[e.dst] += lower
        return
    when WorkCap is Cap:
      result = self.in_cap
    else:
      result = newSeq[WorkCap](self.V)
      for v, balance in self.in_cap:
        result[v] = liftCapacity(WorkCap, balance)
  
  proc build*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost]) =
    var balances = self.in_cap
    when Cap is SomeSignedInt:
      if self.lowerBudget > uint64(Cap.high):
        # The legacy materialized demand edges still have public capacity.
        # Check all of them before modifying that graph.
        let exact = self.originalBalances(Int128)
        var demand = toInt128(0)
        balances = newSeq[Cap](self.V)
        for v, balance in exact:
          if balance < toInt128(-Cap.high):
            raise newException(OverflowDefect, "legacy build demand is outside Cap")
          balances[v] = if balance < toInt128(0): -publishedCapacity(-balance, Cap)
                        else: publishedCapacity(balance, Cap)
          if balance > toInt128(0): demand += balance
        discard publishedCapacity(demand, Cap)
    if self.sourceDemand.len == 0:
      self.sourceDemand = newSeq[int](self.V)
      self.sinkDemand = newSeq[int](self.V)
      for i in 0..<self.V:
        self.sourceDemand[i] = -1
        self.sinkDemand[i] = -1
    self.sum = Cap(0)
    for i, balance in balances:
      let incoming = if balance > 0: balance else: Cap(0)
      let outgoing = if balance < 0: -balance else: Cap(0)
      self.sum += incoming
      let sourceEdge: int = self.sourceDemand[i]
      if sourceEdge >= 0:
        self.flow.set_edge(sourceEdge, incoming, Cost(0))
      elif incoming > 0:
        self.sourceDemand[i] = self.flow.add_edge(self.X, i, incoming, Cost(0))
      let sinkEdge: int = self.sinkDemand[i]
      if sinkEdge >= 0:
        self.flow.set_edge(sinkEdge, outgoing, Cost(0))
      elif outgoing > 0:
        self.sinkDemand[i] = self.flow.add_edge(i, self.Y, outgoing, Cost(0))

  proc capacityFeasiblePhase[Cap, Cost, WorkCap](self: MinCostFlowLowerBound[Cap, Cost],
                                  source, sink: int, balances: openArray[WorkCap]): bool =
    var graph = initMaxFlow[WorkCap](self.V + 2)
    for edgeId in self.userEdges:
      let edge = self.flow.get_edge(edgeId)
      graph.add_edge(edge.src, edge.dst, liftCapacity(WorkCap, edge.cap))
    var demand = default(WorkCap)
    for i, balance in balances:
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

  proc capacityFeasible[Cap, Cost](self: MinCostFlowLowerBound[Cap, Cost],
                                  source, sink: int): bool =
    when Cap is SomeSignedInt:
      if self.lowerBudget > uint64(Cap.high):
        if self.lowerBudget > uint64(int64.high):
          return self.capacityFeasiblePhase(source, sink, self.originalBalances(Int128))
        return self.capacityFeasiblePhase(source, sink, self.originalBalances(int64))
    self.capacityFeasiblePhase(source, sink, self.in_cap)

  proc can_flow*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost]): bool =
    ## Test the original circulation using only capacities and lower bounds.
    self.capacityFeasible(-1, -1)

  proc can_flow*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], s, t: int): bool =
    ## Test a nonnegative s-to-t flow without solving a cost problem.
    assert s in 0..<self.V and t in 0..<self.V and s != t
    self.capacityFeasible(s, t)

  proc feasibleStartingFlow[Cap, Cost, WorkCap](self: MinCostFlowLowerBound[Cap, Cost], s, t: int, minimum: static[bool],
                                  balances: openArray[WorkCap]): Option[WorkCap] =
    var demand = default(WorkCap)
    for balance in balances:
      if balance > 0: demand += balance
    if demand == 0: return some(default(WorkCap))
    var graph = initMaxFlow[WorkCap](self.V + 2)
    for id in self.userEdges:
      let e = self.flow.get_edge(id)
      graph.add_edge(e.src, e.dst, liftCapacity(WorkCap, e.cap))
    for v, balance in balances:
      if balance > 0:
        graph.add_edge(self.X, v, balance)
      elif balance < 0:
        graph.add_edge(v, self.Y, -balance)
    let returnEdge = graph.add_edge(t, s, demand)
    if graph.flow(self.X, self.Y, demand) != demand: return none(WorkCap)
    let witness = graph.get_edge(returnEdge).flow
    when minimum:
      if witness == 0: return some(witness)
      for id in self.userEdges.len..returnEdge:
        graph.change_edge(id, default(WorkCap), default(WorkCap))
      let cancelled = graph.flow(t, s, witness)
      some(witness - cancelled)
    else:
      some(witness)

  proc needsWidePhase[Cap, Cost: SomeSignedInt](self: MinCostFlowLowerBound[Cap,Cost]): bool =
    # Conservative bound for both phases, including an upper bound on all
    # flow contributing to the optimization phase's intermediate objectives.
    if self.capacityBudget > uint64(int64.high): return true
    var maxUnit = 0'i64
    for id in self.userEdges:
      let e = self.flow.get_edge(id)
      if e.cap == 0: continue
      let unit = int64(e.cost)
      if unit == int64.low: return true
      maxUnit = max(maxUnit, abs(unit))
    let vertices = int64(self.V) + 2
    maxUnit > int64.high div 32 div vertices div vertices div max(1'i64, int64(self.capacityBudget))

  proc boundedCostSlopePhase[Cap, Cost, WorkCap, WorkCost, PhaseTotal](
      self: MinCostFlowLowerBound[Cap, Cost], s, t: int,
      lastWitness: var seq[Cap], checkWitness: static[bool], fullCurve: static[bool], capType: typedesc[WorkCap], workType: typedesc[WorkCost], totalType: typedesc[PhaseTotal]):
      Option[seq[(Cap, Cost)]] =
    assert s in 0..<self.V and t in 0..<self.V and s != t
    var balances = self.originalBalances(WorkCap)
    let startingFlow = self.feasibleStartingFlow(s,t,fullCurve,balances)
    if startingFlow.isNone: return none(seq[(Cap, Cost)])
    let start = startingFlow.get
    let publishedStart = publishedCapacity(start, Cap)
    let flowCeiling =
      when Cap is SomeSignedInt and not (WorkCap is Cap):
        # One excess unit proves that the public maximum is out of range.
        liftCapacity(WorkCap, uint64(Cap.high) + 1'u64)
      else:
        Cap.high
    template liftCost(x: untyped): untyped =
      when WorkCost is BoundedWideDistance: wideDistance(x)
      else: WorkCost(x)

    # Complement variable flow on negative-cost arcs. The demand phase then
    # starts with signed constants and nonnegative costs on all usable arcs.
    var seed = initMCFGraph[WorkCap, WorkCost, GRAPHTYPE_POSITIVEEDGE](self.V + 2)
    balances[s] += start
    balances[t] -= start
    var complemented = newSeq[bool](self.userEdges.len)
    var simple = true
    for i, id in self.userEdges:
      let edge = self.flow.get_edge(id)
      if self.lowerBounds[i] != 0: simple = false
      let capacity = liftCapacity(WorkCap, edge.cap)
      if capacity == default(WorkCap):
        seed.add_edge(edge.src, edge.dst, capacity, default(WorkCost))
      elif edge.cost < 0:
        simple = false
        complemented[i] = true
        balances[edge.src] -= capacity
        balances[edge.dst] += capacity
        seed.add_edge(edge.dst, edge.src, capacity, (when WorkCost is BoundedWideDistance: distanceNegate(liftCost(edge.cost))
           else: -liftCost(edge.cost)))
      else:
        seed.add_edge(edge.src, edge.dst, capacity, liftCost(edge.cost))
    var demand = default(WorkCap)
    for v, balance in balances:
      if balance > 0:
        seed.add_edge(self.X, v, balance, default(WorkCost))
        demand += balance
      elif balance < 0:
        seed.add_edge(v, self.Y, -balance, default(WorkCost))

    if simple:
      var unusedPotentials: seq[WorkCost]
      let points = internalMcfSlopeWithPotentials(seed,s,t,flowCeiling,unusedPotentials,false,totalType)
      discard publishedCapacity(points[^1].cap, Cap)
      when checkWitness:
        lastWitness.setLen(self.userEdges.len)
        for i in 0..<lastWitness.len: lastWitness[i] = publishedCapacity(seed.get_edge(i).flow, Cap)
      when WorkCost is Cost and WorkCap is Cap:
        return some(points)
      else:
        let first = if fullCurve: 0 else: points.high
        var resultPoints = newSeqOfCap[(Cap,Cost)](points.len-first)
        var costs: LowerFlowCostSum[Cost]
        for i in first..points.high:
          let amount = publishedCapacity(points[i].cap, Cap)
          when WorkCost is BoundedWideDistance:
            resultPoints.add((amount,costs.finishWide(amount,points[i].cost,default(WorkCost),default(WorkCost))))
          else:
            resultPoints.add((amount,costs.finish(amount,points[i].cost,default(WorkCost),default(WorkCost))))
        return some(resultPoints)

    var potentials: seq[WorkCost]
    if demand == 0:
      potentials = newSeq[WorkCost](self.V + 2)
    else:
      let solved = internalMcfSlopeWithPotentials(seed,self.X,self.Y,demand,potentials,true,totalType,false)
      if solved[^1].cap != demand: return none(seq[(Cap, Cost)])

    # Both original residual directions have nonnegative reduced cost under
    # the retained demand-phase potentials. Omit all auxiliary demand arcs.
    var residual = initMCFGraph[WorkCap, WorkCost, GRAPHTYPE_POSITIVEEDGE](self.V)
    when checkWitness:
      var extra = newSeq[Cap](self.userEdges.len)
      var forward = newSeq[int](self.userEdges.len)
      var backward = newSeq[int](self.userEdges.len)
    var baseCost = Cost(0)
    when Cap is SomeSignedInt and Cost is SomeSignedInt:
      var costs: LowerFlowCostSum[Cost]
    for i, id in self.userEdges:
      let edge = self.flow.get_edge(id)
      let x: Cap = publishedCapacity(seed.get_edge(i).flow, Cap)
      let additional: Cap = if complemented[i]: edge.cap - x else: x
      when checkWitness: extra[i] = additional
      let actual: Cap = self.lowerBounds[i] + additional
      when Cap is SomeSignedInt and Cost is SomeSignedInt:
        costs.addTerm(actual,edge.cost)
      else:
        if actual != 0:
          baseCost += Cost(actual) * edge.cost
      when checkWitness:
        forward[i] = -1
        backward[i] = -1
      if additional < edge.cap:
        let reduced =
          when WorkCost is BoundedWideDistance:
            distanceSub(distanceAdd(liftCost(edge.cost),potentials[edge.src]),potentials[edge.dst])
          else: liftCost(edge.cost) + potentials[edge.src] - potentials[edge.dst]
        when WorkCost is BoundedWideDistance: doAssert nonnegativeDistance(reduced)
        else: doAssert reduced >= 0
        let arc = residual.add_edge(edge.src, edge.dst, liftCapacity(WorkCap, edge.cap - additional), reduced)
        when checkWitness: forward[i] = arc
      if additional > Cap(0):
        let reduced =
          when WorkCost is BoundedWideDistance:
            distanceSub(distanceSub(potentials[edge.dst],potentials[edge.src]),liftCost(edge.cost))
          else: potentials[edge.dst] - potentials[edge.src] - liftCost(edge.cost)
        when WorkCost is BoundedWideDistance: doAssert nonnegativeDistance(reduced)
        else: doAssert reduced >= 0
        let arc = residual.add_edge(edge.dst, edge.src, liftCapacity(WorkCap, additional), reduced)
        when checkWitness: backward[i] = arc
    var unusedPotentials: seq[WorkCost]
    let curve = internalMcfSlopeWithPotentials(residual,s,t,flowCeiling-start,unusedPotentials,false,totalType)
    discard publishedCapacity(start + curve[^1].cap, Cap)
    let firstPoint = if fullCurve: 0 else: curve.high
    var answer = newSeqOfCap[(Cap, Cost)](curve.len - firstPoint)
    for k in firstPoint..curve.high:
      let cost = curve[k].cost
      let amount = publishedCapacity(curve[k].cap, Cap)
      when WorkCost is BoundedWideDistance:
        answer.add((publishedStart + amount,costs.finishWide(amount,cost,potentials[s],potentials[t])))
      elif Cap is SomeSignedInt and Cost is SomeSignedInt:
        answer.add((publishedStart + amount,costs.finish(amount,cost,potentials[s],potentials[t])))
      else:
        let correction = if amount == 0: Cost(0)
                         else: (potentials[t] - potentials[s]) * Cost(amount)
        answer.add((publishedStart + amount, baseCost + cost + correction))
    when checkWitness:
      lastWitness = self.lowerBounds
      for i in 0..<self.userEdges.len:
        let additional: Cap = extra[i]
        let forwardId: int = forward[i]
        let backwardId: int = backward[i]
        var actual: Cap = self.lowerBounds[i] + additional
        if forwardId >= 0:
          let added: Cap = publishedCapacity(residual.get_edge(forwardId).flow, Cap)
          actual += added
        if backwardId >= 0:
          let removed: Cap = publishedCapacity(residual.get_edge(backwardId).flow, Cap)
          actual -= removed
        lastWitness[i] = actual
    some(answer)

  proc boundedCostSlope[Cap, Cost](
      self: MinCostFlowLowerBound[Cap, Cost], s, t: int,
      lastWitness: var seq[Cap], checkWitness: static[bool], fullCurve: static[bool] = true):
      Option[seq[(Cap, Cost)]] =
    template phase(InternalCap: typedesc): untyped =
      when Cap is SomeSignedInt and Cost is SomeSignedInt:
        when InternalCap is Int128:
          return self.boundedCostSlopePhase(s,t,lastWitness,checkWitness,fullCurve,
                                            InternalCap,BoundedWideDistance,BoundedWideTotal)
        else:
          if self.needsWidePhase:
            return self.boundedCostSlopePhase(s,t,lastWitness,checkWitness,fullCurve,
                                              InternalCap,BoundedWideDistance,BoundedWideTotal)
          return self.boundedCostSlopePhase(s,t,lastWitness,checkWitness,fullCurve,
                                            InternalCap,int64,int64)
      else:
        return self.boundedCostSlopePhase(s,t,lastWitness,checkWitness,fullCurve,
                                          InternalCap,Cost,Cost)
    when Cap is SomeSignedInt and Cost is SomeSignedInt:
      # Original lower bounds and complemented capacities contribute at
      # most the edge budget; the starting terminal flow adds at most
      # the original lower-bound total. Reserve both before arithmetic.
      if self.capacityBudget > uint64(Cap.high) div 2'u64:
        when sizeof(Cap) < sizeof(int64):
          if self.capacityBudget <= uint64(int64.high) div 2'u64: phase(int64)
        phase(Int128)
    phase(Cap)

  proc max_flow*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], s, t:int):Option[(Cap, Cost)] =
    var unused: seq[Cap]
    let points = self.boundedCostSlope(s,t,unused,false,false)
    if points.isSome: some(points.get[^1]) else: none((Cap, Cost))

  proc slope*[Cap, Cost](self: var MinCostFlowLowerBound[Cap, Cost], s, t:int):Option[seq[(Cap, Cost)]] =
    var unused: seq[Cap]
    self.boundedCostSlope(s,t,unused,false)
