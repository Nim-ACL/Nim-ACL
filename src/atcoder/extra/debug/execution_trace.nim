when not declared(ATCODER_EXTRA_DEBUG_EXECUTION_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_EXECUTION_TRACE_HPP* = 1
  when defined(naclTraceDP) or defined(naclTraceAll) or defined(naclTraceRecursion) or defined(naclTraceMemo) or defined(naclTraceDS) or defined(naclTraceGraph):
    import std/json

    type
      ExecutionRead* = object
        key*, value*: string
        version*: int
      ExecutionEvent* = object
        id*, parent*: int
        kind*, key*, before*, after*, source*: string
        dependencies*: seq[int]
        reads*: seq[ExecutionRead]
        hasCandidate*: bool
        candidate*, statement*, decision*: string
        selectionKnown*: bool
        selectedDependencies*: seq[int]
      ExecutionCheckpoint* = object
        step*, event*: int
        key*, value*: string
        physicalKey*: string
        sourceVersion*: int
      ExecutionTrace* = object
        events*: seq[ExecutionEvent]
        omitted*, limit*: int
        limitReached*: bool
        checkpoints*: seq[ExecutionCheckpoint]
        omittedCheckpoints*: int

    proc initExecutionTrace*(limit = 1000): ExecutionTrace =
      doAssert limit >= 0
      ExecutionTrace(limit:limit)

    proc appendEvent*(trace: var ExecutionTrace, kind,key,before,after: string,
                      parent = 0, dependencies: seq[int] = @[],
                      source = ""): int =
      if trace.events.len >= trace.limit:
        inc trace.omitted
        trace.limitReached = true
        return -1
      result = trace.events.len + 1
      trace.events.add ExecutionEvent(id:result,parent:parent,kind:kind,key:key,
        before:before,after:after,source:source,dependencies:dependencies)

    proc saveExecution*(trace: ExecutionTrace, path: string,
                        chosen: openArray[int] = []) =
      let payload = %*{"events":trace.events,"omitted":trace.omitted}
      if trace.limitReached: payload["limitReached"] = %true
      if trace.checkpoints.len > 0 or trace.omittedCheckpoints > 0:
        payload["checkpoints"] = %trace.checkpoints
        payload["omittedCheckpoints"] = %trace.omittedCheckpoints
      if chosen.len > 0: payload["chosen"] = %(@chosen)
      writeFile(path, pretty(payload) & "\n")

    template recordExecution*(trace, kind, key, before, after, parent, dependencies: untyped) =
      if trace.events.len < trace.limit:
        discard appendEvent(trace,kind,key,before,after,parent,dependencies,instantiationInfo().filename & ":" & $instantiationInfo().line)
      else:
        inc trace.omitted
        trace.limitReached = true
    template traceValue*(trace, expression: untyped): untyped =
      ## Value expressions only. Evaluate once and record their source spelling.
      block:
        let value = expression
        recordExecution(trace,"value",astToStr(expression),"",$value,0,newSeq[int]())
        value

    template traceInvariant*(trace, condition: untyped) =
      block:
        let passed = condition
        recordExecution(trace,"invariant",astToStr(condition),"",$passed,0,newSeq[int]())
        doAssert passed
  else:
    template recordExecution*(trace, kind, key, before, after, parent, dependencies: untyped) =
      discard

    template traceValue*(trace, expression: untyped): untyped = expression

    template traceInvariant*(trace, condition: untyped) =
      doAssert condition
