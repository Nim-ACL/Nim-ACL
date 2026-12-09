when not declared ATCODER_CLOSEST_PAIR_HPP:
  const ATCODER_CLOSEST_PAIR_HPP* = 1
  import std/algorithm
  import atcoder/extra/other/internal_complex
  import atcoder/extra/geometry/geometry_template

  proc inplace_merge*[T](v: var seq[T], left, mid, right: int, cmp:proc(a,b:T):bool) =
    let
      v1 = v[left..<mid]
      v2 = v[mid..<right]
    var
      vi = left
      i, j = 0
    while vi < right:
      var is_v1: bool
      if i == v1.len: is_v1 = false
      elif j == v2.len: is_v1 = true
      else:
        if cmp(v2[j], v1[i]): is_v1 = false
        else: is_v1 = true
      if is_v1: v[vi] = v1[i];vi.inc;i.inc
      else: v[vi] = v2[j];vi.inc;j.inc
  
  # http://judge.u-aizu.ac.jp/onlinejudge/description.jsp?id=CGL_5_A
  proc closest_pair*[Real](ps: seq[Point[Real]]):Real =
    assert ps.len >= 2
    var ps = ps
    ps.sort() do (x, y:Point[Real]) -> int:
      let byX = cmp(x.re, y.re)
      if byX != 0: byX else: cmp(x.im, y.im)
  
    proc compare_y(a, b:Point[Real]):bool =
      return a.im < b.im
  
    var beet = newSeq[Point[Real]](ps.len)
  
    proc rec(left, right:int):Real =
      let count = right - left
      if count <= 3:
        # Every recursive call has at least two points. Return an actual
        # pair distance and leave this slice sorted by y for the merge.
        result = abs(ps[left] - ps[left + 1])
        if count == 3:
          result = min(result, abs(ps[left] - ps[left + 2]))
          result = min(result, abs(ps[left + 1] - ps[left + 2]))
        for i in left + 1 ..< right:
          var j = i
          while j > left and compare_y(ps[j], ps[j - 1]):
            swap(ps[j], ps[j - 1])
            dec j
        return
      let mid = left + (count shr 1)
      let x = ps[mid].re
      result = min(rec(left, mid), rec(mid, right))
      ps.inplace_merge(left, mid, right, compare_y)
      var p = 0;
      for i in left..<right:
        if abs(ps[i].re - x) >= result: continue
        for j in 0..<p:
          let luz = ps[i] - beet[p - j - 1]
          if luz.im >= result: break
          result = min(result, abs(luz))
        beet[p] = ps[i];
        p += 1
    return rec(0, ps.len)
  # }}}
