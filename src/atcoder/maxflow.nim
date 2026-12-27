when not declared ATCODER_MAXFLOW_HPP:
  const ATCODER_MAXFLOW_HPP* = 1
  
  import atcoder/extra/debug/flow_trace
  import atcoder/internal_queue
  import std/algorithm
  import atcoder/extra/numeric/int128

  type MFInternalEdge[Cap] = object
    dst, rev:int
    cap:Cap
  
  type MFGraph*[Cap] = object
    len*:int
    pos:seq[(int,int)]
    g:seq[seq[MFInternalEdge[Cap]]]
  
  proc init_mf_graph*[Cap](n:int):auto = MFGraph[Cap](len:n, g:newSeq[seq[MFInternalEdge[Cap]]](n))
  proc initMaxFlow*[Cap](n:int):auto = MFGraph[Cap](len:n, g:newSeq[seq[MFInternalEdge[Cap]]](n))
  
  proc add_edge*[Cap](self: var MFGraph[Cap], src, dst:int, cap:Cap):int {.discardable.}=
    assert src in 0..<self.len
    assert dst in 0..<self.len
    assert default(Cap) <= cap
    let m = self.pos.len
    self.pos.add((src, self.g[src].len))
    var src_id = self.g[src].len
    var dst_id = self.g[dst].len
    if src == dst: dst_id.inc
    self.g[src].add(MFInternalEdge[Cap](dst:dst, rev:dst_id, cap:cap))
    self.g[dst].add(MFInternalEdge[Cap](dst:src, rev:src_id, cap:default(Cap)))
    return m
  
  type MFEdge*[Cap] = object
    src*, dst*:int
    cap*, flow*:Cap
  
  proc get_edge*[Cap](self: MFGraph[Cap], i:int):MFEdge[Cap] =
    let m = self.pos.len
    assert i in 0..<m
    let e = self.g[self.pos[i][0]][self.pos[i][1]]
    let re = self.g[e.dst][e.rev]
    return MFEdge[Cap](src:self.pos[i][0], dst:e.dst, cap:e.cap + re.cap, flow:re.cap)

  proc edges*[Cap](self: MFGraph[Cap]):seq[MFEdge[Cap]] =
    let m = self.pos.len
    result = newSeqOfCap[MFEdge[Cap]](m)
    for i in 0..<m:
      result.add(self.get_edge(i))

  proc change_edge*[Cap](self: var MFGraph[Cap], i:int, new_cap, new_flow:Cap) =
    let m = self.pos.len
    assert i in 0..<m
    assert default(Cap) <= new_flow and new_flow <= new_cap
    var e = self.g[self.pos[i][0]][self.pos[i][1]].addr
    var re = self.g[e[].dst][e[].rev].addr
    e[].cap = new_cap - new_flow
    re[].cap = new_flow

  proc flow*[Cap](self: var MFGraph[Cap], s, t:int, flow_limit:Cap):Cap =
    assert s in 0..<self.len
    assert t in 0..<self.len
    assert s != t
  
    flowOperation(self,s,t)
    when defined(naclTraceGraph) or defined(naclTraceAll):
      if flowRecording():
        for i in 0..<min(self.pos.len,250):
          let (u,j)=self.pos[i]
          let e=self.g[u][j]
          flowObserve("graph/edge","edge[" & $u & "][" & $e.dst & "]","","#" & $i)
          flowObserve("flow/arc","res[" & $u & "][" & $j & "]",$u & ":" & $e.dst,"forward")
          flowObserve("flow/arc","res[" & $e.dst & "][" & $e.rev & "]",$e.dst & ":" & $u,"reverse")
          flowObserve("flow/edge","edge[" & $i & "]",$u & ":" & $j & " -> " & $e.dst & ":" & $e.rev,
            "forward=" & flowText(e.cap) & " reverse=" & flowText(self.g[e.dst][e.rev].cap))
        if self.pos.len>250: flowObserve("flow/partial","edges","",$self.pos.len)
    when defined(naclTraceGraph) or defined(naclTraceAll):
      var reversePath:seq[string]
    var level, iter = newSeq[int](self.len)
    var que = init_simple_queue[int]()
