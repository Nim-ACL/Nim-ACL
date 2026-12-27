when not declared ATCODER_LAZYSEGTREE_HPP:
  const ATCODER_LAZYSEGTREE_HPP* = 1
  
  import atcoder/internal_bit, atcoder/rangeutils
  import std/sequtils, std/algorithm
  {.push inline.}
  type LazySegTree*[S,F;p:static[tuple]] = object
    len*, size*, log*:int
    d*:seq[S]
    lz*:seq[F]

  when defined(naclTraceDS) or defined(naclTraceAll):
    import atcoder/extra/debug/execution_trace

    type LazyTraceScope* = object
      trace: ptr ExecutionTrace
      treeAddress: pointer
      parent, maxNodes: int
      safeFormatting: bool
    var activeLazyTrace {.threadvar.}: LazyTraceScope

    proc enterLazyTrace*[ST: LazySegTree](trace: var ExecutionTrace,
        tree: var ST, parent, maxNodes: int, safeFormatting = false): LazyTraceScope =
      result = activeLazyTrace
      activeLazyTrace = LazyTraceScope(trace: (if parent > 0: addr trace else: nil),
        treeAddress: cast[pointer](addr tree), parent: parent, maxNodes: maxNodes,safeFormatting:safeFormatting)

    proc leaveLazyTrace*(previous: LazyTraceScope) =
      activeLazyTrace = previous

    proc lazySafeText[T](value:T): string =
      when T is SomeNumber or T is bool or T is char or T is string:
        result = $value
      elif T is tuple:
        result = "("
        for key, field in fieldPairs(value):
          if result.len > 1: result.add ", "
          result.add key & ": " & lazySafeText(field)
        result.add ")"
      else:
        result = "<opaque>"

    template lazyDisplay(value,safe:untyped): string =
      if safe: lazySafeText(value)
      else:
        when compiles($value): $value
        else: "<opaque>"

    template lazyTraceText(value:untyped): string =
      lazyDisplay(value,activeLazyTrace.safeFormatting)

    template lazyTraceActive(tree, k: untyped): bool =
      activeLazyTrace.trace != nil and
        activeLazyTrace.treeAddress == cast[pointer](addr tree) and
        (k == 0 or k <= activeLazyTrace.maxNodes)

    template lazyTraceRoom(): bool =
      activeLazyTrace.trace[].events.len < activeLazyTrace.trace[].limit

    template lazyTraceMark(tree, k, kind, key, before, after: untyped) =
      if lazyTraceActive(tree,k):
        if lazyTraceRoom():
          discard activeLazyTrace.trace[].appendEvent(kind,key,before,after,
            parent=activeLazyTrace.parent)
        else:
          inc activeLazyTrace.trace[].omitted
          activeLazyTrace.trace[].limitReached = true

    template lazyTraceWrite(tree, k, kind, key, before, after, body: untyped) =
      block:
        let observing = lazyTraceActive(tree,k) and lazyTraceRoom()
        var previous: string
        if observing: previous = before
        body
        if observing:
          lazyTraceMark(tree,k,kind,key,previous,after)
        elif lazyTraceActive(tree,k):
          inc activeLazyTrace.trace[].omitted
          activeLazyTrace.trace[].limitReached = true
    type LazyObservation* = tuple[key, value: string]

    proc lazyTraceSnapshot*[ST: LazySegTree](tree: ST, maxNodes: int, safeFormatting = false): seq[LazyObservation] =
      # Observe the existing storage only. get/prod would push lazy tags.
      for i in 1..<min(2 * tree.size, min(tree.d.len, maxNodes + 1)):
        result.add ("node[" & $i & "]", lazyDisplay(tree.d[i],safeFormatting))
      for i in 1..<min(tree.size, min(tree.lz.len, maxNodes + 1)):
        result.add ("lazy[" & $i & "]", lazyDisplay(tree.lz[i],safeFormatting))

    proc recordLazyOperation*[ST: LazySegTree](trace: var ExecutionTrace,
        tree: ST, operation: int, before: seq[LazyObservation], maxNodes: int,
        source: string, safeFormatting = false) =
      if operation < 0: return
      let after = lazyTraceSnapshot(tree, maxNodes,safeFormatting)
      # A reinitialized tree may have a different shape. No inferred node
      # correspondence beyond the existing physical index.
      for i, observed in after:
        var previous = "unobserved"
        if i < before.len and before[i].key == observed.key:
          previous = before[i].value
        else:
          for old in before:
            if old.key == observed.key:
              previous = old.value
              break
        discard trace.appendEvent("ds/snapshot", observed.key, previous,
          observed.value, parent = operation, source = source)

    type LazyFileScope* = object
      trace: ptr ExecutionTrace
      target: pointer
      next: int
      maxNodes: int
    var lazyFileScope {.threadvar.}: LazyFileScope

    proc enterLazyFile*[ST: LazySegTree](trace: var ExecutionTrace, tree: var ST,
        maxNodes: int): LazyFileScope =
      result = lazyFileScope
      lazyFileScope = LazyFileScope(trace: addr trace, target: cast[pointer](addr tree),
        maxNodes: maxNodes)

    proc leaveLazyFile*(previous: LazyFileScope) =
      lazyFileScope = previous

    template lazyFileOperation(tree, name: untyped) =
      let fileTrace = lazyFileScope.trace
      let fileActive = fileTrace != nil and activeLazyTrace.trace == nil and
        lazyFileScope.target == cast[pointer](addr tree)
      var fileOperation = -1
      var fileBefore: seq[LazyObservation]
      var filePrevious: LazyTraceScope
      let fileNodes = lazyFileScope.maxNodes
      if fileActive:
        let step = lazyFileScope.next
        inc lazyFileScope.next
        if fileTrace[].events.len < fileTrace[].limit:
          fileBefore = lazyTraceSnapshot(tree,fileNodes,true)
          fileOperation = fileTrace[].appendEvent("ds/operation","operation[" & $step & "]",
            $tree.size & ":" & $tree.len,name)
          if fileOperation == 1:
            for observation in fileBefore:
              discard fileTrace[].appendEvent("ds/snapshot",observation.key,"",
                observation.value,parent=fileOperation)
          filePrevious = enterLazyTrace(fileTrace[],tree,fileOperation,fileNodes,true)
        else:
          inc fileTrace[].omitted
          fileTrace[].limitReached = true
      defer:
        if fileOperation > 0:
          leaveLazyTrace(filePrevious)
          recordLazyOperation(fileTrace[],tree,fileOperation,fileBefore,fileNodes,"",true)

    template lazyFileResult(tree, value: untyped) =
      if lazyFileScope.trace != nil and activeLazyTrace.trace == lazyFileScope.trace and
          lazyTraceActive(tree,0) and lazyTraceRoom():
        discard activeLazyTrace.trace[].appendEvent("ds/result","queryResult","",lazySafeText(value),
          parent=activeLazyTrace.parent)
  else:
    template lazyFileOperation(tree,name:untyped) = discard
    template lazyFileResult(tree,value:untyped) = discard
    template lazyTraceMark(tree, k, kind, key, before, after: untyped) = discard
    template lazyTraceWrite(tree, k, kind, key, before, after, body: untyped) = body

  template calc_op*[ST:LazySegTree](self:ST or typedesc[ST], a, b:ST.S):auto =
    block:
      let u = ST.p.op(a, b)
      u
  template calc_e*[ST:LazySegTree](self:ST or typedesc[ST]):auto =
    block:
      let u = ST.p.e()
      u
  template calc_mapping*[ST:LazySegTree](self:ST or typedesc[ST], a:ST.F, b:ST.S):auto =
    block:
      let u = ST.p.mapping(a, b)
      u
  template calc_composition*[ST:LazySegTree](self:ST or typedesc[ST], a, b:ST.F):auto =
    block:
      # こう書かないとバグる事象を検出
      let u = ST.p.composition(a, b)
      u
  template calc_id*[ST:LazySegTree](self:ST or typedesc[ST]):auto =
    block:
      let u = ST.p.id()
      u

  proc update[ST:LazySegTree](self:var ST, k:int) =
    lazyTraceWrite(self,k,"ds/pull","node[" & $k & "]",lazyTraceText(self.d[k]),lazyTraceText(self.d[k])):
      self.d[k] = ST.calc_op(self.d[2 * k], self.d[2 * k + 1])
  proc all_apply*[ST:LazySegTree](self:var ST, k:int, f:ST.F) =
    lazyTraceWrite(self,k,"ds/mapping","node[" & $k & "]",lazyTraceText(self.d[k]) & " | action " & lazyTraceText(f),lazyTraceText(self.d[k])):
      self.d[k] = ST.calc_mapping(f, self.d[k])
    if k < self.size:
      lazyTraceWrite(self,k,"ds/composition","lazy[" & $k & "]",lazyTraceText(self.lz[k]) & " | new " & lazyTraceText(f),lazyTraceText(self.lz[k])):
        self.lz[k] = ST.calc_composition(f, self.lz[k])
  proc all_apply*[ST:LazySegTree](self:var ST, f:ST.F) =
    self.all_apply(1, f)
  proc push*[ST:LazySegTree](self: var ST, k:int) =
    lazyTraceMark(self,k,"ds/push","push[" & $k & "]",lazyTraceText(self.lz[k]),"children " & $(2*k) & "," & $(2*k+1))
    self.all_apply(2 * k, self.lz[k])
    self.all_apply(2 * k + 1, self.lz[k])
    lazyTraceWrite(self,k,"ds/reset","lazy[" & $k & "]",lazyTraceText(self.lz[k]),lazyTraceText(self.lz[k])):
      self.lz[k] = ST.calc_id()

  proc init[ST:LazySegTree](self:var ST, v:seq[ST.S]) =
    let
      n = v.len
      log = ceil_pow2(n)
      size = 1 shl log
    (self.len, self.size, self.log) = (n, size, log)
    if self.d.len < 2 * size:
      self.d = newSeqWith(2 * size, ST.calc_e())
    else:
      self.d.fill(0, 2 * size - 1, ST.calc_e())
    for i in 0..<n:
      self.d[size + i] = v[i]
    if self.lz.len < size:
      self.lz = newSeqWith(size, ST.calc_id())
    else:
      self.lz.fill(0, size - 1, ST.calc_id())
    for i in countdown(size - 1, 1): self.update(i)
  proc init*[ST:LazySegTree](self: var ST, n:int) = self.init(newSeqWith(n, ST.calc_e()))
  proc init*[ST:LazySegTree](self: typedesc[ST], v:seq[ST.S] or int):ST = result.init(v)

  template LazySegTreeType*[S, F](op0, e0, mapping0, composition0, id0:untyped):typedesc[LazySegTree] =
    proc op1(a, b:S):S {.gensym inline.} = op0(a, b)
    proc e1():S {.gensym inline.} = e0()
    proc mapping1(f:F, s:S):S {.gensym inline.} = mapping0(f, s)
    proc composition1(f1, f2:F):F {.gensym inline.} = composition0(f1, f2)
    proc id1():F {.gensym inline.} = id0()
    LazySegTree[S, F, (op:op1, e:e1, mapping:mapping1, composition:composition1, id:id1)]

  template getType*(ST:typedesc[LazySegTree], S, F:typedesc, op, e, mapping, composition, id:untyped):typedesc[LazySegTree] =
    LazySegTreeType[S, F](op, e, mapping, composition, id)

  template initLazySegTree*[S, F](v:seq[S] or int, op, e, mapping, composition, id:untyped):auto =
    LazySegTreeType[S, F](op, e, mapping, composition, id).init(v)

  proc set*[ST:LazySegTree](self: var ST, p:IndexType, x:ST.S) =
    lazyFileOperation(self,"set")
    var p = self^^p
    assert p in 0..<self.len
    lazyTraceMark(self,0,"ds/target","target", "", $p & ":" & $(p+1))
    p += self.size
    for i in countdown(self.log, 1): self.push(p shr i)
    self.d[p] = x
    for i in 1..self.log: self.update(p shr i)

  proc get*[ST:LazySegTree](self: var ST, p:IndexType):ST.S =
    lazyFileOperation(self,"get")
    var p = self^^p
    assert p in 0..<self.len
    lazyTraceMark(self,0,"ds/target","target", "", $p & ":" & $(p+1))
    p += self.size
    for i in countdown(self.log, 1): self.push(p shr i)
    result = self.d[p]
    lazyFileResult(self,result)

  proc `[]=`*[ST:LazySegTree](self: var ST, p:IndexType, x:ST.S) = self.set(p, x)
  proc `[]`*[ST:LazySegTree](self: var ST, p:IndexType):ST.S = self.get(p)

  proc prod*[ST:LazySegTree](self:var ST, p:RangeType):ST.S =
    lazyFileOperation(self,"prod")
    var (l, r) = self.halfOpenEndpoints(p)
    assert 0 <= l and l <= r and r <= self.len
    lazyTraceMark(self,0,"ds/target","target", "", $l & ":" & $r)
    if l == r:
      result = ST.calc_e()
      lazyFileResult(self,result)
      return

    l += self.size
    r += self.size

    for i in countdown(self.log, 1):
      if ((l shr i) shl i) != l: self.push(l shr i)
      if ((r shr i) shl i) != r: self.push(r shr i)

    var sml, smr = ST.calc_e()
    while l < r:
      if (l and 1) != 0: sml = ST.calc_op(sml, self.d[l]);l.inc
      if (r and 1) != 0: r.dec;smr = ST.calc_op(self.d[r], smr)
      l = l shr 1
      r = r shr 1
    result = ST.calc_op(sml, smr)
    lazyFileResult(self,result)

  proc `[]`*[ST:LazySegTree](self: var ST, p:RangeType):ST.S = self.prod(p)

  proc all_prod*[ST:LazySegTree](self:ST):auto = self.d[1]

  proc apply*[ST:LazySegTree](self: var ST, p:IndexType, f:ST.F) =
    lazyFileOperation(self,"apply")
    var p = self^^p
    assert p in 0..<self.len
    lazyTraceMark(self,0,"ds/target","target", "", $p & ":" & $(p+1))
    p += self.size
    for i in countdown(self.log, 1): self.push(p shr i)
    self.d[p] = ST.calc_mapping(f, self.d[p])
    for i in 1..self.log: self.update(p shr i)
  proc apply*[ST:LazySegTree](self: var ST, p:RangeType, f:ST.F) =
    lazyFileOperation(self,"apply")
    var (l, r) = self.halfOpenEndpoints(p)
    assert 0 <= l and l <= r and r <= self.len
    lazyTraceMark(self,0,"ds/target","target", "", $l & ":" & $r)
    if l == r: return

    l += self.size
    r += self.size

    for i in countdown(self.log, 1):
      if ((l shr i) shl i) != l: self.push(l shr i)
      if ((r shr i) shl i) != r: self.push((r - 1) shr i)

    block:
      var (l, r) = (l, r)
      while l < r:
        if (l and 1) != 0: self.all_apply(l, f);l.inc
        if (r and 1) != 0: r.dec;self.all_apply(r, f)
        l = l shr 1
        r = r shr 1

    for i in 1..self.log:
      if ((l shr i) shl i) != l: self.update(l shr i)
      if ((r shr i) shl i) != r: self.update((r - 1) shr i)

