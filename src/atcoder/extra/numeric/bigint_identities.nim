when not declared ATCODER_BIGINT_IDENTITIES_HPP:
  const ATCODER_BIGINT_IDENTITIES_HPP* = 1
  import atcoder/extra/math/bigint

  type IdentityBigInt = typeof(initbigint(0))

  proc zero*(_: typedesc[IdentityBigInt]): IdentityBigInt =
    initbigint(0)

  proc one*(_: typedesc[IdentityBigInt]): IdentityBigInt =
    initbigint(1)
