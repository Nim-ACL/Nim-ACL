import std/hashes
import atcoder/extra/heuristic/beam_search

type
  Board = array[3, int]
  BoardKey = object
    board: Board
  ArenaNode = object
    parent, position, value, score: int

# Every key is deliberately placed in the same hash bucket.
proc hash(key: BoardKey): Hash = Hash(0)
proc `==`(x,y: BoardKey): bool =
  x.board == y.board

var arena = @[
  ArenaNode(parent: -1, position: -1, value: -1, score: 10),
  ArenaNode(parent: 0, position: 0, value: 1, score: 8),
  ArenaNode(parent: 0, position: 1, value: 1, score: 8),
  ArenaNode(parent: 1, position: 1, value: 1, score: 6),
  ArenaNode(parent: 2, position: 0, value: 1, score: 6),
  ArenaNode(parent: 1, position: 2, value: 2, score: 6),
]

proc restore(id: int): Board =
  var path: seq[int]
  var cursor = id
  while arena[cursor].parent >= 0:
    path.add cursor
    cursor = arena[cursor].parent
  for i in countdown(path.high,0):
    let node = arena[path[i]]
    result[node.position] = node.value

proc better(a,b:int):bool = arena[a].score < arena[b].score
proc key(id:int):BoardKey =
  let board = restore(id)
  BoardKey(board: board)

let selected = selectBeamUnique([3,4,5],2,key,better)
doAssert selected == @[3,5]
doAssert restore(selected[0])==[1,1,0]
doAssert restore(selected[1])==[1,0,2]

let states = [restore(3),restore(4),restore(5)]
let copied = selectBeamUnique(states,2,
  proc(x:Board):Board = x,
  proc(x,y:Board):bool = false)
doAssert copied == @[restore(3),restore(5)]
