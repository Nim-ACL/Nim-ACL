when not declared ATCODER_SEGTREE_HPP:
  const ATCODER_SEGTREE_HPP* = 1
  import atcoder/internal_bit
  import std/sequtils, std/algorithm
  import atcoder/rangeutils
  import atcoder/extra/debug/seg_trace

  #{.push inline.}
  type SegTree*[S; p:static[tuple]] = object
    len*, size*, log*:int
    d: seq[S]

  when defined(naclTraceDS) or defined(naclTraceAll):
    proc segTraceStorage*[ST: SegTree](tree: ST): pointer =
      if tree.d.len > 0: cast[pointer](unsafeAddr tree.d[0]) else: nil

    proc snapshotSegTrace*[ST: SegTree](tree: ST, trace: var ExecutionTrace) =
      let nodes = min(max(0, 2 * tree.size - 1), max(0, tree.d.len - 1))
      discard trace.appendEvent("ds/shape", "shape", $tree.size & ":" & $tree.len, "")
      let count = min(nodes, min(128, max(0, (trace.limit - trace.events.len) div 4)))
      for i in 1..count:
        discard trace.appendEvent("ds/snapshot", "node[" & $i & "]", "", segText(tree.d[i]), valueHint=traceNumberHint(ST.S))
      if count < nodes:
        discard trace.appendEvent("ds/partial-snapshot", "snapshot", "", $count & "/" & $nodes)
        trace.omitted += nodes - count

  template calc_op*[ST:SegTree](self:ST or typedesc[ST], a, b:ST.S):auto =
    ST.p.op(a, b)
  template calc_e*[ST:SegTree](self:ST or typedesc[ST]):auto =
    ST.p.e()
  proc update[ST:SegTree](self: var ST, k:int) =
    segObserve(self, "ds/operand", "pullOperands[" & $k & "]", segText(self.d[2*k]), segText(self.d[2*k+1]))
    segWrite(self, k, "ds/pull"):
      self.d[k] = ST.calc_op(self.d[2 * k], self.d[2 * k + 1])

  proc init*[ST:SegTree](self: var ST, v:seq[ST.S]) =
    let
      n = v.len
      log = ceil_pow2(n)
      size = 1 shl log
    (self.len, self.size, self.log) = (n, size, log)
    if self.d.len < 2 * size:
      self.d = newSeqWith(2 * size, ST.calc_e())
    else:
      self.d.fill(0, 2 * size - 1, ST.calc_e())
    for i in 0..<n: self.d[size + i] = v[i]
    for i in countdown(size - 1, 1): self.update(i)
  proc init*[ST:SegTree](self: var ST, n:int) =
    self.init(newSeqWith(n, ST.calc_e()))
  proc init*[ST:SegTree](self: typedesc[ST], v:seq[ST.S]):auto =
    result = ST()
    result.init(v)
  proc init*[ST:SegTree](self: typedesc[ST], n:int):auto =
    self.init(newSeqWith(n, ST.calc_e()))
  template SegTreeType*[S](op0, e0:untyped):typedesc[SegTree] =
    proc op1(l, r:S):S {.gensym inline.} = op0(l, r)
    proc e1():S {.gensym inline.} = e0()
    SegTree[S, (op:op1, e:e1)]
  template getType*(ST:typedesc[SegTree], S:typedesc, op, e:untyped):typedesc[SegTree] =
    SegTreeType[S](op, e)

  template initSegTree*[S](v:seq[S] or int, op, e:untyped):auto =
    SegTreeType[S](op, e).init(v)

  proc set*[ST:SegTree](self:var ST, p:IndexType, x:ST.S) =
    segOperation(self, "set")
    var p = self^^p
    assert p in 0..<self.len
    segObserve(self, "ds/target", "target", "", $p & ":" & $(p+1))
    p += self.size
    segWrite(self, p, "ds/write"):
      self.d[p] = x
    for i in 1..self.log: self.update(p shr i)

  proc get*[ST:SegTree](self:ST, p:IndexType):ST.S =
    segOperation(self, "get")
    let p = self^^p
    assert p in 0..<self.len
    segObserve(self, "ds/target", "target", "", $p & ":" & $(p+1))
    segObserve(self, "ds/read", "node[" & $(p+self.size) & "]", "", segText(self.d[p+self.size]))
    result = self.d[p + self.size]
    segObserve(self, "ds/result", "queryResult", "", segText(result))

  proc prod*[ST:SegTree](self:ST, p:RangeType):ST.S =
    segOperation(self, "prod")
    var (l, r) = self.halfOpenEndpoints(p)
    assert 0 <= l and l <= r and r <= self.len
    segObserve(self, "ds/target", "target", "", $l & ":" & $r)
    var
      sml, smr = ST.calc_e()
    l += self.size; r += self.size
    while l < r:
      if (l and 1) != 0:
        segObserve(self, "ds/read", "node[" & $l & "]", "", segText(self.d[l]))
        segObserve(self, "ds/operand", "leftOperands", segText(sml), segText(self.d[l]))
        sml = ST.calc_op(sml, self.d[l])
        segObserve(self, "ds/accumulator", "left", "", segText(sml))
        l.inc
      if (r and 1) != 0:
        r.dec
        segObserve(self, "ds/read", "node[" & $r & "]", "", segText(self.d[r]))
        segObserve(self, "ds/operand", "rightOperands", segText(self.d[r]), segText(smr))
        smr = ST.calc_op(self.d[r], smr)
        segObserve(self, "ds/accumulator", "right", "", segText(smr))
      l = l shr 1
      r = r shr 1
    segObserve(self, "ds/operand", "finalOperands", segText(sml), segText(smr))
    result = ST.calc_op(sml, smr)
    segObserve(self, "ds/result", "queryResult", "", segText(result))
  proc `[]`*[ST:SegTree](self:ST, p:IndexType):auto = self.get(p)
  proc `[]`*[ST:SegTree](self:ST, p:RangeType):auto = self.prod(p)
  proc `[]=`*[ST:SegTree](self:var ST, p:IndexType, x:ST.S) = self.set(p, x)

  proc all_prod*[ST:SegTree](self:ST):ST.S =
    segOperation(self, "all_prod")
    segObserve(self, "ds/target", "target", "", "0:" & $self.len)
    segObserve(self, "ds/read", "node[1]", "", segText(self.d[1]))
    result = self.d[1]
    segObserve(self, "ds/result", "queryResult", "", segText(result))

