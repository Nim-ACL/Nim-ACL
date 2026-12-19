when not declared ATCODER_EXTRA_MATH_SIMPLEX_HPP:
  const ATCODER_EXTRA_MATH_SIMPLEX_HPP* = 1
  type TwoStageSimplexResult* = enum
    OPTIMAL, UNBOUNDED, NOSOLUTION, UNKNOWN
  import std/sequtils, std/math, std/tables
  from std/strutils import join
  
  proc solveSimplexTableau[T](A: seq[seq[T]], b, c: seq[T], finalBasis: var seq[int],
      retainBasis: static[bool]): tuple[status: TwoStageSimplexResult, v: T, x: seq[T]] =
    mixin getEps, clone
    var EPS = T.getEps()
    #if sizeof(T) == 16:
    #  EPS = T(1) / T(10^11)
    #elif sizeof(T) == 8:
    #  EPS = T(1) / T(10^9)


    var
      (A, b, c) = (A, b, c)
      (N, M) = (A.len, A[0].len)
      a = newSeqWith(N + 2, newSeqWith(M + N + 1, T(0)))
      s = newSeq[int](N + 2)

    for i in 0 ..< N:
      let u = b[i] < -EPS
      if u:
        b[i] = -b[i]
        for j in 0 ..< M:
          A[i][j] = -A[i][j]
    for j in 0 ..< M: a[N + 1][j] = c[j].clone()
    for i in 0 ..< N:
      when T is SomeFloat:
        var zeroRow = true
      for j in 0 ..< M:
        a[i+1][j] = A[i][j].clone()
        when T is SomeFloat:
          zeroRow = zeroRow and A[i][j] == T(0)
      when T is SomeFloat:
        if zeroRow and b[i] != T(0):
          result.status = NOSOLUTION
          return
    for i in 0 ..< N: a[i+1][M+N] = b[i].clone() # add helper table
    for i in 0 ..< N: a[ 0 ][i+M] = T(1)
    for i in 0 ..< N: a[i+1][i+M] = T(1)
    for i in 0 ..< N: s[i+1]      = i+M
    for i in 1 .. N:
      for j in 0 .. N + M:
        a[0][j] -= a[i][j]
    proc print() =
      echo "s = ", s
      echo "a = "
      for i in 0 ..< a.len:
        echo a[i].join("\t")

    proc solve():TwoStageSimplexResult =
      proc pivot(p, q:int) =
        for j in 0 .. N:
          for k in countdown(M, 0):
            if j != p and k != q:
              a[j][k] -= a[p][k] * a[j][q] / a[p][q]
        for j in 0 .. N:
          if j != p: a[j][q] = T(0)
        for k in 0 .. M:
          if k != q:
            a[p][k] = a[p][k] / a[p][q]
        a[p][q] = T(1)
        s[p] = q

      proc solve_sub(lastConstraint: int):TwoStageSimplexResult =
        var p, q: int
        while true:
          q = 0
          while q < M and a[0][q] >= -EPS: q.inc
          if q >= M: break
          p = 1
          while p <= lastConstraint and a[p][q] <= EPS: p.inc
          if p > lastConstraint:
            break
          for i in p + 1 .. lastConstraint:
            if a[i][q] > EPS:
              let
                l = a[i][M] / a[i][q]
                r = a[p][M] / a[p][q]
              if l + EPS < r or (l <= r + EPS and r <= l + EPS and s[i] < s[p]): p = i
          pivot(p, q)
        if q >= M: return OPTIMAL
        else:   return UNBOUNDED

      M += N
      N += 1
      let phaseI = solve_sub(N - 1) # Exclude the Phase II objective from the ratio test.
      if phaseI != OPTIMAL: return UNKNOWN
      if -a[0][M] > EPS: return NOSOLUTION
      let realColumns = M - (N - 1)
      var basic = newSeq[bool](realColumns)
      for i in 1..<N:
        if s[i] < realColumns: basic[s[i]] = true
      var redundant: seq[int]
      for i in 1..<N:
        if s[i] < realColumns: continue
        # A positive artificial variable would make the original point infeasible.
        # With a zero right-hand side, either pivot sign preserves feasibility.
        if a[i][M] != T(0): return UNKNOWN
        var column = -1
        var exactZero = true
        for j in 0..<realColumns:
          let value = a[i][j]
          exactZero = exactZero and value == T(0)
          if column < 0 and not basic[j] and (value > EPS or value < -EPS):
            column = j
        if column >= 0:
          pivot(i,column)
          basic[column] = true
        elif exactZero:
          when T is SomeFloat:
            # A floating tableau can round an independent row to zero.
            # Literal zero input equations may be removed immediately;
            # other rows must use the exact source-equation fallback.
            let original = s[i] - realColumns
            if b[original] != T(0): return UNKNOWN
            for coefficient in A[original]:
              if coefficient != T(0): return UNKNOWN
          redundant.add(i)
        else:
          # A small nonzero floating row is not an exact redundant equality.
          return UNKNOWN
      for k in countdown(redundant.high,0):
        let i = redundant[k]
        a.delete(i)
        s.delete(i)
      N -= redundant.len + 1
      M = realColumns
      swap a[0], a[^1]
      discard a.pop() # modify table
      for i in 0 .. N:
        #swap a[i][M], a[i][^1]
        block:
          var tmp = a[i][M].clone()
          a[i][M] = a[i][^1].clone()
          a[i][^1] = tmp
        a[i].setLen(M + 1)
  
      return solve_sub(N) # The final constraint participates in Phase II.
  
    result.status = solve()
    if result.status == OPTIMAL:
      var x: seq[T] 
      proc solution():T =
        x = newSeqWith(M, T(0))
        for i in 0 ..< N:
          if s[i + 1] in 0 ..< x.len:
            x[s[i+1]] = a[i+1][^1]
          else:
            discard
        return -a[0][M]
      result.v = solution()
      result.x = x
      when retainBasis:
        finalBasis = s[1 .. N]

  const simplexRankLimit = 1'i64 shl 30

  proc exactSimplexRow[T: SomeFloat](row: openArray[T], rhs: T,
                                    integers: var seq[int64]): bool =
    var scale = abs(rhs)
    for value in row:
      if classify(value) in {fcNan, fcInf, fcNegInf}: return false
      scale = max(scale, abs(value))
    if classify(rhs) in {fcNan, fcInf, fcNegInf}: return false
    let largestExponent = frexp(scale).exp
    integers = newSeq[int64](row.len + 1)
    for j in 0..row.len:
      let value = if j == row.len: rhs else: row[j]
      if value == T(0): continue
      let (fraction, exponent) = frexp(value)
      let bits = exponent - largestExponent + 24
      if bits <= 0: return false
      let scaled = float64(fraction) * float64(1'u64 shl bits)
      if floor(scaled) != scaled: return false
      integers[j] = int64(scaled)
    true

  proc simplexIndependentRows[T: SomeFloat](A: seq[seq[T]], b: seq[T],
                                             keep: var seq[int]): bool =
    var basis: seq[seq[int64]]
    var pivots: seq[int]
    for i, coefficients in A:
      var row: seq[int64]
      if not exactSimplexRow(coefficients, b[i], row): return false
      for k, pivot in pivots:
        let factor = row[pivot]
        if factor == 0: continue
        let diagonal = basis[k][pivot]
        let divisor = gcd(abs(factor), abs(diagonal))
        let left = diagonal div divisor
        let right = factor div divisor
        var common = 0'i64
        for j in 0..<row.len:
          # Every multiplicand is bounded by simplexRankLimit.
          row[j] = row[j] * left - basis[k][j] * right
          common = gcd(common, abs(row[j]))
        if common > 1:
          for entry in row.mitems: entry = entry div common
        for entry in row:
          if abs(entry) > simplexRankLimit: return false
      var pivot = 0
      while pivot < row.len and row[pivot] == 0: inc pivot
      if pivot == row.high: return false # inconsistent augmented equality
      if pivot == row.len: continue     # exactly in the span of retained rows
      keep.add(i)
      pivots.add(pivot)
      basis.add(row)
    keep.len > 0 and keep.len < A.len

  proc simplexDyadicDuplicates[T: SomeFloat](A: seq[seq[T]],
      b: seq[T], keep: var seq[int]): bool =
    # An exact row signature, up to a sign and power-of-two factor.
    # Keeping exponents separate avoids underflow or rounded rescaling.
    type Term = tuple[fraction: T, exponent: int]
    var seen = initTable[seq[Term], bool]()
    keep.setLen(0)
    for i, row in A:
      var terms = newSeq[Term](row.len + 1)
      var referenceExponent = 0
      var negate = false
      var hasNonzero = false
      for j in 0..row.len:
        let value = if j == row.len: b[i] else: row[j]
        if classify(value) in {fcNan, fcInf, fcNegInf}: return false
        if value == T(0): continue
        let (fraction, exponent) = frexp(value)
        if not hasNonzero:
          referenceExponent = exponent
          negate = fraction < T(0)
          hasNonzero = true
        let orientedFraction = if negate: -fraction else: fraction
        terms[j] = (orientedFraction, exponent - referenceExponent)
      if hasNonzero and not seen.hasKey(terms):
        seen[terms] = true
        keep.add(i)
    keep.len > 0 and keep.len < A.len

  template simplexUnitRoundoff(T: typedesc): float64 =
    when T is float32: 1.1920928955078125e-7
    else: 2.220446049250313e-16

  proc simplexDualResiduals[T: SomeFloat](A: seq[seq[T]], b, c: seq[T],
                                           basis: seq[int], objective: T): bool =
    let n = A.len
    if basis.len != n: return false
    var table = newSeqWith(n, newSeq[float64](n + 1))
    for i, column in basis:
      if column notin 0..<c.len: return false
      for row in 0..<n:
        table[i][row] = float64(A[row][column])
      table[i][n] = float64(c[column])
    for j in 0..<n:
      var pivot = j
      for i in j+1..<n:
        if abs(table[i][j]) > abs(table[pivot][j]): pivot = i
      swap(table[j], table[pivot])
      let divisor = table[j][j]
      if divisor == 0.0 or classify(divisor) in {fcNan, fcInf, fcNegInf}: return false
      for k in j..n:
        table[j][k] /= divisor
      for i in 0..<n:
        if i == j: continue
        let factor = table[i][j]
        for k in j..n:
          table[i][k] -= factor * table[j][k]

    let tolerance = 16.0 * simplexUnitRoundoff(T) * float64(n + 1)
    for j in 0..c.len:
      let expected = if j == c.len: float64(objective) else: float64(c[j])
      var actual = 0.0
      var magnitude = abs(expected)
      for i in 0..<n:
        let coefficient = if j == c.len: b[i] else: A[i][j]
        let term = table[i][n] * float64(coefficient)
        actual += term
        magnitude += abs(term)
      if classify(magnitude) in {fcNan, fcInf, fcNegInf}: return false
      if j == c.len:
        if not (abs(actual - expected) <= tolerance * magnitude): return false
      elif not (actual - expected <= tolerance * magnitude):
        return false
    true

  proc simplexOriginalResiduals[T: SomeFloat](A: seq[seq[T]], b, c, x: seq[T],
                                               objective: T): bool =
    if x.len != c.len: return false
    let eps = simplexUnitRoundoff(T)
    for value in x:
      if classify(value) in {fcNan, fcInf, fcNegInf} or value < T(0): return false
    for i in 0..A.len:
      let coefficients = if i == A.len: c else: A[i]
      let expected = if i == A.len: objective else: b[i]
      var
        actual = 0.0
        magnitude = abs(float64(expected))
      for j, coefficient in coefficients:
        let term = float64(coefficient) * float64(x[j])
        actual += term
        magnitude += abs(term)
      if classify(magnitude) in {fcNan, fcInf, fcNegInf} or
          not (abs(actual - float64(expected)) <= 16.0 * eps * float64(x.len + 1) * magnitude):
        return false
    true

  proc twoStageSimplex*[T](A: seq[seq[T]], b, c: seq[T]):
      tuple[status: TwoStageSimplexResult, v: T, x: seq[T]] =
    mixin getEps, clone
    var basis: seq[int]
    result = solveSimplexTableau(A, b, c, basis, false)
    when T is SomeFloat:
      if result.status != UNKNOWN: return
      var keep: seq[int]
      if not simplexIndependentRows(A, b, keep) and
          not simplexDyadicDuplicates(A, b, keep): return
      var reducedA = newSeqOfCap[seq[T]](keep.len)
      var reducedB = newSeqOfCap[T](keep.len)
      for i in keep:
        reducedA.add(A[i])
        reducedB.add(b[i])
      let candidate = solveSimplexTableau(reducedA, reducedB, c, basis, true)
      case candidate.status
      of OPTIMAL:
        if simplexOriginalResiduals(A, b, c, candidate.x, candidate.v) and
            simplexDualResiduals(reducedA, reducedB, c, basis, candidate.v):
          result = candidate
      of NOSOLUTION, UNBOUNDED:
        result = candidate
      of UNKNOWN:
        discard
