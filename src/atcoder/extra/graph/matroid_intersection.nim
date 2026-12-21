when not declared ATCODER_EXTRA_GRAPH_MATROID_INTERSECTION_HPP:
  const ATCODER_EXTRA_GRAPH_MATROID_INTERSECTION_HPP* = 1

  proc maximumCommonIndependentSet*(
    size: int,
    independentFirst, independentSecond: proc (selected: openArray[bool]): bool
  ): seq[int] =
    ## Returns sorted indices in a maximum-cardinality common independent set.
    ## The two oracles must describe matroids on 0..<size and accept the empty set.
    ## Each augmentation makes O(size^2) calls and uses O(size) auxiliary space.
    doAssert size >= 0
    var selected = newSeq[bool](size)
    var parent = newSeq[int](size)
    var queue = newSeqOfCap[int](size)
    doAssert independentFirst(selected) and independentSecond(selected)

    while true:
      for p in parent.mitems: p = -2
      queue.setLen(0)
      for x in 0..<size:
        if selected[x]: continue
        selected[x] = true
        if independentFirst(selected):
          parent[x] = -1
          queue.add(x)
        selected[x] = false

      var head = 0
      var terminal = -1
      while head < queue.len:
        let x = queue[head]
        inc head
        if not selected[x]:
          selected[x] = true
          let canEnd = independentSecond(selected)
          selected[x] = false
          if canEnd:
            terminal = x
            break

        for y in 0..<size:
          if parent[y] != -2 or selected[x] == selected[y]: continue
          let fromInside = selected[x]
          selected[x] = not selected[x]
          selected[y] = not selected[y]
          let canExchange =
            if fromInside: independentFirst(selected)
            else: independentSecond(selected)
          selected[x] = not selected[x]
          selected[y] = not selected[y]
          if canExchange:
            parent[y] = x
            queue.add(y)

      if terminal < 0: break
      while terminal >= 0:
        selected[terminal] = not selected[terminal]
        terminal = parent[terminal]

    for x in 0..<size:
      if selected[x]: result.add(x)
