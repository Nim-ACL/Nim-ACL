when not declared(ATCODER_EXTRA_DEBUG_GRAPH_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_GRAPH_TRACE_HPP* = 1

  when defined(naclTraceGraph) or defined(naclTraceAll):
    import atcoder/extra/debug/execution_trace
    import atcoder/extra/graph/graph_template
    import atcoder/extra/other/inf
    export execution_trace

    template graphAuto*(G, body: untyped) =
      # A custom ID mapping may not preserve the displayed vertex labels.
      when G.U is int and G.T is SomeNumber and G.useId is USEID_FALSE:
        body

    var activeGraphTrace {.threadvar.}: ptr ExecutionTrace
    var activeGraphHint {.threadvar.}: string

    template graphObserve*(kind, key, before, after: untyped) =
      if activeGraphTrace != nil:
        if activeGraphTrace[].events.len < activeGraphTrace[].limit:
          let observedKind = kind
          discard activeGraphTrace[].appendEvent(observedKind,key,before,after,
            source=instantiationInfo().filename & ":" & $instantiationInfo().line,
            valueHint=(if observedKind in ["graph/start","graph/negative","graph/pop","graph/push","graph/push-first","graph/push-last","graph/settle","graph/stale"]: activeGraphHint else: "text"))
        else:
          inc activeGraphTrace[].omitted
          activeGraphTrace[].limitReached = true

    template graphRelax*(u,v,weight,previous,candidateValue,accepted: untyped) =
      if activeGraphTrace != nil:
        if activeGraphTrace[].events.len < activeGraphTrace[].limit:
          let old = $previous
          let proposed = $candidateValue
          let id = activeGraphTrace[].appendEvent("graph/relax","dist[" & $v & "]",
            old,(if accepted: proposed else: old),
            source=instantiationInfo().filename & ":" & $instantiationInfo().line,
            valueHint=traceNumberHint(typeof(previous)))
          let event = addr activeGraphTrace[].events[id-1]
          event[].hasCandidate = true
          event[].candidate = proposed
          event[].candidateHint = traceNumberHint(typeof(candidateValue))
          event[].decision = if accepted: "accepted" else: "rejected"
          event[].reads.add ExecutionRead(key:"edge[" & $u & "][" & $v & "]",
            value: $weight, version: -1, valueHint:traceNumberHint(typeof(weight)))
        else:
          inc activeGraphTrace[].omitted
          activeGraphTrace[].limitReached = true

    proc graphVertex*(trace: var ExecutionTrace, v: int) =
      discard trace.appendEvent("graph/vertex","vertex[" & $v & "]","",$v)

    proc graphEdge*[T](trace: var ExecutionTrace, u,v:int, weight:T) =
      if trace.events.len < trace.limit:
        discard trace.appendEvent("graph/edge","edge[" & $u & "][" & $v & "]","",$weight,valueHint=traceNumberHint(T))
      else:
        inc trace.omitted
        trace.limitReached = true

    template observeAdjacency(trace, count, adjacency, addEdge: untyped) =
      # Reserve most of the event budget for actual search operations.
      let stop = trace.events.len + min(1000, (trace.limit-trace.events.len) div 4)
      block metadata:
        for u {.inject.} in 0..<count:
          if trace.events.len >= stop:
            discard trace.appendEvent("graph/partial","metadata","","prefix only")
            break metadata
          trace.graphVertex(u)
          for e {.inject.} in adjacency:
            if trace.events.len >= stop:
              discard trace.appendEvent("graph/partial","metadata","","prefix only")
              break metadata
            addEdge

    proc observeGraph(trace: var ExecutionTrace, g: seq[seq[int]]) =
      observeAdjacency(trace,g.len,g[u],trace.graphEdge(u,e,1))

    proc observeGraph[G: Graph](trace: var ExecutionTrace, g:G) =
      # Read actual materialized adjacency only. Never invoke a neighbor callback.
      when G.U is int and G.T is SomeNumber and G.useId is USEID_FALSE and G.adjType is ADJTYPE_SEQ:
        observeAdjacency(trace,g.len,g.adj[u],trace.graphEdge(u,e.dst,e.weight))

    template traceGraph*(trace, graph, body: untyped) =
      block:
        when compiles(observeGraph(trace,graph)):
          observeGraph(trace,graph)
        let previous = activeGraphTrace
        let previousHint = activeGraphHint
        activeGraphTrace = addr trace
        when typeof(graph) is Graph:
          activeGraphHint = traceNumberHint(typeof(graph).T)
        elif typeof(graph) is seq[seq[int]]:
          activeGraphHint = traceNumberHint(int)
        else:
          activeGraphHint = ""
        try:
          body
        finally:
          activeGraphTrace = previous
          activeGraphHint = previousHint

    template traceGraphFile*(graph, body: untyped) =
      block:
        var log {.inject.} = initExecutionTrace(4000)
        traceGraph(log,graph):
          body
        log.saveExecution("dp.trace.json")

    proc graphFinal*[T](trace: var ExecutionTrace, v:int, value:T) =
      if trace.checkpoints.len >= trace.limit:
        inc trace.omittedCheckpoints
        return
      let key = "dist[" & $v & "]"
      let valueText = $value
      let hint = when T is string:
        (if activeGraphTrace == addr trace: activeGraphHint else: "")
      else: traceNumberHint(T)
      var source = -1
      for i in countdown(trace.events.high,0):
        let e = trace.events[i]
        if e.key == key and e.kind in ["graph/start","graph/relax","graph/negative"]:
          if e.after == valueText: source = e.id
          break
      discard trace.appendEvent("graph/final",key,"",valueText,valueHint=hint)
      trace.checkpoints.add ExecutionCheckpoint(step:0,event:trace.events.len,
        key:key,value:valueText,valueHint:hint,physicalKey:key,sourceVersion:source)

    proc graphDistance*(value:int, unweighted=false): string =
      if (unweighted and value == -1) or (not unweighted and value == int.inf): "INF"
      elif not unweighted and value == -int.inf: "-INF"
      else: $value

    proc graphTarget*(trace: var ExecutionTrace, v:int) =
      discard trace.appendEvent("graph/target","vertex[" & $v & "]","",$v)

    proc graphPath*(trace: var ExecutionTrace, path: openArray[int]) =
      for i in 0..<path.len:
        discard trace.appendEvent("graph/path","path[" & $i & "]","",$path[i])

  else:
    template graphAuto*(G,body:untyped) = discard
    template graphObserve*(kind,key,before,after:untyped) = discard
    template graphRelax*(u,v,weight,previous,candidateValue,accepted:untyped) = discard
    template graphVertex*(trace,v:untyped) = discard
    template graphEdge*(trace,u,v,weight:untyped) = discard
    template traceGraph*(trace,graph,body:untyped) =
      block:
        body
    template traceGraphFile*(graph,body:untyped) =
      block:
        body
    template graphFinal*(trace,v,value:untyped) = discard
    template graphTarget*(trace,v:untyped) = discard
    template graphPath*(trace,path:untyped) = discard
