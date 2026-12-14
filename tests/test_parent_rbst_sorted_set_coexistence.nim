import atcoder/extra/structure/randomized_binary_search_tree_with_parent
import atcoder/extra/structure/sorted_set_map

var values = initSortedSet[int](countable = true)
doAssert values.len == 0 and values.empty
var oracle: seq[int]
for value in [4, 4, 1, 7]:
  values.insert(value)
  if value notin oracle:
    oracle.add(value)
  doAssert values.len == oracle.len and not values.empty
values.init()
doAssert values.len == 0 and values.empty
values.insert(9)
doAssert values.len == 1 and not values.empty
