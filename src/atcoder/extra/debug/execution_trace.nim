when not declared(ATCODER_EXTRA_DEBUG_EXECUTION_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_EXECUTION_TRACE_HPP* = 1
  when defined(naclTraceDP) or defined(naclTraceAll) or defined(naclTraceRecursion) or defined(naclTraceMemo) or defined(naclTraceDS):
    import std/json

    type
      ExecutionEvent* = object
        id*, parent*: int
        kind*, key*, before*, after*, source*: string
        dependencies*: seq[int]
      ExecutionTrace* = object
        events*: seq[ExecutionEvent]
        omitted*, limit*: int

    proc initExecutionTrace*(limit = 1000): ExecutionTrace =
      doAssert limit >= 0
      ExecutionTrace(limit:limit)

    proc appendEvent*(trace: var ExecutionTrace, kind,key,before,after: string,
                      parent = 0, dependencies: seq[int] = @[],
                      source = ""): int =
      if trace.events.len >= trace.limit:
        inc trace.omitted
        return -1
      result = trace.events.len + 1
      trace.events.add ExecutionEvent(id:result,parent:parent,kind:kind,key:key,
        before:before,after:after,source:source,dependencies:dependencies)

    proc saveExecution*(trace: ExecutionTrace, path: string) =
      writeFile(path, pretty(%*{"events":trace.events,"omitted":trace.omitted}) & "\n")

    template recordExecution*(trace, kind, key, before, after, parent, dependencies: untyped) =
      if trace.events.len < trace.limit:
        discard appendEvent(trace,kind,key,before,after,parent,dependencies,instantiationInfo().filename & ":" & $instantiationInfo().line)
      else:
        inc trace.omitted
  else:
    template recordExecution*(trace, kind, key, before, after, parent, dependencies: untyped) =
      discard
