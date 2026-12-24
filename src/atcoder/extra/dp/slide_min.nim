when not declared ATCODER_SLIDEMIN_HPP:
  const ATCODER_SLIDEMIN_HPP* = 1

  proc slideExtremum[T](v: seq[T], k: int,
                       cut_first, maximum: static[bool]): seq[T] =
    assert k > 0
    when cut_first:
      if v.len < k: return
      result = newSeqOfCap[T](v.len - k + 1)
    else:
      result = newSeqOfCap[T](v.len)

    var
      deq = newSeqUninitialized[int](v.len)
      head = 0
      tail = 0
    for i in 0..<v.len:
      while head < tail:
        when maximum:
          if not (v[deq[tail - 1]] <= v[i]): break
        else:
          if not (v[deq[tail - 1]] >= v[i]): break
        tail.dec
      deq[tail] = i
      tail.inc
      when cut_first:
        if i >= k - 1: result.add(v[deq[head]])
      else:
        result.add(v[deq[head]])
      if deq[head] == i - k + 1: head.inc

  proc slideMin*[T](v: seq[T], k: int,
                    cut_first: static[bool] = true): seq[T] =
    slideExtremum(v, k, cut_first, false)

  proc slideMax*[T](v: seq[T], k: int,
                    cut_first: static[bool] = true): seq[T] =
    slideExtremum(v, k, cut_first, true)
