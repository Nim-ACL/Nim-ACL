# Compare state storage for a deterministic beam on a weighted binary path.
# An edge adds cost when adjacent bits differ. Each layer appends one bit.
import std/[os, random, strutils, monotimes, times]
import atcoder/extra/heuristic/[beam_search, zobrist]

const Capacity {.intdefine.} = 768
type
  Mode = enum fullCopy, survivors, replay, deltaUndo
  Snapshot = array[Capacity, uint8]
  Node = object
    parent: int
    bit: uint8
  Candidate = object
    parent, node, cost: int
    bit: uint8
    fingerprint: uint64
  Problem = object
    wanted: seq[uint8]
    weight, edge: seq[int]
  Outcome = object
    cost, expanded, fullCopies, replayed, payloadPeak, depthReached, survivorsLast, survivorsPeak: int
    answer: Snapshot

proc better(a,b: Candidate): bool = a.cost < b.cost

proc nodePath(arena: openArray[Node], node, depth: int, outState: var Snapshot): int =
  var id = node
  for i in countdown(depth-1,0):
    outState[i] = arena[id].bit
    id = arena[id].parent
  doAssert id == 0
  depth

proc charge(p: Problem, depth: int, previous, bit: uint8): int =
  if bit != p.wanted[depth]: result += p.weight[depth]
  if depth > 0 and previous != bit: result += p.edge[depth-1]

proc solve(p: Problem, table: ZobristTable, width: int, mode: Mode, budgetNs = 0'i64): Outcome =
  let started = getMonoTime()
  var arena = @[Node(parent: -1)]
  let blank = newSeq[int](p.wanted.len)
  var layer = @[Candidate(node: 0, fingerprint: table.hashState(blank))]
  var states = newSeq[Snapshot](if mode == replay: 0 else: 1)
  var scratch: Snapshot
  for depth in 0..<p.wanted.len:
    if budgetNs > 0 and (getMonoTime()-started).inNanoseconds >= budgetNs:
      break
    var work = newSeqOfCap[Candidate](2*layer.len)
    var full = newSeqOfCap[Snapshot](if mode == fullCopy: 2*layer.len else: 0)
    for i, parent in layer:
      var previous = parent.bit
      if mode == replay:
        result.replayed += arena.nodePath(parent.node, depth, scratch)
        if depth > 0: previous = scratch[depth-1]
      for bit in 0'u8..1'u8:
        var hash = parent.fingerprint
        table.updateHash(hash, depth, 0, bit.int)
        var computed: int
        case mode
        of fullCopy:
          var cloned = states[i]
          inc result.fullCopies
          cloned[depth] = bit
          computed = p.charge(depth,previous,cloned[depth])
          full.add(move(cloned))
        of deltaUndo:
          states[i][depth] = bit
          computed = p.charge(depth,previous,states[i][depth])
          states[i][depth] = 0
        of survivors, replay:
          computed = p.charge(depth,previous,bit)
        work.add Candidate(parent: i, node: work.len, bit: bit,
                           cost: parent.cost + computed, fingerprint: hash)
    result.expanded += work.len
    var selected = selectBeam(work,width,better)
    var nextStates = newSeqOfCap[Snapshot](if mode == replay: 0 else: selected.len)
    for c in selected.mitems:
      case mode
      of fullCopy:
        nextStates.add(move(full[c.node]))
      of survivors, deltaUndo:
        var cloned = states[c.parent]
        inc result.fullCopies
        cloned[depth] = c.bit
        nextStates.add(move(cloned))
      of replay:
        arena.add(Node(parent: layer[c.parent].node,bit:c.bit))
        c.node = arena.high
    # Count payload slots owned by this implementation, excluding allocator
    # overhead and the common Beam sort scratch not exposed by the API.
    let payload = (states.len+full.len+nextStates.len)*sizeof(Snapshot) +
                    arena.len*sizeof(Node) + (layer.len+work.len+selected.len)*sizeof(Candidate)
    result.payloadPeak = max(result.payloadPeak,payload)
    result.depthReached = depth+1
    result.survivorsLast = selected.len
    result.survivorsPeak = max(result.survivorsPeak,selected.len)
    layer = move(selected)
    states = move(nextStates)
  let winner = layer[0]
  result.cost = winner.cost
  if mode == replay:
    result.replayed += arena.nodePath(winner.node,result.depthReached,result.answer)
  else:
    result.answer = states[0]
  if result.depthReached < p.wanted.len:
    for i in result.depthReached..<p.wanted.len:
      let prior = result.answer[max(0,i-1)]
      let chosen = uint8(ord(p.charge(i,prior,1) < p.charge(i,prior,0)))
      result.answer[i]=chosen
  var values = newSeq[int](p.wanted.len)
  var exact = 0
  for i in 0..<values.len:
    if i < result.depthReached: values[i] = result.answer[i].int
    exact += p.charge(i,result.answer[max(0,i-1)],result.answer[i])
  doAssert table.hashState(values) == winner.fingerprint
  if result.depthReached == p.wanted.len: doAssert exact == result.cost
  result.cost = exact

proc optimum(p:Problem): int =
  var cost = [p.charge(0,0,0),p.charge(0,0,1)]
  for i in 1..<p.wanted.len:
    let nextZero = min(cost[0]+p.charge(i,0,0),cost[1]+p.charge(i,1,0))
    let nextOne = min(cost[0]+p.charge(i,0,1),cost[1]+p.charge(i,1,1))
    cost = [nextZero,nextOne]
  min(cost[0],cost[1])

let depth = paramStr(1).parseInt()
let width = paramStr(2).parseInt()
let seed = paramStr(3).parseInt()
let mode = parseEnum[Mode](paramStr(4))
doAssert depth in 1..Capacity and width > 0
var rng = initRand(seed)
var p: Problem
var keys: seq[int]
for i in 0..<depth:
  p.wanted.add uint8(rng.rand(1))
  p.weight.add rng.rand(1..25)
  p.edge.add rng.rand(1..40)
  keys.add 2
let table = initZobristTable(keys,rng)
let start = getMonoTime()
let answer = p.solve(table,width,mode)
let elapsed = (getMonoTime()-start).inNanoseconds
let best = p.optimum()
doAssert answer.cost >= best
echo answer.cost, " ", best, " ", elapsed, " ", answer.expanded, " ",
     answer.fullCopies, " ", answer.replayed, " ", answer.payloadPeak, " ",
     answer.depthReached, " ", answer.survivorsLast, " ", answer.survivorsPeak
for i in 0..<depth: stdout.write(answer.answer[i])
echo ""
