when not declared ATCODER_LOWEST_COMMON_ANCESTOR_DOUBLING:
  const ATCODER_LOWEST_COMMON_ANCESTOR_DOUBLING* = 1
  import std/sequtils
  import atcoder/extra/debug/tree_trace
  #import atcoder/extra/graph/graph_template
  import atcoder/extra/graph/graph_concept
  type DoublingLowestCommonAncestor*[T] = object
    LOG:int
    dep*:seq[int]
    table:seq[seq[int]]
  
  proc initDoublingLowestCommonAncestor*[G](g:G, r = 0): auto =
    type T = typeof(g[0][0].weight)
    var (LOG, t) = (0, 1)
    while t <= g.len: t *= 2;LOG+=1
    var
      dep = newSeqWith(g.len, 0)
      table = newSeqWith(LOG, newSeqWith(g.len, -1))
    proc dfs(idx, par, d:int) =
      table[0][idx] = par
      dep[idx] = d
      for e in g[idx]:
        if e.dst != par:
          dfs(e.dst, idx, d + 1)
    dfs(r, -1, 0)
    for k in 0..<LOG-1:
      for i in 0..<table[k].len:
        if table[k][i] == -1: table[k + 1][i] = -1
        else: table[k + 1][i] = table[k][table[k][i]]
    return DoublingLowestCommonAncestor[T](LOG:LOG, dep:dep, table:table)

  when defined(naclTraceGraph) or defined(naclTraceAll):
    proc snapshotTreeTrace*[T](self:DoublingLowestCommonAncestor[T], log:var ExecutionTrace) =
      let count=min(self.dep.len,min(250,max(0,(log.limit-log.events.len) div 16)))
      for i in 0..<count:
        discard log.appendEvent("graph/vertex","vertex[" & $i & "]","",$i)
        let p=self.table[0][i]
        if p>=0: discard log.appendEvent("graph/edge","edge[" & $p & "][" & $i & "]","","parent")
        discard log.appendEvent("tree/parent","parent[" & $i & "]","",$p)
        discard log.appendEvent("tree/node","vertex[" & $i & "]","","depth=" & $self.dep[i])
      if count<self.dep.len: discard log.appendEvent("tree/partial","metadata","",$count & "/" & $self.dep.len)

  proc ancestor*[T](self: DoublingLowestCommonAncestor[T], u:int, h:int):int =
    assert self.dep[u] >= h
    var u = u
    for i in countdown(self.LOG-1, 0):
      if (((self.dep[u] - h) shr i) and 1) > 0:
        treeObserve(self,"tree/jump","ancestor 2^" & $i,$u,$self.table[i][u])
        u = self.table[i][u]
    treeObserve(self,"tree/result","ancestor","",$u)
    return u

  proc lca*[T](self: DoublingLowestCommonAncestor[T], u, v:int):int =
    var (u,v) = (u,v)
    treeObserve(self,"tree/query","lca","",$u & ":" & $v)
    if self.dep[u] > self.dep[v]: swap(u,v)
    for i in countdown(self.LOG-1, 0):
      if (((self.dep[v] - self.dep[u]) shr i) and 1) > 0:
        treeObserve(self,"tree/jump","v 2^" & $i,$v,$self.table[i][v])
        v = self.table[i][v]
    if u == v:
      treeObserve(self,"tree/result","lca","",$u)
      return u
    for i in countdown(self.LOG-1, 0):
      if self.table[i][u] != self.table[i][v]:
        treeObserve(self,"tree/jump","u/v 2^" & $i,$u & ":" & $v,$self.table[i][u] & ":" & $self.table[i][v])
        u = self.table[i][u]
        v = self.table[i][v]
    result=self.table[0][u]
    treeObserve(self,"tree/result","lca","",$result)
  
  proc dist*[T](self: DoublingLowestCommonAncestor[T], u, v:int):int =
    let w = self.lca(u, v)
    result=self.dep[u] + self.dep[v] - self.dep[w] * 2
    treeObserve(self,"tree/result","distance","",$result)
