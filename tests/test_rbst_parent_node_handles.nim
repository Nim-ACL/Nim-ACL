import atcoder/extra/structure/randomized_binary_search_tree_with_parent

var tree=initRandomizedBinarySearchTree[int]()
var reference:seq[int]
var state=0xa1324917'u32
proc stream():uint32 =
  state=state xor (state shl 13)
  state=state xor (state shr 17)
  state=state xor (state shl 5)
  state
proc nodeAt(root:typeof(tree.root); k:int):typeof(tree.root) =
  if k<root.l.cnt: return nodeAt(root.l,k)
  if k==root.l.cnt: return root
  nodeAt(root.r,k-root.l.cnt-1)

for operation in 0..<256:
  # Use positional APIs only for construction. Node operations receive
  # an actual handle selected by the sequence's rank.
  let value = int(stream() mod 997)
  if reference.len<=1 or stream() mod 3==0:
    tree.insert_index(0,value)
    reference.insert(value,0)
  else:
    let k = int(stream() mod uint32(reference.len))
    let node=nodeAt(tree.root,k)
    doAssert node.key==reference[k]
    case operation mod 3
    of 0:
      tree.insert(node,value)
      reference.insert(value,k)
    of 1:
      tree.erase(node)
      reference.delete(k)
    else:
      let (l,r)=tree.split(tree.root,node)
      doAssert tree.to_vec(l)==reference[0..<k]
      doAssert tree.to_vec(r)==reference[k..^1]
      tree.root=tree.merge(l,r)
  doAssert tree.len==reference.len
  doAssert tree.to_vec(tree.root)==reference
  doAssert tree.check_tree()==reference.len
