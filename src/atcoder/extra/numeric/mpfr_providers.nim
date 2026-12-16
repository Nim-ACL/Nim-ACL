when not declared ATCODER_MPFR_PROVIDERS_HPP:
  const ATCODER_MPFR_PROVIDERS_HPP* = 1

  import atcoder/extra/other/decimal_mpfr
  proc zero*(_: typedesc[mpfr]): mpfr = 0.itom
  proc one*(_: typedesc[mpfr]): mpfr = 1.itom
  proc pi*(_: typedesc[mpfr]): mpfr = decimal_mpfr.pi()