#  template <bool (*g)(S)> int max_right(int l) {
#    return max_right(l, [](S x) { return g(x); });
#  }
  proc max_right*[ST:LazySegTree](self:var ST, l:IndexType, g:proc(s:ST.S):bool):int =
    lazyFileOperation(self,"max_right")
    var l = self^^l
    assert l in 0..self.len
    assert g(ST.calc_e())
    if l == self.len: return self.len
    l += self.size
    for i in countdown(self.log, 1): self.push(l shr i)
    var sm = ST.calc_e()
    while true:
      while l mod 2 == 0: l = l shr 1
      if not g(ST.calc_op(sm, self.d[l])):
        while l < self.size:
          self.push(l)
          l = (2 * l)
          if g(ST.calc_op(sm, self.d[l])):
            sm = ST.calc_op(sm, self.d[l])
            l.inc
        return l - self.size
      sm = ST.calc_op(sm, self.d[l])
      l.inc
      if not((l and -l) != l): break
    return self.len

#  template <bool (*g)(S)> int min_left(int r) {
#    return min_left(r, [](S x) { return g(x); });
#  }
  proc min_left*[ST:LazySegTree](self: var ST, r:IndexType, g:proc(s:ST.S):bool):int =
    lazyFileOperation(self,"min_left")
    var r = self^^r
    assert r in 0..self.len
    assert(g(ST.calc_e()))
    if r == 0: return 0
    r += self.size
    for i in countdown(self.log, 1): self.push((r - 1) shr i)
    var sm = ST.calc_e()
    while true:
      r.dec
      while r > 1 and r mod 2 == 1: r = r shr 1
      if not g(ST.calc_op(self.d[r], sm)):
        while r < self.size:
          self.push(r)
          r = (2 * r + 1)
          if g(ST.calc_op(self.d[r], sm)):
            sm = ST.calc_op(self.d[r], sm)
            r.dec
        return r + 1 - self.size
      sm = ST.calc_op(self.d[r], sm)
      if not ((r and -r) != r): break
    return 0
  {.pop.}
