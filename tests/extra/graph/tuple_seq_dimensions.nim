import atcoder/extra/graph/dijkstra_multi_dimensional

let dimensions = (rows: 2, columns: 3)
var calls = 0
proc nextCell(): int =
  inc calls
  result = calls

var cells = TupleSeq(dimensions, nextCell())
doAssert cells == @[@[1, 2, 3], @[4, 5, 6]]
cells[0][1] = -4
doAssert cells[1] == @[4, 5, 6]
doAssert calls == 6

let empty = TupleSeq((2, 0), nextCell())
doAssert empty == @[newSeq[int](), newSeq[int]()]
doAssert calls == 6

proc fromDimensions[T: tuple](shape: T): auto =
  TupleSeq(shape, 9)

let singleton = (1,)
doAssert fromDimensions(singleton) == @[9]
let rankThree = (2, 1, 1)
doAssert fromDimensions(rankThree) == @[@[@[9]], @[@[9]]]
