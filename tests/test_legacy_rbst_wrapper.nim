import std/algorithm
import atcoder/extra/structure/set_map_by_randomized_binary_search_tree
var bag = initSortedMultiSet[int]()
var other = initSortedMultiSet[int]()
var reference: seq[int]
doAssert bag.empty and bag.Begin == bag.End
doAssert not bag.contains(0)
for step in 0..<160:
  let key = ((step * 37) mod 19)-9
  if step mod 3 == 0:
    bag.erase(key)
    let idx = reference.find(key)
    if idx >= 0: reference.delete(idx)
  else:
    bag.insert(key)
    reference.add key
    reference.sort()
  doAssert other.empty and other.Begin == other.End
  doAssert bag.len == reference.len
  for probe in -10..10:
    let lo = reference.lowerBound(probe)
    let hi = reference.upperBound(probe)
    doAssert bag.lower_bound_index(probe) == lo and bag.upper_bound_index(probe) == hi
    doAssert bag.count(probe) == hi-lo
    doAssert bag.contains(probe) == (lo<hi)
    doAssert bag.find(probe) == (if lo<hi: lo else: -1)
    let left=bag.lower_bound(probe)
    let right=bag.upper_bound(probe)
    if lo == reference.len: doAssert left == bag.End
    else: doAssert left.key == reference[lo]
    if hi == reference.len: doAssert right == bag.End
    else: doAssert right.key == reference[hi]
  for i, expected in reference: doAssert bag{i} == expected
  bag.check_tree()
doAssert bag.Begin.key == reference[0]
doAssert (*bag.Begin) == reference[0]
doAssert bag.getKey(bag.Begin) == reference[0]
let snapshot = bag
doAssert snapshot.End == bag.End and snapshot.rbst.root == bag.rbst.root
doAssert other.End != bag.End and other.rbst.leaf != bag.rbst.leaf

for value in reference: bag.erase(value)
doAssert bag.empty and bag.Begin == bag.End
var wrapperSet = initSortedSet[int]()
for k in [0,-1,0,2]: wrapperSet.insert(k)
doAssert wrapperSet.len == 3 and wrapperSet{1} == 0
doAssert $wrapperSet == "{-1, 0, 2}"
let victim = wrapperSet.lower_bound(0)
wrapperSet.erase(victim)
wrapperSet.erase(wrapperSet.End)
doAssert $wrapperSet == "{-1, 2}"
wrapperSet = initSortedSet[int]()
doAssert wrapperSet.empty and $wrapperSet == "{}"
var map = initSortedMap[int,string]()
map[0] = "a"
map.insert((0,"b"))
doAssert map[0] == "b" and map[3] == "" and map.len == 2
var multiMap = initSortedMultiMap[int,string]()
multiMap.insert((0,"a"))
multiMap.insert((0,"b"))
doAssert multiMap.count(0) == 2 and multiMap{0} == (0,"a") and multiMap{1} == (0,"b")
