import atcoder/extra/other/fold_operators

type Matrix = array[2, array[2, int]]
proc `*`(a, b: Matrix): Matrix =
  for i in 0 ..< 2:
    for j in 0 ..< 2:
      for k in 0 ..< 2:
        result[i][j] += a[i][k] * b[k][j]
proc one(_: typedesc[Matrix]): Matrix = [[1, 0], [0, 1]]
let a: Matrix = [[1, 1], [0, 1]]
let b: Matrix = [[1, 0], [1, 1]]
let polys = @[a, b, b, a, b]
let expected = ((((a * b) * b) * a) * b)
doAssert a * b != b * a
doAssert polys.allProd() == expected
doAssert foldAssociative(polys, `*`) == expected
doAssert polys == @[a, b, b, a, b]
doAssert allProd(newSeq[Matrix]()) == one(Matrix)

let values = @[2, 3, 5]
doAssert values.allProd() == 30
doAssert allProd(values) == 30
doAssert values.allSum() == 10
doAssert allSum(values) == 10
doAssert allSum([2, 3, 5]) == 10
doAssert foldAssociative(values, `+`) == 10
doAssert allProd(newSeq[int]()) == 1
doAssert foldAssociative(newSeq[int](), `+`, 0) == 0
let strings = @["A", "B", "C", "D", "E"]
doAssert strings.foldAssociative(`&`) == "ABCDE"
doAssert foldAssociative(newSeq[string](), `&`, "") == ""

type Affine = tuple[scale, offset: int]
proc compose(a, b: Affine): Affine =
  (a.scale * b.scale, a.scale * b.offset + a.offset)
let transforms: seq[Affine] = @[(2, 1), (3, 4), (5, 6)]
doAssert foldAssociative(transforms, compose) == (30, 45)
doAssert foldAssociative(newSeq[Affine](), compose, (1, 0)) == (1, 0)

type Token = distinct int
proc `*`(a, b: Token): Token = Token(int(a) * int(b))
doAssert int(allProd(newSeq[Token](), Token(1))) == 1
doAssert int(allProd(@[Token(2), Token(3)])) == 6
var rejected = false
try:
  discard allProd(newSeq[Token]())
except ValueError:
  rejected = true
doAssert rejected

var calls = 0
proc counted(a, b: int): int =
  inc calls
  a + b
doAssert foldAssociative(@[2], counted) == 2
doAssert calls == 0
doAssert foldAssociative(values, counted) == 10
doAssert calls == 2
var factoryCalls = 0
proc makeOperation(): proc(a, b: int): int =
  inc factoryCalls
  result = proc(a, b: int): int = a + b
doAssert foldAssociative(@[1, 2, 3], makeOperation()) == 6
doAssert factoryCalls == 1
type Box = ref object
  content: string
proc join(a,b: Box): Box = Box(content: a.content & b.content)
let boxes = @[Box(content: "A"), Box(content: "B"), Box(content: "C")]
doAssert boxes.foldAssociative(join).content == "ABC" and boxes[0].content == "A"
proc sumInside[T](v: openArray[T]): T = v.allSum()
doAssert sumInside([2, 3, 5]) == 10
echo "fold API passed"
