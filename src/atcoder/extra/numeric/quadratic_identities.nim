when not declared ATCODER_QUADRATIC_IDENTITIES_HPP:
  const ATCODER_QUADRATIC_IDENTITIES_HPP* = 1

  import atcoder/extra/math/quadratic_field
  proc zero*[Q: QF](_: typedesc[Q]): Q =
    mixin zero
    Q.init(zero(Q.T), zero(Q.T))
  proc one*[Q: QF](_: typedesc[Q]): Q =
    mixin zero, one
    Q.init(one(Q.T), zero(Q.T))