#  proc max_right*[ST:SegTree, f:static[proc(s:ST.S):bool]](self:ST, l:int):auto = self.max_right(l, f)
  proc max_right*[ST:SegTree](self:ST, l:IndexType, f:proc(s:ST.S):bool):int =
    segOperation(self, "max_right")
    var l = self^^l
    assert l in 0..self.len
    segObserve(self, "ds/target", "target", "", $l & ":" & $self.len)
    assert f(ST.calc_e())
    if l == self.len:
      segObserve(self, "ds/result", "queryResult", "", $self.len)
      return self.len
    l += self.size
    var sm = ST.calc_e()
    while true:
      while l mod 2 == 0: l = l shr 1
      segObserve(self, "ds/read", "node[" & $l & "]", "", segText(self.d[l]))
      let nextSmOuter = ST.calc_op(sm, self.d[l])
      let acceptedOuter = f(nextSmOuter)
      segObserve(self, "ds/predicate", "predicate[" & $l & "]", segText(nextSmOuter), $acceptedOuter)
      if not acceptedOuter:
        while l < self.size:
          l = (2 * l)
          segObserve(self, "ds/read", "node[" & $l & "]", "", segText(self.d[l]))
          let nextSmInner = ST.calc_op(sm, self.d[l])
          let acceptedInner = f(nextSmInner)
          segObserve(self, "ds/predicate", "predicate[" & $l & "]", segText(nextSmInner), $acceptedInner)
          if acceptedInner:
            sm = nextSmInner
            l.inc
        segObserve(self, "ds/result", "queryResult", "", $(l-self.size))
        return l - self.size
      sm = nextSmOuter
      l.inc
      if not ((l and -l) != l): break
    segObserve(self, "ds/result", "queryResult", "", $self.len)
    return self.len

#  proc min_left*[ST:SegTree, f:static[proc(s:ST.S):bool]](self:ST, r:int):auto = self.min_left(r, f)
  proc min_left*[ST:SegTree](self:ST, r:IndexType, f:proc(s:ST.S):bool):int =
    segOperation(self, "min_left")
    var r = self^^r
    assert r in 0..self.len
    segObserve(self, "ds/target", "target", "", "0:" & $r)
    assert f(ST.calc_e())
    if r == 0:
      segObserve(self, "ds/result", "queryResult", "", "0")
      return 0
    r += self.size
    var sm = ST.calc_e()
    while true:
      r.dec
      while r > 1 and (r mod 2 != 0): r = r shr 1
      segObserve(self, "ds/read", "node[" & $r & "]", "", segText(self.d[r]))
      let nextSmOuter = ST.calc_op(self.d[r], sm)
      let acceptedOuter = f(nextSmOuter)
      segObserve(self, "ds/predicate", "predicate[" & $r & "]", segText(nextSmOuter), $acceptedOuter)
      if not acceptedOuter:
        while r < self.size:
          r = (2 * r + 1)
          segObserve(self, "ds/read", "node[" & $r & "]", "", segText(self.d[r]))
          let nextSmInner = ST.calc_op(self.d[r], sm)
          let acceptedInner = f(nextSmInner)
          segObserve(self, "ds/predicate", "predicate[" & $r & "]", segText(nextSmInner), $acceptedInner)
          if acceptedInner:
            sm = nextSmInner
            r.dec
        segObserve(self, "ds/result", "queryResult", "", $(r+1-self.size))
        return r + 1 - self.size
      sm = nextSmOuter
      if not ((r and -r) != r): break
    segObserve(self, "ds/result", "queryResult", "", "0")
    return 0
  #{.pop.}
