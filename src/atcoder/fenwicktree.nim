when not declared ATCODER_FENWICKTREE_HPP:
  const ATCODER_FENWICKTREE_HPP* = 1

  import std/sequtils
  import atcoder/internal_type_traits
  import atcoder/rangeutils
  import atcoder/extra/debug/fenwick_trace

  # Reference: https://en.wikipedia.org/wiki/Fenwick_tree
  type FenwickTree*[T, U] = object
    len*:int
    data*:seq[U]

  proc init*(self:typedesc[FenwickTree], n:int):auto =
    return self(len:n, data:newSeqWith(n, self.U(0)))
  proc init*(self:var FenwickTree, n:int) =
    if n < 0:
      raise newException(RangeDefect, "Fenwick tree length must be nonnegative")
    if self.data.len < n: self.data.setLen(n)
    let zero = self.U(0)
    for i in 0 ..< n:
      self.data[i] = zero
    self.len = n

  template FenwickTreeType*(T:typedesc):typedesc[FenwickTree] =
    type U = to_unsigned(T)
    typedesc[FenwickTree[T, U]]
  template getType*(FT:typedesc[FenwickTree], T:typedesc):typedesc[FenwickTree] =
    FenwickTreeType(T)
  proc initFenwickTree*[T](n:int):auto = FenwickTreeType(T).init(n)

  proc add*[FT:FenwickTree](self: var FT, p:IndexType, x:FT.T) =
    fenwickFileOperation(self,"add")
    var p = self^^p
    assert p in 0..<self.len
    p.inc
    while p <= self.len:
      fenwickStep("fenwick/add","cell[" & $p & "]",self.data[p - 1]):
        self.data[p - 1] += FT.U(x)
      p += p and -p
  proc sum[FT:FenwickTree](self: FT, r:int):auto =
    result = FT.U(0)
    fenwickObserve("fenwick/prefix","prefix[" & $r & "]","","")
    var r = r
    while r > 0:
      fenwickRead(r,self.data[r - 1])
      fenwickStep("fenwick/visit","prefixAccumulator[" & $r & "]",result):
        result += self.data[r - 1]
      r -= r and -r
  proc sum*[FT:FenwickTree](self: FT, p:RangeType):FT.T =
    fenwickFileOperation(self,"sum")
    let (l, r) = self.halfOpenEndpoints(p)
    assert 0 <= l and l <= r and r <= self.len
    result = cast[FT.T](self.sum(r) - self.sum(l))
    fenwickRangeResult(l,r,result)
  proc `[]`*[FT:FenwickTree](self: FT, p:RangeType):FT.T = self.sum(p)
