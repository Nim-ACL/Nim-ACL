## Deterministic, batch-oriented beam selection.
##
## These helpers rank one already-generated layer. The caller owns expansion,
## depth-dependent evaluation, path reconstruction, and state allocation.
##
## `better(a, b)` must be a strict weak ordering: true means that a ranks
## ahead of b. It must not mutate candidates or change during selection.
## Neither-better ties retain original input order. If floating-point scores
## are used, the caller must define a consistent policy for NaN values.
##
## Candidates are stored and returned using ordinary Nim value assignment.
## There is no explicit deep clone. In particular, ref/pointer fields can
## remain shared; callers needing independent mutable states must clone them.
##

import std/[algorithm, sets]

type
  BeamEntry[T] = object
    inputIndex: int
    value: T

proc rankCandidates[T](
    candidates: openArray[T];
    better: proc(a, b: T): bool {.closure.}
): seq[BeamEntry[T]] =
  # Store the values in entries so that the comparison closure does not
  # capture an openArray parameter.
  result = newSeqOfCap[BeamEntry[T]](candidates.len)
  for i, candidate in candidates:
    result.add(BeamEntry[T](inputIndex: i, value: candidate))

  result.sort(proc(a, b: BeamEntry[T]): int =
    if better(a.value, b.value):
      return -1
    if better(b.value, a.value):
      return 1
    # Make the tie rule independent of the sorting algorithm's stability.
    if a.inputIndex < b.inputIndex:
      return -1
    if a.inputIndex > b.inputIndex:
      return 1
    return 0
  )

proc selectBeam*[T](
    candidates: openArray[T];
    width: int;
    better: proc(a, b: T): bool {.closure.}
): seq[T] =
  ## Return the best min(width, candidates.len) candidates, best first.
  ##
  ## Negative width raises ValueError, including for an empty input.
  ## Zero width or empty input returns an empty seq without calling better.
  ## A nonempty selection requires a non-nil better callback.
  ##
  ## N candidates: O(N log N) comparisons, O(N) auxiliary entries, and
  ## O(min(width, N)) result storage, excluding the costs of copying T and
  ## running the user comparator. The input order is not modified.
  if width < 0:
    raise newException(ValueError, "beam width must be nonnegative")
  if width == 0 or candidates.len == 0:
    return @[]
  if better == nil:
    raise newException(ValueError, "beam comparator must not be nil")

  let ranked = rankCandidates(candidates, better)
  let count = min(width, ranked.len)
  result = newSeqOfCap[T](count)
  for i in 0 ..< count:
    result.add(ranked[i].value)

proc selectBeamUnique*[T, K](
    candidates: openArray[T];
    width: int;
    key: proc(candidate: T): K {.closure.};
    better: proc(a, b: T): bool {.closure.}
): seq[T] =
  ## Return at most width candidates with distinct keys, best first.
  ##
  ## Each key retains its best candidate; if its best candidates tie, the
  ## earliest input candidate is retained. Ties between retained candidates
  ## use the input positions of those retained candidates, not the first
  ## occurrence of each key.
  ##
  ## K must support hash and == consistent with one another. A hash collision
  ## alone never causes deduplication: HashSet also checks key equality.
  ## Equality is equality of K, so callers must include all state information
  ## relevant to future expansion. A ref-valued key usually compares identity
  ## unless the caller supplies a different ==. Do not mutate keys while this
  ## procedure is running.
  ##
  ## Negative width raises ValueError. Zero width or empty input calls neither
  ## callback. Nonempty selection requires both callbacks to be non-nil.
  ##
  ## Sorting costs O(N log N) comparisons. The scan uses expected O(N) hash
  ## operations and O(min(width, N)) retained keys; adversarial collisions can
  ## make the scan quadratic. Total auxiliary entry/key/result storage is
  ## O(N + min(width, N)), excluding the costs of T/K copying and callbacks.
  if width < 0:
    raise newException(ValueError, "beam width must be nonnegative")
  if width == 0 or candidates.len == 0:
    return @[]
  if better == nil:
    raise newException(ValueError, "beam comparator must not be nil")
  if key == nil:
    raise newException(ValueError, "beam key callback must not be nil")

  let ranked = rankCandidates(candidates, better)
  var seen = initHashSet[K]()
  result = newSeqOfCap[T](min(width, ranked.len))
  for entry in ranked:
    let candidateKey = key(entry.value)
    if candidateKey notin seen:
      seen.incl(candidateKey)
      result.add(entry.value)
      if result.len == width:
        break
