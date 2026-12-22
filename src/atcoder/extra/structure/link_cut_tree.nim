when not declared ATCODER_LINK_CUT_TREE_HPP:
  const ATCODER_LINK_CUT_TREE_HPP* = 1
  import atcoder/extra/structure/splay_tree

  type LinkCutTree*[ST:SplayTreeType] = object
    splay_tree*:ST
  template leaf[ST:LinkCutTree](self:ST):auto = self.splay_tree.leaf

  proc expose*[ST](self:LinkCutTree[ST], t:ST.Node):auto {.discardable.} =
    var
      rp:ST.Node = self.leaf
      cur = t
    while cur != nil:
      self.splay_tree.splay(cur)
      cur.r = rp
      self.splay_tree.update(cur)
      rp = cur
      cur = cur.p
    self.splay_tree.splay(t)
    return rp

  proc link*[ST](self:LinkCutTree[ST], child, parent:ST.Node) =
    self.expose(child)
    self.expose(parent)
    child.p = parent
    parent.r = child
    self.splay_tree.update(parent)
  
  proc cut*[ST](self:LinkCutTree[ST], child:ST.Node) =
    self.expose(child)
    let parent = child.l
    doAssert parent != self.leaf
    child.l = self.leaf
    parent.p = nil
    self.splay_tree.update(child)
  
  proc evert*[ST](self:LinkCutTree[ST], t:ST.Node) =
    self.expose(t)
    self.splay_tree.toggle(t)
    self.splay_tree.push(t)
  
  proc get_kth*[ST](self:LinkCutTree[ST], x:ST.Node, k:int):ST.Node =
    ## Counts ancestors from x, with x at index zero.
    self.expose(x)
    if k < 0 or k >= x.cnt: return nil
    var cur = x
    var rank = k
    while cur != self.leaf:
      self.splay_tree.push(cur)
      let rightCount = cur.r.cnt
      if rank < rightCount:
        cur = cur.r
      elif rank == rightCount:
        self.splay_tree.splay(cur)
        return cur
      else:
        rank -= rightCount + 1
        cur = cur.l
    return nil

  proc get_root*[ST](self:LinkCutTree[ST], x:ST.Node):ST.Node =
    self.expose(x)
    var cur = x
    while true:
      self.splay_tree.push(cur)
      if cur.l == self.leaf: break
      cur = cur.l
    self.splay_tree.splay(cur)
    return cur

  proc lca*[ST](self:LinkCutTree[ST], u, v:ST.Node):ST.Node =
    ## Returns nil if u and v belong to different represented trees.
    let uRoot = self.get_root(u)
    let vRoot = self.get_root(v)
    if uRoot != vRoot: return nil
    self.expose(u)
    return self.expose(v)

  proc initLinkCutTree*[T](f:static[proc(a, b:T):T], s:static[proc(a:T):T], M1:T):auto =
    var st = initReversibleSplayTree(f, s, M1)
    return LinkCutTree[st.type](splay_tree:st)
  proc initLinkCutTree*[T](f:static[proc(a, b:T):T], M1:T):auto =
    proc s(a:T):T = a
    return initLinkCutTree[T](f, s, M1)

  proc alloc*[ST](self:var LinkCutTree[ST], x:ST.D):ST.Node =
    return initNode(self.splay_tree, x)
