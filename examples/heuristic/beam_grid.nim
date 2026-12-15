## A small, deterministic multi-layer beam search with parent-index recovery.
## This is an example, not a universal grid solver or an AHC score benchmark.
##
## Starting at (0, 0), move only right/down to the bottom-right cell. Maximize
## the sum of visited weights. A narrow beam may discard the optimal path.
## State keys are exact (row, col): at a fixed depth, future legal moves and
## future rewards depend only on this coordinate, so keeping the best score
## per coordinate is valid for this particular problem.

import std/algorithm
import atcoder/extra/heuristic/beam_search

type
  Position = tuple[row, col: int]
  Node = object
    row: int
    col: int
    score: int
    parent: int
    move: char

proc solveGrid(grid: seq[seq[int]]; width: int):
    tuple[score: int, moves: string] =
  if grid.len == 0 or grid[0].len == 0:
    raise newException(ValueError, "grid must be nonempty")
  if width <= 0:
    raise newException(ValueError, "example requires positive beam width")
  let rows = grid.len
  let cols = grid[0].len
  for row in grid:
    if row.len != cols:
      raise newException(ValueError, "grid must be rectangular")

  # Arena entries contain values and an integer parent index, not a full
  # copied path. The caller explicitly chooses how long to retain this arena.
  var arena = @[Node(row: 0, col: 0, score: grid[0][0],
                     parent: -1, move: '\0')]
  var beam = @[0]

  for depth in 1 ..< rows + cols - 1:
    var candidates: seq[int] = @[]
    for parentId in beam:
      # Value copy before arena.add avoids holding a reference across growth.
      let parent = arena[parentId]
      if parent.col + 1 < cols:
        let nextCol = parent.col + 1
        arena.add(Node(row: parent.row, col: nextCol,
                       score: parent.score + grid[parent.row][nextCol],
                       parent: parentId, move: 'R'))
        candidates.add(arena.high)
      if parent.row + 1 < rows:
        let nextRow = parent.row + 1
        arena.add(Node(row: nextRow, col: parent.col,
                       score: parent.score + grid[nextRow][parent.col],
                       parent: parentId, move: 'D'))
        candidates.add(arena.high)

    # The arena is not mutated while these callbacks are running.
    # A different depth-dependent ranking can be passed here if desired.
    beam = selectBeamUnique(candidates, width,
      proc(nodeId: int): Position =
        (row: arena[nodeId].row, col: arena[nodeId].col),
      proc(a, b: int): bool =
        arena[a].score > arena[b].score)

    if beam.len == 0:
      raise newException(ValueError, "no complete path remains")

  let bestId = beam[0]
  result.score = arena[bestId].score
  var reversedMoves: seq[char] = @[]
  var nodeId = bestId
  while arena[nodeId].parent >= 0:
    reversedMoves.add(arena[nodeId].move)
    nodeId = arena[nodeId].parent
  reversedMoves.reverse()
  result.moves = newStringOfCap(reversedMoves.len)
  for move in reversedMoves:
    result.moves.add(move)

when isMainModule:
  let grid = @[
    @[1, 2, 3],
    @[4, 9, 2],
    @[1, 1, 5]
  ]
  let answer = solveGrid(grid, width = 4)
  doAssert answer.score == 21
  doAssert answer.moves == "DRRD"
  echo "score = ", answer.score
  echo "moves = ", answer.moves
