when not declared ATCODER_HUNGARIAN_HPP:
  const ATCODER_HUNGARIAN_HPP* = 1
  proc hungarian*[T](A:seq[seq[T]]):(T, seq[int]) =
    doAssert A.len > 0
    for row in A: doAssert row.len == A.len
    let
      N = A.len + 1
      M = A[0].len + 1
    var
      P = newSeq[int](M)
      way = newSeq[int](M)
      U = newSeq[int](N)
      V = newSeq[int](M)
      minV = newSeq[T](M)
      used = newSeq[bool](M)
      hasMin = newSeq[bool](M)
    for i in 1..<N:
      P[0] = i
      for j in 0..<M:
        hasMin[j] = false
        used[j] = false
      var j0 = 0
      while P[j0] != 0:
        var (i0, j1) = (P[j0], 0)
        used[j0] = true
        for j in 1..<M:
          if used[j]: continue
          let curr = A[i0-1][j-1] - U[i0] - V[j]
          if not hasMin[j] or curr < minV[j]:
            minV[j] = curr
            way[j] = j0
            hasMin[j] = true
          if j1 == 0 or minV[j] < minV[j1]: j1 = j
        let delta = minV[j1]
        for j in 0..<M:
          if used[j]: U[P[j]] += delta; V[j] -= delta
          elif hasMin[j]: minV[j] -= delta
        j0 = j1
      while true:
        P[j0] = P[way[j0]];
        j0 = way[j0];
        if j0 == 0: break
    var Q = newSeq[int](N - 1)
    for j in 1..<M:
      Q[P[j] - 1] = j - 1
    return (-V[0], Q)
