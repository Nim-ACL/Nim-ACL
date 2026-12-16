when not declared ATCODER_RATIONAL_IDENTITIES_HPP:
  const ATCODER_RATIONAL_IDENTITIES_HPP* = 1
  import atcoder/extra/math/internal_rationals

  proc zero*[T: SomeInteger](_: typedesc[Rational[T]]): Rational[T] =
    initRational(T(0), T(1))

  proc one*[T: SomeInteger](_: typedesc[Rational[T]]): Rational[T] =
    initRational(T(1), T(1))
