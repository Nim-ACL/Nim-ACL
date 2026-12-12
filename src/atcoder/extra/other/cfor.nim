when not declared ATCODER_CFOR_HPP:
  import std/macros
  const ATCODER_CFOR_HPP* = 1
  macro For*(preLoop, condition, postLoop, body:untyped):untyped =
    var
      preLoop = if preLoop.repr == "()": newTree(nnkDiscardStmt, newEmptyNode()) else: preLoop
      condition = if condition.repr == "()": newLit(true) else: condition
      postLoop = if postLoop.repr == "()": newTree(nnkDiscardStmt, newEmptyNode()) else: postLoop
    quote do:
      `preLoop`
      var start_cfor {.gensym.} = true
      while true:
        if start_cfor:
          start_cfor = false
        else:
          `postLoop`
        if not `condition`:
          break
        `body`
  template cfor*(preLoop, condition, postLoop, body:untyped):untyped =
    For(preLoop, condition, postLoop, body)
