import atcoder/[fenwicktree, modint]

block ReuseIntegerStorage:
  var tree = initFenwickTree[int](5)
  tree.add(4, -7)
  tree.add(0, 3)
  tree.init(2)
  doAssert tree.len == 2 and tree.sum(0 ..< 2) == 0
  tree.add(1, -2)
  doAssert tree[0 .. ^1] == -2
  tree.init(0)
  doAssert tree.len == 0 and tree.sum(0 ..< 0) == 0
  tree.init(7)
  doAssert tree.len == 7 and tree.sum(0 ..< 7) == 0
  tree.add(^1, 4)
  doAssert tree.sum(0 ..< 7) == 4
  var rejected = false
  try:
    tree.init(-1)
  except RangeDefect:
    rejected = true
  doAssert rejected and tree.len == 7 and tree.sum(0 ..< 7) == 4

block ReuseModintStorage:
  type Mint = modint998244353
  var tree = initFenwickTree[Mint](4)
  tree.add(2, Mint.init(-1))
  tree.init(2)
  doAssert tree.sum(0 ..< 2).val == 0
  tree.init(0)
  doAssert tree.sum(0 ..< 0).val == 0
  tree.init(5)
  tree.add(^1, Mint.init(31))
  doAssert tree.sum(0 .. ^1).val == 31

echo "FENWICK_REINIT_OK"
