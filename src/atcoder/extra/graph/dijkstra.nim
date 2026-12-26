when not declared ATCODER_EXTRA_DIJKSTRA_HPP:
  const ATCODER_EXTRA_DIJKSTRA_HPP* = 1
  import std/heapqueue, std/sequtils
  import atcoder/extra/debug/graph_trace
  import std/deques, std/options, std/sets, std/tables
  import atcoder/extra/graph/graph_template
  import atcoder/extra/other/inf
  import atcoder/extra/graph/graph_concept

  type DijkstraObj*[T, U] = object
    src*, dst*: U
    weight*: T
  proc `<`*[T, U](a, b:DijkstraObj[T, U]):bool = a.weight < b.weight
  proc initDijkstraObj[T, U](src, dst:U, weight:T):DijkstraObj[T, U] =
    DijkstraObj[T, U](src:src, dst:dst, weight:weight)

  include atcoder/extra/graph/dijkstra_result

  proc dijkstra01*[G:Graph](g:G, s:G.U or seq[G.U]): auto = 
    var default_val: tuple[dist:G.T, prev_set:bool, prev:G.U]
    default_val.dist = G.T.inf
    default_val.prev_set = false
    var
      a = initNodeArray(g, default_val, g.len)
      Q = initDeque[DijkstraObj[G.T, G.U]]()
    when s is G.U:
      var p = a[s]
      p[].dist = G.T(0)
      p[].prev = s
      graphAuto(G): graphObserve("graph/start","dist[" & $s & "]","","0")
      Q.addFirst(DijkstraObj[G.T, G.U](src:s, dst:s, weight:G.T(0)))
      graphAuto(G): graphObserve("graph/push-first","vertex[" & $s & "]","","0")
    else:
      for s in s:
        var p = a[s]
        p[].dist = G.T(0)
        p[].prev = s
        graphAuto(G): graphObserve("graph/start","dist[" & $s & "]","","0")
        Q.addFirst(DijkstraObj[G.T, G.U](src: s, dst:s, weight:G.T(0)))
        graphAuto(G): graphObserve("graph/push-first","vertex[" & $s & "]","","0")
    while Q.len > 0:
      var e = Q.popFirst()
      graphAuto(G): graphObserve("graph/pop","vertex[" & $e.dst & "]","",$e.weight)
      var p = a[e.dst]
      if p[].prev_set:
        graphAuto(G): graphObserve("graph/stale","vertex[" & $e.dst & "]","",$e.weight)
        continue
      p[].prev_set = true
      p[].prev = e.src
      graphAuto(G): graphObserve("graph/settle","vertex[" & $e.dst & "]","",$e.weight)
      graphAuto(G): graphObserve("graph/parent","parent[" & $e.dst & "]","",$e.src)
      for f in g[e.dst]:
        var w = e.weight + f.weight
        var p = a[f.dst]
        if p[].dist > w:
          graphAuto(G): graphRelax(e.dst,f.dst,f.weight,p[].dist,w,true)
          p[].dist = w;
          if f.weight == 0:
            Q.addFirst(initDijkstraObj(e.dst, f.dst, w))
            graphAuto(G): graphObserve("graph/push-first","vertex[" & $f.dst & "]","",$w)
          else:
            Q.addLast(initDijkstraObj(e.dst, f.dst, w))
            graphAuto(G): graphObserve("graph/push-last","vertex[" & $f.dst & "]","",$w)
        else:
          graphAuto(G): graphRelax(e.dst,f.dst,f.weight,p[].dist,w,false)
    result = DijkstraResult[G.T, G.U, G.useId](a:a)

  type DijkstraGraph = concept g
    g is Graph

  proc dijkstra*[G: DijkstraGraph](g:var G, s:G.U or seq[G.U]): auto =
    var default_val: tuple[dist:G.T, prev_set:bool, prev:G.U]
    default_val.dist = G.T.inf
    default_val.prev_set = false
    var
      a = initNodeArray(g, default_val, g.len)
      Q = initHeapQueue[DijkstraObj[G.T, G.U]]()
    when s is G.U:
      var p = a[s]
      p[].dist = g.T(0)
      graphAuto(G): graphObserve("graph/start","dist[" & $s & "]","","0")
      Q.push(initDijkstraObj(s,s,g.T(0)))
      graphAuto(G): graphObserve("graph/push","vertex[" & $s & "]","","0")
    else:
      for s in s:
        var p = a[s]
        p[].dist = g.T(0)
        graphAuto(G): graphObserve("graph/start","dist[" & $s & "]","","0")
        Q.push(initDijkstraObj(s,s,g.T(0)))
        graphAuto(G): graphObserve("graph/push","vertex[" & $s & "]","","0")
    while Q.len > 0:
      var e = Q.pop()
      graphAuto(G): graphObserve("graph/pop","vertex[" & $e.dst & "]","",$e.weight)
      var p = a[e.dst]
      if p.prev_set:
        graphAuto(G): graphObserve("graph/stale","vertex[" & $e.dst & "]","",$e.weight)
        continue
      p[].prev_set = true
      p[].prev = e.src
      graphAuto(G): graphObserve("graph/settle","vertex[" & $e.dst & "]","",$e.weight)
      graphAuto(G): graphObserve("graph/parent","parent[" & $e.dst & "]","",$e.src)
      for f in g[e.dst]:
        var w = e.weight + f.weight
        var p = a[f.dst]
        if p[].dist > w:
          graphAuto(G): graphRelax(e.dst,f.dst,f.weight,p[].dist,w,true)
          p[].dist = w;
          Q.push(initDijkstraObj(e.dst, f.dst, w))
          graphAuto(G): graphObserve("graph/push","vertex[" & $f.dst & "]","",$w)
        else:
          graphAuto(G): graphRelax(e.dst,f.dst,f.weight,p[].dist,w,false)
    result = DijkstraResult[G.T, G.U, G.useId](a:a)
