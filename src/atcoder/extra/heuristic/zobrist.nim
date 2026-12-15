## Optional incremental state-hash keys; not a state equality predicate.
## Keys are immutable after construction. The caller owns its state and hash.
import std/random

type ZobristTable* = object
  offsets: seq[int]
  keys: seq[uint64]

proc initZobristTable*(domains: openArray[int]; rng: var Rand): ZobristTable =
  ## Position i has values 0 ..< domains[i]. O(sum(domains)) time and memory.
  ## Consumes exactly sum(domains) calls to rng.next, after validating all
  ## domains. Empty/default tables hash the empty state to zero.
  var total = 0
  for count in domains:
    if count <= 0 or total > high(int) - count:
      raise newException(ValueError, "positive domains with representable total required")
    total += count
  if domains.len == high(int):
    raise newException(ValueError, "too many positions")
  result.offsets = newSeq[int](domains.len + 1)
  for i, count in domains:
    result.offsets[i + 1] = result.offsets[i] + count
  result.keys = newSeq[uint64](total)
  for key in result.keys.mitems:
    key = rng.next()

proc len*(table: ZobristTable): int {.inline.} =
  max(0, table.offsets.len - 1)

proc `[]`*(table: ZobristTable; position, value: int): uint64 {.inline.} =
  ## Invalid position/value raises ValueError in checked and release builds.
  if position < 0 or position >= table.len:
    raise newException(ValueError, "Zobrist position out of range")
  let first = table.offsets[position]
  if value < 0 or value >= table.offsets[position + 1] - first:
    raise newException(ValueError, "Zobrist value out of range")
  table.keys[first + value]

proc hashState*(table: ZobristTable; values: openArray[int]): uint64 =
  ## O(number of positions). A collision is possible; compare full states
  ## when incorrect merging is unacceptable. This is not a multiset hash.
  if values.len != table.len:
    raise newException(ValueError, "Zobrist state length mismatch")
  for i, value in values:
    result = result xor table[i, value]

proc updateHash*(table: ZobristTable; hash: var uint64;
                 position, oldValue, newValue: int) {.inline.} =
  ## O(1), no RNG draw or state copy. Swapping old/new undoes this update.
  ## Both keys are checked before mutation, including oldValue == newValue.
  let oldKey = table[position, oldValue]
  let newKey = table[position, newValue]
  hash = hash xor oldKey xor newKey
