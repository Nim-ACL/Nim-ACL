when not declared ATCODER_PRIMITIVE_PI_HPP:
  const ATCODER_PRIMITIVE_PI_HPP* = 1

  import std/math
  func pi*[T: SomeFloat](_: typedesc[T]): T {.inline.} = T(PI)
