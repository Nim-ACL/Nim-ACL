import atcoder/extra/math/modint_asm

when defined(arm) or defined(arm64):
  for value in [low(int), -36, -17, -1, 0, 18, high(int)]:
    let expected = ((value mod 17)+17) mod 17
    doAssert fastMod(value, 17'u32)==uint32(expected)
