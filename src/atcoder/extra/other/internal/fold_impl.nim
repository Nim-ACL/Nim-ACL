when not declared ATCODER_INTERNAL_FOLD_IMPL_HPP:
  const ATCODER_INTERNAL_FOLD_IMPL_HPP* = 1
  proc foldWithOperation*[T](v: openArray[T], f: proc(a, b: T): T): T =
    if v.len == 0: return # 何もないものの積問題
    var v = @v
    while v.len >= 2:
      var i = 0
      for j in countup(0, v.len - 1, 2):
        v[i] =
          if j + 1 < v.len:
            f(v[j], v[j + 1])
          else:
            v[j]
        i.inc
      v.setLen(i)
    return v[0]