#    internal::simple_queue<int> que;
  
    proc bfs(self: MFGraph[Cap]) =
      level.fill(-1)
      level[s] = 0
      flowObserve("flow/level","level[" & $s & "]","","0")
      que.clear()
      que.push(s)
      while not que.empty():
        let v = que.front()
        que.pop()
        flowObserve("flow/visit","vertex[" & $v & "]","",$level[v])
        for e in self.g[v]:
          let nextLevel: int = level[e.dst]
          if e.cap == default(Cap) or nextLevel >= 0: continue
          let currentLevel: int = level[v]
          level[e.dst] = currentLevel + 1
          flowObserve("flow/level","level[" & $e.dst & "]",$v,$level[e.dst])
          if e.dst == t: return
          que.push(e.dst)
    proc dfs(self: var MFGraph[Cap], v:int, up:Cap):Cap =
      if v == s:
        flowObserve("flow/path","augment",flowText(up),flowPathText(reversePath))
        return up
      result = default(Cap)
      let level_v: int = level[v]
      var i = iter[v].addr
      while i[] < self.g[v].len:
        let e = self.g[v][i[]].addr
        let nextLevel: int = level[e[].dst]
        flowObserve("flow/examine","res[" & $e[].dst & "][" & $e[].rev & "]",$e[].dst & ":" & $v,flowText(self.g[e[].dst][e[].rev].cap))
        if level_v <= nextLevel or self.g[e[].dst][e[].rev].cap == default(Cap):
          flowObserve("flow/reject","res[" & $e[].dst & "][" & $e[].rev & "]","","level/capacity")
          i[].inc
          continue
        let remaining = up - result
        let capacity = self.g[e[].dst][e[].rev].cap
        when defined(naclTraceGraph) or defined(naclTraceAll):
          if flowRecording():
            reversePath.add "res[" & $e[].dst & "][" & $e[].rev & "]"
        let d = self.dfs(e.dst, if capacity < remaining: capacity else: remaining)
        when defined(naclTraceGraph) or defined(naclTraceAll):
          if flowRecording(): discard reversePath.pop()
        if d <= default(Cap):
          flowObserve("flow/reject","res[" & $e[].dst & "][" & $e[].rev & "]","","no push")
          i[].inc
          continue
        when defined(naclTraceGraph) or defined(naclTraceAll):
          if flowRecording():
            flowObserve("flow/residual","res[" & $v & "][" & $i[] & "]","",flowText(self.g[v][i[]].cap))
            flowObserve("flow/residual","res[" & $e[].dst & "][" & $e[].rev & "]","",flowText(self.g[e[].dst][e[].rev].cap))
        self.g[v][i[]].cap += d
        self.g[e[].dst][e[].rev].cap -= d
        flowObserve("flow/residual","res[" & $v & "][" & $i[] & "]","",flowText(self.g[v][i[]].cap))
        flowObserve("flow/residual","res[" & $e[].dst & "][" & $e[].rev & "]","",flowText(self.g[e[].dst][e[].rev].cap))
        flowObserve("flow/push","res[" & $e[].dst & "][" & $e[].rev & "]",$e[].dst & ":" & $v,flowText(d))
        result += d
        if result == up: return
        i[].inc
      level[v] = self.len

    var flow = default(Cap)
    while flow < flow_limit:
      flowObserve("flow/phase","level graph","","reset")
      self.bfs()
      let sinkLevel: int = level[t]
      if sinkLevel == -1: break
      iter.fill(0)
      let f = self.dfs(t, flow_limit - flow)
      if f == default(Cap): break
      flow += f
      flowObserve("flow/total","flow",flowText(f),flowText(flow))
    flowObserve("flow/result","flow","",flowText(flow))
    return flow

  proc flow*[Cap](self: var MFGraph[Cap], s,t:int):auto = self.flow(s, t, Cap.high)

  proc min_cut*[Cap](self:MFGraph[Cap], s:int):seq[bool] =
    var visited = newSeq[bool](self.len)
    var que = init_simple_queue[int]()
    que.push(s)
    while not que.empty():
      let p = que.front()
      que.pop()
      visited[p] = true
      for e in self.g[p]:
        if e.cap != default(Cap) and not visited[e.dst]:
          visited[e.dst] = true
          que.push(e.dst)
    return visited
