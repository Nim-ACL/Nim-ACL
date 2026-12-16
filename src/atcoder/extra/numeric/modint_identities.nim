when not declared ATCODER_MODINT_IDENTITIES_HPP:
  const ATCODER_MODINT_IDENTITIES_HPP* = 1

  import atcoder/modint
  proc zero*[T: ModInt](_: typedesc[T]): T {.inline.} = T.init(0)
  proc one*[T: ModInt](_: typedesc[T]): T {.inline.} = T.unit()
