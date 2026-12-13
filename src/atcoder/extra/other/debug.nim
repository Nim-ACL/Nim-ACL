when not declared ATCODER_EXTRA_OTHER_DEBUG_HPP:
  const ATCODER_EXTRA_OTHER_DEBUG_HPP* = 1
  import macros, terminal, strutils
  import atcoder/extra/other/inf

  macro debugImpl*(n:varargs[untyped]): untyped =
    result = newStmtList()
    var render = newCall(bindSym"styledWriteLine", bindSym"stderr", bindSym"fgYellow")
    for i, value in n:
      if i != 0: render.add newLit(" ")
      if value.kind == nnkStrLit:
        render.add value
      else:
        let name = value.repr.replace("\n", "").replace("  ", " ")
        render.add newLit(name & " = ")
        let once = genSym(nskLet, "debugValue")
        result.add newLetStmt(once, value)
        render.add newCall(bindSym"infRepr", once)
    result.add render
  template debug*(n: varargs[untyped]): untyped =
    const EVAL =
      when declared DEBUG: DEBUG
      else: false
    when EVAL:
      debugImpl(n)
