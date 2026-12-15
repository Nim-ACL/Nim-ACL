import std/[random, tables]
import atcoder/extra/heuristic/zobrist

type State = array[4,int]
var rng = initRand(73)
let keys = initZobristTable([4,4,4,4],rng)
var state: State = [0,1,2,3]
var fingerprint = keys.hashState(state)

proc change(position, next: int) =
  keys.updateHash(fingerprint,position,state[position],next)
  state[position] = next

let original = state
let originalHash = fingerprint
change(0,1)
change(1,0)
doAssert fingerprint == keys.hashState(state)
change(1,1)
change(0,0)
doAssert state == original and fingerprint == originalHash

# Equal fingerprints select a bucket. Full equality decides membership.
var seen = initTable[uint64,seq[State]]()
proc remember(id: uint64; value: State): bool =
  let previous = seen.getOrDefault(id)
  if value in previous: return false
  seen.mgetOrPut(id,@[]).add(value)
  true
doAssert remember(fingerprint,state)
doAssert not remember(fingerprint,state)
# Exercise the collision path using a deliberate common bucket.
doAssert remember(fingerprint,[1,0,2,3])
echo "rollback and collision bucket OK"
