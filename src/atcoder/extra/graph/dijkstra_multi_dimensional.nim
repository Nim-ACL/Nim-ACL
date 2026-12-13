# multi_dimensional_dijkustra {{{
when not declared ATCODER_DIJKSTRA_MULTI_DIMENSIONAL:
  const ATCODER_DIJKSTRA_MULTI_DIMENSIONAL* = 1

  import atcoder/extra/structure/internal_heapqueue
  import std/[strformat, macros, sequtils, sets, tables]

  macro TupleSeq*(lens: tuple; init): untyped =
    let shape = lens.getTypeImpl
    var dimensions = shape.len
    if shape.kind == nnkTupleTy:
      dimensions = 0
      for field in shape:
        dimensions += field.len - 2
    result = init
    for i in countdown(dimensions - 1, 0):
      let length = newTree(nnkBracketExpr, lens, newLit(i))
      result = newCall(bindSym"newSeqWith", length, result)

  macro `[]`(a: untyped, p: tuple): untyped =
    var strBody = fmt"{a.repr}"
    for i, _ in p.getTypeImpl: strBody &= fmt"[{p.repr}[{i}]]"
    parseStmt(strBody)
  macro `[]=`(a: untyped, p: tuple, x: untyped): untyped =
    var strBody = fmt"{a.repr}"
    for i, _ in p.getTypeImpl: strBody &= fmt"[{p.repr}[{i}]]"
    strBody &= fmt" = {x.repr}"
    parseStmt(strBody)

  type GraphIterativeC = concept graph
    mixin P, Weight, adj
    type Point = graph.P
    type Distance = graph.Weight
    var p: Point
    for next in adj(graph, Distance(0), p):
      discard

  proc dijkstra*[G: GraphIterativeC; S, W](g: G, s: S, limit: W): auto =
    mixin P, Weight, adj
    const UseArray = compiles(g.dim)
    type Point = P(G)
    type Distance = Weight(G)
    let bound: Distance = limit

    type DP = object
      d: Distance
      p: Point

    proc heapCmp(a, b:DP):bool = a.d < b.d

    when UseArray:
      var
        vis = TupleSeq(g.dim, false)
        dist = TupleSeq(g.dim, bound)
    else:
      var
        vis = initHashSet[Point]()
        dist = initTable[Point, Distance]()

    var Q = initHeapQueue(heapCmp)

    proc set_push(d: Distance, p: Point) =
      when UseArray:
        if vis[p]: return
      else:
        if p in vis: return
        if p notin dist: dist[p] = bound
      if dist[p] <= d: return
      dist[p] = d
      Q.push(DP(d:d, p:p))

    when s is Point:
      let s = [s]

    # initial
    for p in s:
      set_push(Distance(0), p)

    # iteration
    while Q.len > 0:
      let dp = Q.pop()
      let (d, p) = (dp.d, dp.p)
      when UseArray:
        if vis[p]: continue
        vis[p] = true
      else:
        if p in vis: continue
        vis.incl p
      for dp2 in g.adj(d, p):
        let (d2, p2) = dp2
        set_push(d2, p2)

    return dist

  proc dijkstra*[G: GraphIterativeC; S](g: G, s: S): auto =
    mixin Weight, inf
    dijkstra(g, s, Weight(G).inf)
# }}}


