import atcoder/extra/math/matrix
type Mat = DynamicMatrixType(int)
let rows: seq[seq[int]] = @[]
let a = Mat.init(rows)
doAssert a.height == 0 and a.width == 0
let noColumns = Mat.init(@[newSeq[int](), newSeq[int]()])
doAssert noColumns.height == 2 and noColumns.width == 0
let v: seq[int] = @[]
doAssert a.pow(2,v).len == 0
