import atcoder/extra/structure/sorted_set_map
import std/[algorithm, random]

var rng = initRand(106)
var setUnderTest = initSortedSet[int](countable = true)
var separate = initSortedSet[int](countable = true)
separate.insert(512)
var oracle: seq[int]
for step in 0 ..< 240:
  if step mod 17 == 0:
    setUnderTest.init()
    oracle.setLen(0)
  else:
    let key = rng.rand(63)
    setUnderTest.insert(key)
    if key notin oracle:
      oracle.add(key)
      oracle.sort()
  doAssert setUnderTest.len == oracle.len
  doAssert setUnderTest.empty == (oracle.len == 0)
  var snapshot: seq[int]
  for key in setUnderTest: snapshot.add(key)
  doAssert snapshot == oracle
  doAssert separate.len == 1 and separate.contains(512)
