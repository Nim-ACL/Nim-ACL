when not declared ATCODER_EXTRA_MATH_MODINT_LITERALS_HPP:
  const ATCODER_EXTRA_MATH_MODINT_LITERALS_HPP* = 1
  import atcoder/modint
  export modint

  func decimalResidue(text: string, modulus: uint32): uint32 =
    var sign = false
    var start = 0
    if text.len > 0 and text[0] in {'+', '-'}:
      sign = text[0] == '-'
      start = 1
    var seenDigit = false
    var r = 0'u64
    for i in start..<text.len:
      let ch = text[i]
      if ch == '_': continue
      if ch notin {'0'..'9'}: raise newException(ValueError, "expected a decimal modint literal")
      seenDigit = true
      r = (10*r + uint64(ord(ch)-ord('0'))) mod uint64(modulus)
    if not seenDigit: raise newException(ValueError, "empty decimal modint literal")
    if sign and r != 0: r = uint64(modulus)-r
    uint32(r)

  template useModint*(T: typedesc[ModInt]) =
    ## Installs explicit conversion syntax in the caller's scope.
    bind init, raw, umod, decimalResidue, StaticModInt
    proc `%`(value: SomeInteger): T {.inject, inline.} =
      T.init(value)
    template `'m`(literal: static[string]): T {.inject.} =
      when T is StaticModInt:
        const value = T.raw(decimalResidue(literal,T.umod))
        value
      else:
        T.raw(decimalResidue(literal,T.umod))
