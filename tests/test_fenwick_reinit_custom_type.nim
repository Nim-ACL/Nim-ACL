import atcoder/fenwicktree

type Weight = distinct int
proc `+=`(a: var Weight; b: Weight) {.borrow.}
proc `-`(a, b: Weight): Weight {.borrow.}

var tree = initFenwickTree[Weight](0)
for n in [1, 7, 7, 0, 3, 1, 0, 9]:
  tree.init(n)
  doAssert tree.len == n
  var values = newSeq[int](n)
  for i in 0 ..< n:
    doAssert int(tree.sum(i ..< n)) == 0
    values[i] = i * 3 - n
    tree.add(i, Weight(values[i]))
  for left in 0 .. n:
    var expected = 0
    for right in left .. n:
      if left < right:
        expected += values[right - 1]
      doAssert int(tree[left ..< right]) == expected

echo "FENWICK_CUSTOM_REINIT_OK"
