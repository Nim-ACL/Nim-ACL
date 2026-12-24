when not declared(ATCODER_EXTRA_DEBUG_STRESS_TEST_HPP):
  const ATCODER_EXTRA_DEBUG_STRESS_TEST_HPP* = 1

  import std/[algorithm, json, monotimes, options, random, sets, times]
  import atcoder/extra/other/random_tree

  type
    ArrayShape* = enum randomValues, equalValues, increasingValues,
      decreasingValues, repeatedValues, boundaryValues
    TreeShape* = enum uniformTree, pathTree, starTree, recentParentTree
    GraphShape* = enum undirectedGraph, directedGraph, connectedGraph, acyclicGraph,
      bipartiteGraph
    TestEdge* = tuple[src, dst: int]
    StressFailure*[I, O] = object
      seed*: int64
      trial*: int
      label*, difference*: string
      input*: I
      expected*, actual*: O
      fastNs*, referenceNs*: int64
    TestOutcome*[T] = object
      ok*: bool
      value*: T
      exceptionName*, message*: string

  proc captureTestOutcome*[T](run: proc(): T): TestOutcome[T] =
    ## For explicit local testing with runtime checks and catchable panics.
    ## The caller controls isolation; process crashes and hangs cannot be caught.
    try:
      result.value = run()
      result.ok = true
    except CatchableError, IndexDefect, RangeDefect, OverflowDefect,
        AssertionDefect, DivByZeroDefect:
      let error = getCurrentException()
      result.exceptionName = $error.name
      result.message = error.msg

  proc drawInt(rng: var Rand, values: HSlice[int, int]): int =
    doAssert values.a <= values.b
    const signBit = uint(1) shl (sizeof(int) * 8 - 1)
    let lo = cast[uint](values.a) xor signBit
    let hi = cast[uint](values.b) xor signBit
    let span = hi - lo + 1'u
    var sample = uint(rng.next and uint64(high(uint)))
    if span != 0:
      let threshold = (0'u - span) mod span
      while sample < threshold: sample = uint(rng.next and uint64(high(uint)))
      sample = lo + sample mod span
    cast[int](sample xor signBit)

  proc randomArray*(rng: var Rand, n: int, values: HSlice[int, int],
                    shape = randomValues): seq[int] =
    doAssert n >= 0 and values.a <= values.b
    result = newSeq[int](n)
    if n == 0: return
    case shape
    of equalValues:
      let v = rng.drawInt(values)
      for x in result.mitems: x = v
    of repeatedValues:
      let pool = [rng.drawInt(values), rng.drawInt(values), rng.drawInt(values)]
      for x in result.mitems: x = pool[rng.rand(pool.high)]
    of boundaryValues:
      var pool = @[values.a, values.b]
      if values.a < values.b:
        pool.add values.a + 1
        pool.add values.b - 1
      for x in [-1, 0, 1]:
        if x in values: pool.add x
      for x in result.mitems: x = pool[rng.rand(pool.high)]
    else:
      for x in result.mitems: x = rng.drawInt(values)
      if shape == increasingValues: result.sort
      if shape == decreasingValues: result.sort(Descending)

  proc randomPermutation*(rng: var Rand, n: int): seq[int] =
    doAssert n >= 0
    result = newSeq[int](n)
    for i in 0..<n: result[i] = i
    rng.shuffle(result)

  proc randomString*(rng: var Rand, n: int, alphabet: string): string =
    doAssert n >= 0 and (n == 0 or alphabet.len > 0)
    result = newString(n)
    for c in result.mitems: c = alphabet[rng.rand(alphabet.high)]

  proc randomTree*(rng: var Rand, n: int, shape = uniformTree): seq[TestEdge] =
    doAssert n >= 0
    if n < 2: return
    if shape == uniformTree:
      for (a,b) in pruefer_decode(rng.randomArray(n-2, 0..n-1)):
        result.add (a,b)
    else:
      let order = rng.randomPermutation(n)
      for i in 1..<n:
        let parent = case shape
          of pathTree: i-1
          of starTree: 0
          else: rng.rand(max(0,i-3)..i-1)
        result.add (order[parent],order[i])

  proc randomGraph*(rng: var Rand, n, m: int, shape = undirectedGraph,
                    left = 0, isolate = 0, tree = uniformTree): seq[TestEdge] =
    ## Simple graph. For isolate > 0 the final isolate vertices have degree zero.
    ## The caller selects density using m. Candidate enumeration uses O(n²) space.
    doAssert n >= 0 and m >= 0 and isolate in 0..n
    doAssert shape != connectedGraph or isolate == 0
    let active = n - isolate
    doAssert shape != bipartiteGraph or left in 0..active
    var used = initHashSet[TestEdge]()
    if shape == connectedGraph:
      doAssert m >= max(0,n-1)
      for edge in rng.randomTree(n,tree):
        let normalized = (min(edge.src,edge.dst),max(edge.src,edge.dst))
        used.incl normalized
        result.add normalized
    let order = if shape == acyclicGraph: rng.randomPermutation(active) else: @[]
    var candidates: seq[TestEdge]
    for i in 0..<active:
      for j in 0..<active:
        if i == j or (shape != directedGraph and i > j): continue
        if shape == bipartiteGraph and (i >= left or j < left): continue
        let edge: TestEdge = if shape == acyclicGraph: (order[i], order[j]) else: (i,j)
        if edge notin used: candidates.add edge
    doAssert m - result.len <= candidates.len
    let extras = m - result.len
    for i in 0..<extras:
      let j = rng.rand(i..candidates.high)
      swap candidates[i], candidates[j]
      result.add candidates[i]
    rng.shuffle(result)

  proc randomWeightedTree*(rng: var Rand, n: int, weights: HSlice[int,int],
                           shape = uniformTree): seq[tuple[src,dst,weight:int]] =
    for edge in rng.randomTree(n,shape):
      result.add (edge.src,edge.dst,rng.drawInt(weights))

  proc randomMatrix*(rng: var Rand, rows,cols: int, values: HSlice[int,int],
                     duplicateLastRow = false): seq[seq[int]] =
    ## Nested sequence representation. An empty row collection has no width.
    doAssert rows >= 0 and cols >= 0
    for i in 0..<rows:
      result.add rng.randomArray(cols,values)
    if duplicateLastRow and rows >= 2:
      result[^1] = result[0]

  proc randomQueries*[T](rng: var Rand, count: int,
                        generate: proc(rng: var Rand, index: int): T): seq[T] =
    ## The callback can maintain query-specific state, including valid indices.
    doAssert count >= 0
    for i in 0..<count: result.add generate(rng,i)

  proc firstDifference*[T](expected, actual: T): string =
    if expected != actual: "value" else: ""

  proc firstDifference*[T](expected, actual: openArray[T]): string =
    for i in 0..<min(expected.len,actual.len):
      if expected[i] != actual[i]: return "[" & $i & "]"
    if expected.len != actual.len: return "length at [" & $min(expected.len,actual.len) & "]"

  proc firstDifference*[T](expected, actual: seq[T]): string =
    firstDifference(expected.toOpenArray(0, expected.high),
                    actual.toOpenArray(0, actual.high))

  proc firstDifference*(expected, actual: string): string =
    firstDifference(expected.toOpenArray(0, expected.high),
                    actual.toOpenArray(0, actual.high))

  proc firstDifference*[T](expected, actual: TestOutcome[T]): string =
    if expected.ok != actual.ok:
      return if actual.ok: "expected exception " & expected.exceptionName
             else: "actual exception " & actual.exceptionName
    if expected.ok:
      return firstDifference(expected.value, actual.value)
    if expected.exceptionName != actual.exceptionName: return "exception type"
    if expected.message != actual.message: return "exception message"

  proc replayInput*[I](generate: proc(rng: var Rand): I, seed: int64, trial: int): I =
    doAssert trial >= 0
    var rng = initRand(seed)
    for i in 0..trial: result = generate(rng)

  proc stressTest*[I, O](generate: proc(rng: var Rand): I,
      fast, reference: proc(input: I): O, trials = 1000, seed = 1'i64,
      compare: proc(input: I, expected, actual: O): string = nil,
      label = "", failurePath = ""): Option[StressFailure[I,O]] =
    ## The comparison returns an empty string on agreement. Inputs and RNG
    ## effects are owned by the generator; callbacks should be deterministic.
    ## For timeouts, run the whole test executable under a process supervisor.
    doAssert trials >= 0
    var rng = initRand(seed)
    for i in 0..<trials:
      let input = generate(rng)
      let start = getMonoTime()
      let actual = fast(input)
      let middle = getMonoTime()
      let expected = reference(input)
      let endTime = getMonoTime()
      let difference = if compare == nil: firstDifference(expected,actual)
                       else: compare(input,expected,actual)
      if difference.len != 0:
        let f = StressFailure[I,O](seed:seed, trial:i, label:label,
          input:input, expected:expected, actual:actual, difference:difference,
          fastNs:(middle-start).inNanoseconds, referenceNs:(endTime-middle).inNanoseconds)
        if failurePath.len > 0:
          writeFile(failurePath, pretty(%*{"seed":seed,"trial":i,"label":label,
            "input": $input,"expected": $expected,"actual": $actual,
            "difference":difference,"fastNs":f.fastNs,"referenceNs":f.referenceNs}) & "\n")
        return some(f)
