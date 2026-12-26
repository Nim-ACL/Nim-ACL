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

    template graphObserve*(kind, key, before, after: untyped) =
      if activeGraphTrace != nil:
        if activeGraphTrace[].events.len < activeGraphTrace[].limit:
          discard activeGraphTrace[].appendEvent(kind,key,before,after,
            source=instantiationInfo().filename & ":" & $instantiationInfo().line)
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
            source=instantiationInfo().filename & ":" & $instantiationInfo().line)
          let event = addr activeGraphTrace[].events[id-1]
          event[].hasCandidate = true
          event[].candidate = proposed
          event[].decision = if accepted: "accepted" else: "rejected"
          event[].reads.add ExecutionRead(key:"edge[" & $u & "][" & $v & "]",
            value: $weight, version: -1)
        else:
          inc activeGraphTrace[].omitted
          activeGraphTrace[].limitReached = true

    proc graphVertex*(trace: var ExecutionTrace, v: int) =
      discard trace.appendEvent("graph/vertex","vertex[" & $v & "]","",$v)

    proc graphEdge*[T](trace: var ExecutionTrace, u,v:int, weight:T) =
      if trace.events.len < trace.limit:
        discard trace.appendEvent("graph/edge","edge[" & $u & "][" & $v & "]","",$weight)
      else:
        inc trace.omitted
        trace.limitReached = true

    proc observeGraph(trace: var ExecutionTrace, g: seq[seq[int]]) =
      for u in 0..<g.len:
        trace.graphVertex(u)
        for v in g[u]: trace.graphEdge(u,v,1)

    proc observeGraph[G: Graph](trace: var ExecutionTrace, g:G) =
      # Read actual materialized adjacency only. Never invoke a neighbor callback.
      when G.U is int and G.T is SomeNumber and G.useId is USEID_FALSE and G.adjType is ADJTYPE_SEQ:
        for u in 0..<g.len:
          trace.graphVertex(u)
          for e in g.adj[u]: trace.graphEdge(u,e.dst,e.weight)

    template traceGraph*(trace, graph, body: untyped) =
      block:
        when compiles(observeGraph(trace,graph)):
          observeGraph(trace,graph)
        let previous = activeGraphTrace
        activeGraphTrace = addr trace
        try:
          body
        finally:
          activeGraphTrace = previous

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
      var source = -1
      for i in countdown(trace.events.high,0):
        let e = trace.events[i]
        if e.key == key and e.kind in ["graph/start","graph/relax","graph/negative"]:
          if e.after == valueText: source = e.id
          break
      discard trace.appendEvent("graph/final",key,"",valueText)
      trace.checkpoints.add ExecutionCheckpoint(step:0,event:trace.events.len,
        key:key,value:valueText,physicalKey:key,sourceVersion:source)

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
    template traceGraph*(trace,graph,body:untyped) = body
    template traceGraphFile*(graph,body:untyped) = body
    template graphFinal*(trace,v,value:untyped) = discard
    template graphTarget*(trace,v:untyped) = discard
    template graphPath*(trace,path:untyped) = discard
