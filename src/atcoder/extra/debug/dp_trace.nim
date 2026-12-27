when not declared(ATCODER_EXTRA_DEBUG_DP_TRACE_HPP):
  const ATCODER_EXTRA_DEBUG_DP_TRACE_HPP* = 1

  template candidateDP*(value: untyped): untyped = value

  when not (defined(naclTraceDP) or defined(naclTraceAll)):
    template traceDP*(trace, dp, body: untyped): untyped = body
    template checkpointDP*(trace, step, key, value: untyped, physicalKey: untyped = "") = discard
    template checkpointDPRow*(trace, step, values: untyped, prefix: untyped = "", physicalPrefix: untyped = "") = discard
    template traceDPRow*(trace, step, dp, body: untyped): untyped = body
    template invalidateDP*(trace: untyped) = discard
    template invalidateDP*(trace, arrayName: untyped) = discard
    template traceDPFile*(dp, body: untyped): untyped = body
    template traceDPChoice*(trace, dp, accepted, body: untyped): untyped = body
    template traceDPSelect*(trace, dp, accepted, body: untyped): untyped = body
  else:
    import std/[json, macros, strutils, tables]
    import atcoder/extra/debug/execution_trace

    type
      DPRead* = object
        key*, value*, valueHint*: string
        version*: int
      DPUpdate* = object
        id*: int
        key*, before*, after*, operation*, source*, valueHint*: string
        previous*: int
        hasCandidate*: bool
        candidate*, candidateHint*, statement*, decision*: string
        selectionKnown*: bool
        selectedDependencies*: seq[int]
        reads*: seq[DPRead]
      DPTrace* = object
        updates*: seq[DPUpdate]
        limit*: int
        prefix*: string
        omitted*, attempted*: int
        limitReached*: bool
        axes: seq[string]
        firstUpdate, lastUpdate: int
        checkpoints*: seq[ExecutionCheckpoint]
        omittedCheckpoints*: int
        latest: Table[string,int]
        unknownHistory: bool
        unknownArrays: seq[string]

    proc initDPTrace*(limit = 1000, prefix = "", axes = "",
                      firstUpdate = 1, lastUpdate = int.high): DPTrace =
      doAssert limit >= 0
      doAssert firstUpdate >= 1 and firstUpdate <= lastUpdate
      result = DPTrace(limit:limit,prefix:prefix,firstUpdate:firstUpdate,lastUpdate:lastUpdate)
      if axes.len > 0:
        for axis in axes.split(','): result.axes.add axis.strip()

    proc invalidateDP*(trace: var DPTrace) =
      ## Called after an opaque update, for example by an aliased row or a proc.
      trace.latest.clear()
      trace.unknownHistory = true

    proc invalidateDP*(trace: var DPTrace, arrayName: string) =
      ## Invalidate a named array in a multi-array trace after an opaque write.
      ## Invalidate all potentially affected namespaces if storage aliases.
      doAssert arrayName.len > 0
      let prefix = arrayName & "["
      var affected: seq[string]
      for key in trace.latest.keys:
        if key.startsWith(prefix): affected.add key
      for key in affected: trace.latest.del(key)
      if arrayName notin trace.unknownArrays: trace.unknownArrays.add arrayName

    proc versionOf(trace: DPTrace, key: string): int =
      var unknown = trace.unknownHistory
      if not unknown and trace.unknownArrays.len > 0:
        let bracket = key.find('[')
        if bracket > 0: unknown = key[0..<bracket] in trace.unknownArrays
      trace.latest.getOrDefault(key, (if unknown: -1 else: 0))

    proc matchesFilter(trace: DPTrace, key: string): bool =
      if trace.prefix.len > 0 and not key.startsWith(trace.prefix): return false
      if trace.axes.len == 0: return true
      var pos = key.find('[')
      for axis in trace.axes:
        if pos < 0 or pos >= key.len or key[pos] != '[': return false
        let stop = key.find(']',pos+1)
        if stop < 0: return false
        if axis != "" and axis != "*" and key[pos+1..<stop] != axis: return false
        pos = stop+1
      true

    proc dpRead[T](trace: DPTrace, reads: var seq[DPRead], key: string, value: T): T =
      reads.add DPRead(key:key,value: $value,valueHint:traceNumberHint(T),
        version: (if trace.matchesFilter(key): trace.versionOf(key) else: -1))
      value

    proc shouldRecordUpdate(trace: var DPTrace, key: string): bool =
      inc trace.attempted
      if trace.attempted < trace.firstUpdate:
        # A skipped earlier write may have changed an initial value.
        trace.unknownHistory = true
        return false
      if (trace.lastUpdate > 0 and trace.attempted > trace.lastUpdate) or not trace.matchesFilter(key): return false
      if trace.updates.len >= trace.limit:
        trace.limitReached = true
        return false
      true

    proc markUnrecordedWrite(trace: var DPTrace, key: string) =
      # Keep the bookkeeping bounded by the retained writes. An unseen key
      # may have changed, but a previously recorded unrelated key is intact.
      trace.unknownHistory = true
      if trace.latest.hasKey(key): trace.latest[key] = -1

    proc dpUpdate(trace: var DPTrace, key, before, after, operation, source: string,
                  reads: sink seq[DPRead], hasCandidate = false,
                  candidate = "", statement = "", valueHint = "", candidateHint = "") =
      let id = trace.updates.len + 1
      let previous = trace.versionOf(key)
      trace.updates.add DPUpdate(id:id,key:key,before:before,after:after,
        operation:operation,source:source,reads:reads,previous:previous,
        hasCandidate:hasCandidate,candidate:candidate,statement:statement,valueHint:valueHint,candidateHint:candidateHint)
      trace.latest[key] = id

    proc traceUpdate*(trace: var DPTrace, key, before, after: string,
                      sources: openArray[tuple[key,value:string]],
                      source = "explicit") =
      ## List only reads observed by the caller before performing this write.
      if trace.shouldRecordUpdate(key):
        var reads: seq[DPRead]
        for read in sources:
          discard dpRead(trace,reads,read.key,read.value)
        trace.dpUpdate(key,before,after,"explicit",source,reads)
      else:
        inc trace.omitted
        trace.markUnrecordedWrite(key)

    proc checkpointDP*[T](trace: var DPTrace, step: int, key: string, value: T,
                          physicalKey = "") =
      ## Observe a logical state. physicalKey is an optional explicit mapping
      ## to traced storage. It must refer to the cell being observed.
      if trace.checkpoints.len < trace.limit:
        let display = $value
        var version = -1
        if physicalKey.len > 0 and trace.matchesFilter(physicalKey):
          version = trace.versionOf(physicalKey)
          if version > 0 and trace.updates[version-1].after != display:
            version = -1
        trace.checkpoints.add ExecutionCheckpoint(step:step,
          event:trace.updates.len,key:key,value:display,valueHint:traceNumberHint(T),
          physicalKey:physicalKey,sourceVersion:version)
      else:
        inc trace.omittedCheckpoints

    proc checkpointDPRow*[T](trace: var DPTrace, step: int,
                             values: openArray[T], prefix = "",
                             physicalPrefix = "") =
      ## Optional physicalPrefix ends with the opening bracket of the final
      ## index, e.g. "[", "[2][" or "even[". Empty means no mapping.
      let count = min(values.len, max(0, trace.limit - trace.checkpoints.len))
      for i in 0..<count:
        let physicalKey = if physicalPrefix.len == 0: ""
                          else: physicalPrefix & $i & "]"
        trace.checkpointDP(step, prefix & $i, values[i], physicalKey)
      trace.omittedCheckpoints += values.len - count

    proc saveJSON*(trace: DPTrace, path: string) =
      writeFile(path, pretty(%*{"omitted":trace.omitted,"attempted":trace.attempted,"limitReached":trace.limitReached,"updates":trace.updates}) & "\n")

    proc exportExecution*(trace: DPTrace): ExecutionTrace =
      ## Each retained DP write is one event. Positive read versions refer
      ## to observed writes. Unknown or initial reads have no invented edge.
      result = initExecutionTrace(trace.updates.len)
      for update in trace.updates:
        var dependencies: seq[int]
        for read in update.reads:
          if read.version > 0 and read.version notin dependencies:
            dependencies.add read.version
        let id = result.appendEvent("dp/" & update.operation, update.key,
          update.before, update.after, dependencies=dependencies, source=update.source, valueHint=update.valueHint)
        for read in update.reads:
          result.events[id-1].reads.add ExecutionRead(key:read.key,
            value:read.value,version:read.version,valueHint:read.valueHint)
        result.events[id-1].hasCandidate = update.hasCandidate
        result.events[id-1].candidate = update.candidate
        result.events[id-1].candidateHint = update.candidateHint
        result.events[id-1].statement = update.statement
        result.events[id-1].decision = update.decision
        result.events[id-1].selectionKnown = update.selectionKnown
        result.events[id-1].selectedDependencies = update.selectedDependencies
      result.omitted = trace.omitted
      result.limitReached = trace.limitReached
      result.checkpoints = trace.checkpoints
      result.omittedCheckpoints = trace.omittedCheckpoints

    proc observeCandidate[T](output, hint: var string, present: var bool, value: T): T =
      output = $value
      hint = traceNumberHint(T)
      present = true
      value

    proc quoted(s: string): string = $(%s)

    proc saveDOT*(trace: DPTrace, path: string, chosen: openArray[int] = []) =
      ## chosen contains update IDs supplied by the caller's reconstruction.
      var lines = @["digraph DP {","  rankdir=LR;"]
      var initial = initTable[string,int]()
      var outsideCount = 0
      for event in trace.updates:
        let label = $event.id & " " & event.key & "\n" & event.before & " → " & event.after
        let attrs = if event.id in chosen: ",color=blue,penwidth=3" else: ""
        lines.add "  u" & $event.id & " [label=" & quoted(label) & attrs & "];"
        for read in event.reads:
          var fromNode: string
          if read.version > 0:
            fromNode = "u" & $read.version
          else:
            if read.version == 0 and initial.hasKey(read.key):
              fromNode = "i" & $initial[read.key]
            else:
              inc outsideCount
              fromNode = "i" & $outsideCount
              if read.version == 0:
                initial[read.key] = outsideCount
              let kind = if read.version == 0: "initial" else: "omitted"
              let label = kind & " " & read.key & " = " & read.value
              lines.add "  " & fromNode & " [shape=box,label=" & quoted(label) & "];"
          lines.add "  " & fromNode & " -> u" & $event.id & ";"
      lines.add "}"
      writeFile(path, lines.join("\n") & "\n")

    proc indexExpressions(node, dp: NimNode): seq[NimNode] =
      if node.kind == nnkBracketExpr and node.len == 2:
        if node[0].eqIdent(dp): return @[node[1]]
        result = indexExpressions(node[0],dp)
        if result.len > 0:
          result.add node[1]

    proc dpIdentifiers(node: NimNode): seq[NimNode] =
      if node.kind in {nnkIdent,nnkSym}:
        return @[node]
      if node.kind notin {nnkTupleConstr,nnkPar} or node.len < 2:
        error("expected a DP variable or tuple of distinct DP variable identifiers", node)
      for name in node:
        if name.kind notin {nnkIdent,nnkSym}:
          error("expected a DP variable identifier", name)
        for existing in result:
          if existing.eqIdent(name): error("duplicate DP variable", name)
        result.add name

    proc matchDP(node: NimNode, arrays: seq[NimNode]):
        tuple[dp: NimNode, indexes: seq[NimNode], prefix: string] =
      for dp in arrays:
        let indexes = indexExpressions(node,dp)
        if indexes.len > 0:
          return (dp, indexes, (if arrays.len == 1: "" else: $dp))

    proc bindIndexes(dp: NimNode, indexes: seq[NimNode], prefix: string, statements: var NimNode):
        tuple[value, key: NimNode] =
      result.value = dp
      result.key = newLit(prefix)
      for index in indexes:
        let saved = genSym(nskLet,"index")
        statements.add newLetStmt(saved,index)
        result.value = newTree(nnkBracketExpr,result.value,saved)
        result.key = newCall(bindSym"&",result.key,
          newCall(bindSym"&",newLit("["),newCall(bindSym"&",newCall(bindSym"$",saved),newLit("]"))))

    proc rewriteRead(node: NimNode, arrays: seq[NimNode], trace, reads: NimNode): NimNode =
      let (dp,indexes,prefix) = matchDP(node,arrays)
      if indexes.len > 0:
        var statements = newStmtList()
        let (value,key) = bindIndexes(dp,indexes,prefix,statements)
        statements.add newCall(bindSym"dpRead",trace,reads,key,value)
        return newTree(nnkBlockExpr,newEmptyNode(),statements)
      if node.kind in {nnkAddr, nnkHiddenAddr, nnkLambda, nnkDo}:
        return node
      result = copyNimNode(node)
      for child in node: result.add rewriteRead(child,arrays,trace,reads)

    proc routineOperator(node: NimNode): bool =
      case node.kind
      of nnkSym:
        node.symKind in {nskProc, nskFunc, nskMethod}
      of nnkClosedSymChoice, nnkOpenSymChoice:
        for child in node:
          if not routineOperator(child): return false
        node.len > 0
      else: false

    macro directlyCallableUpdate(op: typed): untyped =
      newLit(routineOperator(op))

    macro isCandidateMarker(op: typed): untyped =
      newLit(op.kind == nnkSym and op == bindSym"candidateDP")

    proc rewriteBody(node: NimNode, arrays: seq[NimNode], trace: NimNode, statement = false): NimNode =
      var operation = ""
      var destination, rhs, property: NimNode
      if node.kind == nnkAsgn:
        operation = "="
        destination = node[0]
        rhs = node[1]
        if destination.kind == nnkDotExpr and
            (destination[1].eqIdent("max") or destination[1].eqIdent("min")):
          property = destination[1]
          operation = $property & "="
          destination = destination[0]
      elif node.kind in {nnkCall, nnkCommand, nnkInfix} and node.len == 3 and
          node[0].kind in {nnkIdent,nnkSym}:
        operation = $node[0]
        destination = node[1]
        rhs = node[2]
      if statement and operation in ["=", "+=", "chmax", "chmin", "max=", "min="]:
        let (dp,indexes,prefix) = matchDP(destination,arrays)
        if indexes.len > 0:
          var statements = newStmtList()
          let (value,key) = bindIndexes(dp,indexes,prefix,statements)
          let oldValue = genSym(nskLet,"previousValue")
          let reads = genSym(nskVar,"reads")
          let cell = genSym(nskLet,"cell")
          let source = newLit(node.lineInfo)
          let op = newLit(operation)
          let savedKey = genSym(nskLet,"key")
          let marked = rhs.kind == nnkCall and rhs.len == 2 and rhs[0].eqIdent("candidateDP")
          let candidate = genSym(nskVar,"candidate")
          let hasCandidate = genSym(nskVar,"hasCandidate")
          let candidateHint = genSym(nskVar,"candidateHint")
          let spelling = newLit(node.repr)
          let fallback = rewriteRead(rhs,arrays,trace,reads)
          var transformed = fallback
          if marked:
            let marker = rhs[0]
            let rewritten = rewriteRead(rhs[1],arrays,trace,reads)
            transformed = quote do:
              when compiles(isCandidateMarker(`marker`)):
                when isCandidateMarker(`marker`):
                  observeCandidate(`candidate`,`candidateHint`,`hasCandidate`,`rewritten`)
                else: `fallback`
              else: `fallback`
          statements.add quote do:
            let `cell` = addr `value`
            let `savedKey` = `key`
          var tracked = newStmtList()
          tracked.add quote do:
            let `oldValue` = $`cell`[]
            var `reads`: seq[DPRead]
            var `candidate`, `candidateHint`: string
            var `hasCandidate`: bool
          if operation != "=":
            tracked.add quote do:
              discard dpRead(`trace`,`reads`,`savedKey`,`cell`[])
          var untracked = newStmtList()
          for (target, expression) in [(tracked,transformed),(untracked,rhs)]:
            case operation
            of "=": target.add newTree(nnkAsgn,newTree(nnkBracketExpr,cell),expression)
            of "+=": target.add newTree(nnkInfix,ident"+=",newTree(nnkBracketExpr,cell),expression)
            else:
              if property.isNil:
                target.add newTree(node.kind,node[0],newTree(nnkBracketExpr,cell),expression)
              else:
                let destination = newTree(nnkDotExpr,newTree(nnkBracketExpr,cell),property)
                target.add newTree(nnkAsgn,destination,expression)
          tracked.add quote do:
            dpUpdate(`trace`,`savedKey`,`oldValue`,$`cell`[],`op`,`source`,`reads`,
              `hasCandidate`,`candidate`,`spelling`,traceNumberHint(typeof(`cell`[])),`candidateHint`)
          statements.add quote do:
            if shouldRecordUpdate(`trace`,`savedKey`):
              `tracked`
            else:
              inc `trace`.omitted
              markUnrecordedWrite(`trace`,`savedKey`)
              `untracked`
          let observed = newTree(nnkBlockStmt,newEmptyNode(),statements)
          if operation == "=": return observed
          let operator = if property.isNil: node[0] else: ident(operation)
          # Templates may evaluate a destination repeatedly or not at all.
          # Keep their original AST rather than inventing a single access.
          return quote do:
            when compiles(directlyCallableUpdate(`operator`)):
              when directlyCallableUpdate(`operator`):
                `observed`
              else:
                inc `trace`.omitted
                inc `trace`.attempted
                invalidateDP(`trace`)
                `node`
            else:
              inc `trace`.omitted
              inc `trace`.attempted
              invalidateDP(`trace`)
              `node`
      if node.kind in {nnkProcDef,nnkFuncDef,nnkTemplateDef,nnkMacroDef,nnkLambda,nnkDo}:
        return node
      result = copyNimNode(node)
      for child in node:
        result.add rewriteBody(child,arrays,trace,node.kind == nnkStmtList)

    macro traceDP*(trace, dp, body: untyped): untyped =
      if trace.kind notin {nnkIdent,nnkSym}:
        error("traceDP expects a trace variable identifier", trace)
      rewriteBody(body,dpIdentifiers(dp),trace)

    template traceDPRow*(trace, step, dp, body: untyped): untyped =
      ## Convenience for one complete logical step on a single 1D DP array.
      traceDP(trace, dp):
        body
      checkpointDPRow(trace, step, dp, physicalPrefix = "[")

    macro traceDPFile*(dp, body: untyped): untyped =
      ## Convenience for a complete DP loop. Writes dp.trace.json after it.
      let trace = genSym(nskVar,"trace")
      let observed = rewriteBody(body,dpIdentifiers(dp),trace)
      result = quote do:
        var `trace` = initDPTrace()
        `observed`
        saveExecution(exportExecution(`trace`),"dp.trace.json")

    proc recordChoice(update: var DPUpdate, accepted, selectValue: bool) =
      update.decision = if accepted: "accepted" else: "rejected"
      if not selectValue or not update.hasCandidate: return
      # The caller asserts that the decision selects exactly the candidate
      # or the previous value. Display comparison can reject an inconsistent
      # observation, but does not establish that contract by itself.
      if accepted:
        if update.after != update.candidate: return
        update.selectionKnown = true
        let start = if update.operation == "=": 0 else: 1
        for i in start..<update.reads.len:
          let version = update.reads[i].version
          if version notin update.selectedDependencies:
            update.selectedDependencies.add version
      else:
        if update.after != update.before: return
        update.selectionKnown = true
        update.selectedDependencies = @[update.previous]

    proc rewriteChoice(trace, dp, accepted, body: NimNode, selectValue: bool): NimNode =
      if trace.kind notin {nnkIdent,nnkSym}:
        error("DP choice expects a trace variable identifier", trace)
      if body.kind != nnkStmtList or body.len != 1:
        error("DP choice expects one update statement", body)
      let previousCount = genSym(nskLet,"previousCount")
      let previousOmitted = genSym(nskLet,"previousOmitted")
      let observed = rewriteBody(body,dpIdentifiers(dp),trace)
      let selects = newLit(selectValue)
      result = quote do:
        let `previousCount` = `trace`.updates.len
        let `previousOmitted` = `trace`.omitted
        `observed`
        if `trace`.updates.len == `previousCount` + 1 and `trace`.omitted == `previousOmitted`:
          recordChoice(`trace`.updates[^1],`accepted`,`selects`)

    macro traceDPChoice*(trace, dp, accepted, body: untyped): untyped =
      ## Observe the caller's actual decision after a single supported update.
      rewriteChoice(trace,dp,accepted,body,false)

    macro traceDPSelect*(trace, dp, accepted, body: untyped): untyped =
      ## For a selection update with candidateDP: accepted installs the exact
      ## candidate value; rejected retains the previous value. The caller
      ## supplies the actual decision and guarantees this contract.
      rewriteChoice(trace,dp,accepted,body,true)
