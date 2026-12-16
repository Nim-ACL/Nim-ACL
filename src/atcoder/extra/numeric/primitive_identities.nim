when not declared ATCODER_PRIMITIVE_IDENTITIES_HPP:
  const ATCODER_PRIMITIVE_IDENTITIES_HPP* = 1

  func zero*[T: SomeInteger | SomeFloat](_: typedesc[T]): T {.inline.} = T(0)
  func one*[T: SomeInteger | SomeFloat](_: typedesc[T]): T {.inline.} = T(1)
