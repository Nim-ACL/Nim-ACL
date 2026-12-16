## Source tests only: not executed without a Nim compiler.
import std/[unittest, hashes]
import atcoder/extra/heuristic/beam_search

type
  Candidate = object
    id: int
    group: int
    quality: int
  CollisionKey = object
    value: int
  RefCandidate = ref object
    quality: int

proc better(a, b: Candidate): bool =
  a.quality > b.quality

proc groupKey(candidate: Candidate): int =
  candidate.group

proc hash(key: CollisionKey): Hash =
  # Deliberately collide every key: equality must still distinguish them.
  Hash(0)

proc `==`(a, b: CollisionKey): bool =
  a.value == b.value

proc collisionKey(candidate: Candidate): CollisionKey =
  CollisionKey(value: candidate.group)

proc ids(candidates: openArray[Candidate]): seq[int] =
  result = @[]
  for candidate in candidates:
    result.add(candidate.id)

suite "deterministic batch beam selection":
  test "top-k, stable ties, and input preservation":
    let candidates = @[
      Candidate(id: 0, group: 0, quality: 4),
      Candidate(id: 1, group: 1, quality: 9),
      Candidate(id: 2, group: 2, quality: 9),
      Candidate(id: 3, group: 3, quality: 2)
    ]
    check ids(selectBeam(candidates, 3, better)) == @[1, 2, 0]
    check ids(candidates) == @[0, 1, 2, 3]
    check ids(selectBeam(candidates, 20, better)) == @[1, 2, 0, 3]

  test "custom comparator can minimize":
    let candidates = @[
      Candidate(id: 0, quality: 8),
      Candidate(id: 1, quality: -3),
      Candidate(id: 2, quality: 2)
    ]
    let selected = selectBeam(candidates, 2,
      proc(a, b: Candidate): bool = a.quality < b.quality)
    check ids(selected) == @[1, 2]

  test "duplicate keeps later improvement and earliest equal optimum":
    let candidates = @[
      Candidate(id: 0, group: 0, quality: 3),
      Candidate(id: 1, group: 1, quality: 9),
      Candidate(id: 2, group: 0, quality: 9),
      Candidate(id: 3, group: 2, quality: 9),
      Candidate(id: 4, group: 0, quality: 9)
    ]
    check ids(selectBeamUnique(candidates, 3, groupKey, better)) == @[1, 2, 3]
    check ids(selectBeamUnique(candidates, 2, groupKey, better)) == @[1, 2]
    check ids(selectBeamUnique(candidates, 100, groupKey, better)) == @[1, 2, 3]

  test "hash collisions are not duplicate states":
    let candidates = @[
      Candidate(id: 0, group: 10, quality: 2),
      Candidate(id: 1, group: 20, quality: 5),
      Candidate(id: 2, group: 10, quality: 7),
      Candidate(id: 3, group: 30, quality: 3)
    ]
    let selected = selectBeamUnique(candidates, 3, collisionKey, better)
    check ids(selected) == @[2, 1, 3]

  test "zero width and empty input call neither callback":
    var comparisons = 0
    var keys = 0
    let candidates = @[Candidate(id: 0, group: 0, quality: 1)]
    let empty = newSeq[Candidate]()
    let countBetter = proc(a, b: Candidate): bool =
      inc comparisons
      a.quality > b.quality
    let countKey = proc(candidate: Candidate): int =
      inc keys
      candidate.group

    check selectBeam(candidates, 0, countBetter).len == 0
    check selectBeam(empty, 10, countBetter).len == 0
    check selectBeamUnique(candidates, 0, countKey, countBetter).len == 0
    check selectBeamUnique(empty, 10, countKey, countBetter).len == 0
    check comparisons == 0
    check keys == 0

  test "negative width is invalid even with empty input":
    let empty = newSeq[Candidate]()
    expect ValueError:
      discard selectBeam(empty, -1, better)
    expect ValueError:
      discard selectBeamUnique(empty, -1, groupKey, better)

  test "nonempty selection rejects nil callbacks":
    let candidates = @[Candidate(id: 0, group: 0, quality: 1)]
    var noBetter: proc(a, b: Candidate): bool {.closure.}
    var noKey: proc(candidate: Candidate): int {.closure.}
    expect ValueError:
      discard selectBeam(candidates, 1, noBetter)
    expect ValueError:
      discard selectBeamUnique(candidates, 1, groupKey, noBetter)
    expect ValueError:
      discard selectBeamUnique(candidates, 1, noKey, better)

  test "ref states are returned without an implicit deep clone":
    let state = RefCandidate(quality: 7)
    let selected = selectBeam(@[state], 1,
      proc(a, b: RefCandidate): bool = a.quality > b.quality)
    selected[0].quality = 10
    check state.quality == 10
