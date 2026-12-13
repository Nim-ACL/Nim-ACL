import atcoder/extra/structure/sorted_set_map
import atcoder/extra/structure/binary_tree_utils as rawTree

proc descending(a,b: int): bool = a>b
when defined(reviewSetShape):
  var tree = initSortedSet[int](countable=true,comp=descending)
  var independent = initSortedSet[int](countable=true,comp=descending)
  doAssert rawTree.insert(tree,2).key==2
  doAssert rawTree.insert(tree,2).key==2
  doAssert rawTree.incl(tree,5).key==5
  discard rawTree.incl(tree,-1)
  doAssert tree.len==3 and independent.len==0
  doAssert tree{0}.key==5 and tree{1}.key==2 and tree{2}.key== -1
  discard rawTree.erase(tree,tree{1})
  discard rawTree.erase(tree,5)
  discard rawTree.excl(tree,-1)
  doAssert tree.empty

when defined(reviewMapShape):
  var tree = initSortedMap[string,int]()
  doAssert rawTree.insert(tree,("b",3)).key == ("b",3)
  doAssert rawTree.incl(tree,("a",5)).key == ("a",5)
  doAssert rawTree.insert(tree,("b",7)).key == ("b",7)
  rawTree.getAddr(tree,"c")[] = 1
  doAssert rawTree.`[]`(tree,"c")==1
  rawTree.`[]=`(tree,"c",6)
  doAssert rawTree.`[]`(tree,"c")==6
  doAssert rawTree.excl(tree,tree{0}).key == ("b",7)
  doAssert tree.len==2

when defined(reviewMultiShape):
  var setTree = initSortedMultiSet[int](countable=true)
  discard rawTree.insert(setTree,1)
  discard rawTree.insert(setTree,1)
  discard rawTree.incl(setTree,3)
  discard rawTree.insert(setTree,4)
  discard rawTree.erase(setTree,setTree{1},setTree{3})
  doAssert setTree.len==2 and setTree{0}.key==1 and setTree{1}.key==4
  discard rawTree.erase(setTree,4)
  doAssert setTree.len==1 and setTree{0}.key==1
  var tree = initSortedMultiMap[int,string](countable=true)
  discard rawTree.insert(tree,(0,"a"))
  discard rawTree.incl(tree,(0,"b"))
  discard rawTree.insert(tree,(1,"z"))
  doAssert tree.len==3 and tree{1}.key==(0,"b")
  discard rawTree.erase(tree,0)
  doAssert tree.len==1 and tree{0}.key==(1,"z")
