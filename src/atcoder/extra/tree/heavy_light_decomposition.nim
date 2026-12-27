when not declared ATCODER_HEAVY_LIGHT_DECOMPOSITION_HPP:
  import std/sugar
  import atcoder/extra/debug/tree_trace
  import atcoder/extra/graph/graph_template
  type HeavyLightDecomposition[T] = object
    sz*, in_a*, out_a*, head*, rev*, par*, dep, heavy_child*:seq[int]
    heavy_path*, light_child*: seq[seq[int]]
  proc initHeavyLightDecomposition*[G:Graph](g:G, s = 0):HeavyLightDecomposition[G.T] =
    type T = G.T
    var
      sz, in_a, out_a, head, rev, par, dep, heavy_child = newSeq[int](g.len)
      heavy_path, light_child = newSeq[seq[int]](g.len)

    head[s] = s
    proc dfsSz(g:G, idx, p, d:int) =
      dep[idx] = d
      par[idx] = p
      sz[idx] = 1
      heavy_child[idx] = -1
      for e in g[idx]:
        if e.dst == p: continue
        g.dfsSz(e.dst, idx, d + 1)
        sz[idx] += sz[e.dst];
        if heavy_child[idx] == -1 or sz[heavy_child[idx]] < sz[e.dst]:
          heavy_child[idx] = e.dst

    proc dfsHld(g:G, idx, par:int, times:var int) =
      in_a[idx] = times
      times += 1
      rev[in_a[idx]] = idx
      heavy_path[head[idx]].add idx
      # heavy_index[idx]を先に回る
      var child:seq[int]
      if heavy_child[idx] != -1:
        child.add heavy_child[idx]
      for e in g[idx]:
        if e.dst == par or e.dst == heavy_child[idx]: continue
        light_child[idx].add e.dst
        child.add e.dst
      for c in child:
        head[c] = if heavy_child[idx] == c: head[idx] else: c
        g.dfsHld(c, idx, times)
      out_a[idx] = times

    g.dfsSz(s, -1, 0)
    var t = 0
    g.dfs_hld(s, -1, t)
    result = HeavyLightDecomposition[T](sz:sz.move, in_a:in_a.move, out_a:out_a.move, head:head.move, rev:rev.move, par:par.move, dep:dep.move,
      heavy_child:heavy_child.move, heavy_path:heavy_path.move, light_child:light_child.move)
  
  when defined(naclTraceGraph) or defined(naclTraceAll):
    proc snapshotTreeTrace*[T](self:HeavyLightDecomposition[T], log:var ExecutionTrace) =
      # Record existing decomposition; reserve room for queries.
      let count=min(self.par.len,min(250,max(0,(log.limit-log.events.len) div 16)))
      for i in 0..<count:
        discard log.appendEvent("graph/vertex","vertex[" & $i & "]","",$i)
        if self.par[i]>=0:
          discard log.appendEvent("graph/edge","edge[" & $self.par[i] & "][" & $i & "]","",
            (if self.heavy_child[self.par[i]]==i:"heavy" else:"light"))
        discard log.appendEvent("tree/parent","parent[" & $i & "]","",$self.par[i])
        discard log.appendEvent("tree/node","vertex[" & $i & "]","",
          "depth=" & $self.dep[i] & " size=" & $self.sz[i] & " head=" & $self.head[i] &
          " heavy=" & $self.heavy_child[i] & " interval=[" & $self.in_a[i] & "," & $self.out_a[i] & ")")
        discard log.appendEvent("tree/order","index[" & $self.in_a[i] & "]","",$i)
      if count<self.par.len:
        discard log.appendEvent("tree/partial","metadata","",$count & "/" & $self.par.len)

  proc la*[T](self:HeavyLightDecomposition[T]; v, k:int):int =
    var (v, k) = (v, k)
    while true:
      let u = self.head[v]
      if self.in_a[v] - k >= self.in_a[u]:
        result=self.rev[self.in_a[v] - k]
        treeObserve(self,"tree/result","ancestor","",$result)
        return
      k -= self.in_a[v] - self.in_a[u] + 1
      treeObserve(self,"tree/jump","ancestor",$v,$self.par[u])
      v = self.par[u]

  proc lca*[T](self:HeavyLightDecomposition[T]; u, v:int):int =
    var (u,v) = (u,v)
    treeObserve(self,"tree/query","lca","",$u & ":" & $v)
    while true:
      if self.in_a[u] > self.in_a[v]: swap(u, v)
      if self.head[u] == self.head[v]:
        treeObserve(self,"tree/result","lca","",$u)
        return u
      treeObserve(self,"tree/jump","v",$v,$self.par[self.head[v]])
      v = self.par[self.head[v]]
  proc dist*[T](self: HeavyLightDecomposition[T], u, v:int):int =
    result = self.dep[u] + self.dep[v] - 2 * self.dep[self.lca(u, v)]
    treeObserve(self,"tree/result","distance","",$result)

  proc query*[T,U](self: HeavyLightDecomposition[T]; u, v:int, ti:U, q:(int, int)->U, f, s:(U,U)->U, edge = false):U =
    var
      (l,r) = (ti,ti)
      (u,v) = (u,v)
    treeObserve(self,"tree/query","path","",$u & ":" & $v & " edge=" & $edge)
    while true:
      if self.in_a[u] > self.in_a[v]:
        treeObserve(self,"tree/swap","endpoints",$u & ":" & $v,$v & ":" & $u)
        swap(u, v); swap(l, r)
      if self.head[u] == self.head[v]: break
      treeObserve(self,"tree/segment","path","head to v (callback ascending)",$self.in_a[self.head[v]] & ":" & $(self.in_a[v]+1))
      l = f(q(self.in_a[self.head[v]], self.in_a[v] + 1), l)
      v = self.par[self.head[v]]
    treeObserve(self,"tree/segment","path","final (callback ascending)",$(self.in_a[u]+edge.int) & ":" & $(self.in_a[v]+1))
    return s(f(q(self.in_a[u] + edge.int, self.in_a[v] + 1), l), r)
  proc query*[T,U](self: HeavyLightDecomposition[T]; u, v:int, ti:U, q:(int, int)->U, f:(U,U)->U, edge = false):U = self.query(u, v, ti, q, f, f, edge)

  proc queryDirected*[T,U](self: HeavyLightDecomposition[T]; u,v:int,
      identity:U, q:proc(l,r:int,reverse:bool):U, op:proc(a,b:U):U,
      edge=false):U =
    ## Fold the path from u to v in that order. q folds a half-open HLD
    ## interval, in decreasing index order when reverse is true.
    ## For edge values, the deeper endpoint represents the edge.
    var (a,b)=(u,v)
    var left=identity
    var right=identity
    treeObserve(self,"tree/query","directed-path","",$u & ":" & $v & " edge=" & $edge)
    while self.head[a]!=self.head[b]:
      if self.dep[self.head[a]]>=self.dep[self.head[b]]:
        let l=self.in_a[self.head[a]]
        let r=self.in_a[a]+1
        treeObserve(self,"tree/segment","directed-path","reverse append-left",$l & ":" & $r)
        let part=q(l,r,true)
        treeObserve(self,"tree/combine","left",treeValue(left),treeValue(part))
        left=op(left,part)
        treeObserve(self,"tree/accumulator","left","",treeValue(left))
        a=self.par[self.head[a]]
      else:
        let l=self.in_a[self.head[b]]
        let r=self.in_a[b]+1
        treeObserve(self,"tree/segment","directed-path","forward prepend-right",$l & ":" & $r)
        let part=q(l,r,false)
        treeObserve(self,"tree/combine","right",treeValue(part),treeValue(right))
        right=op(part,right)
        treeObserve(self,"tree/accumulator","right","",treeValue(right))
        b=self.par[self.head[b]]
    let reverse=self.dep[a]>self.dep[b]
    let l=min(self.in_a[a],self.in_a[b])+edge.int
    let r=max(self.in_a[a],self.in_a[b])+1
    treeObserve(self,"tree/segment","directed-path",
      (if reverse:"reverse append-left" else:"forward append-left"),$l & ":" & $r)
    let part=q(l,r,reverse)
    treeObserve(self,"tree/combine","left",treeValue(left),treeValue(part))
    left=op(left,part)
    treeObserve(self,"tree/accumulator","left","",treeValue(left))
    treeObserve(self,"tree/combine","final",treeValue(left),treeValue(right))
    result=op(left,right)
    treeObserve(self,"tree/result","directed-path","",treeValue(result))

  proc add*[T](self: HeavyLightDecomposition[T]; u, v:int, q:(int,int)->void, edge = false) =
    var (u,v) = (u,v)
    treeObserve(self,"tree/query","path-update","",$u & ":" & $v & " edge=" & $edge)
    while true:
      if self.in_a[u] > self.in_a[v]:
        treeObserve(self,"tree/swap","endpoints",$u & ":" & $v,$v & ":" & $u)
        swap(u, v)
      if self.head[u] == self.head[v]: break
      treeObserve(self,"tree/segment","path","head to v (callback ascending)",$self.in_a[self.head[v]] & ":" & $(self.in_a[v]+1))
      q(self.in_a[self.head[v]], self.in_a[v] + 1)
      v = self.par[self.head[v]]
    treeObserve(self,"tree/segment","path","final (callback ascending)",$(self.in_a[u]+edge.int) & ":" & $(self.in_a[v]+1))
    q(self.in_a[u] + edge.int, self.in_a[v] + 1)

  proc get_heavy_path*[T](self:HeavyLightDecomposition[T], g:Graph, u:int):tuple[heavy:seq[int], light:seq[seq[int]]] =
    doAssert self.head[u] == u
    let h = self.head[u]
    var
      heavy = newSeq[int]()
      light = newSeq[seq[int]]()
    var u = u
    while true:
      heavy.add u
      var light_dst = newSeq[int]()
      for ei,e in g[u]:
        if e.dst == self.par[u] or ei == self.heavy_index[u]: continue
        light_dst.add e.dst
      light.add(light_dst)
      if self.heavy_index[u] == -1: break
      u = g[u][self.heavy_index[u]].dst
    return (heavy, light)

