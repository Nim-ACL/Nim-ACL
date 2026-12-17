when not declared ATCODER_POLYNOMIAL_HPP:
  const ATCODER_POLYNOMIAL_HPP* = 1

  #import atcoder/extra/math/combination
  import std/sequtils
  
  type poly*[T] = seq[T]
  
  proc `+=`*[T](a:var poly[T], b:poly[T]) =
    while a.len < b.len: a.add T(0)
    for i in 0..<b.len:a[i] += b[i]

  proc `+`*[T](a, b:poly[T]):poly[T] =
    result = a
    result += b

  proc `-=`*[T](a:var poly[T], b:poly[T]) =
    while a.len < b.len: a.add T(0)
    for i in 0..<b.len:a[i] -= b[i]

  proc `-`*[T](a, b:poly[T]):poly[T] =
    result = a
    result -= b

  proc `*`*[T](a, b:poly[T]):poly[T] =
    result = newSeqWith(a.len + b.len - 1, T(0))
    for i in 0..<a.len:
      for j in 0..<b.len:
        result[i + j] += a[i] * b[j]
  
  proc `*`*[T](a:poly[T], d:T):poly[T] =
    result = a
    for a in result.mitems: a *= d
  
  proc eval*[T](p:poly[T], x:T):T =
    ## Evaluate in decreasing degree order by Horner's method.
    ## For empty input, provide zero(T) or permit construction from 0.
    mixin zero, `*`, `+`, `*=`, `+=`
    when compiles((block:
      var accumulator: T = T(0)
      accumulator *= x
      accumulator += p[0])):
      result = T(0)
      for i in countdown(p.high, 0):
        result *= x
        result += p[i]
    else:
      if p.len == 0:
        when compiles((block:
          let identity: T = zero(T)
          identity)):
          return zero(T)
        elif compiles(T(0)):
          return T(0)
        else:
          raise newException(ValueError, "empty polynomial requires zero(T) or T(0)")

      result = p[^1]
      for i in countdown(p.high - 1, 0):
        when compiles((block:
          let next: T = p[0] * x + p[0]
          next)):
          result = result * x + p[i]
        else:
          result *= x
          result += p[i]

  proc integral*[T](p:poly[T]):poly[T] =
    result = newSeq[T](p.len + 1)
    for i in 0..<p.len:
      result[i + 1] = p[i] / (i + 1)
