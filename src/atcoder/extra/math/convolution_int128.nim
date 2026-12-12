when not declared ATCODER_EXTRA_CONVOLUTION128_HPP:
  const ATCODER_EXTRA_CONVOLUTION128_HPP* = 1
  #import std/math, std/sequtils, std/sugar
  import atcoder/internal_math
  #atcoder/internal_bit
  #import atcoder/element_concepts

  import atcoder/extra/numeric/int128
  import atcoder/convolution
  import atcoder/modint

  proc convolution_int128*[T:SomeInteger](a, b:seq[T]):seq[Int128] =
    ## Requires a 64-bit target and exact coefficients in the centered interval
    ## for the three-prime product 59501818244292734739283969.
    let (n, m) = (a.len, b.len)
    if n == 0 or m == 0: return newSeq[Int128]()
    const
      MOD1:uint = 754974721  # 2^24
      MOD2:uint = 167772161  # 2^25
      MOD3:uint = 469762049  # 2^26
      M2M3 = MOD2 * MOD3
      M1M3 = MOD1 * MOD3
      M1M2 = MOD1 * MOD2
      i1 = inv_gcd((MOD2 * MOD3).int, MOD1.int)[1].uint
      i2 = inv_gcd((MOD1 * MOD3).int, MOD2.int)[1].uint
      i3 = inv_gcd((MOD1 * MOD2).int, MOD3.int)[1].uint
    let
      M1M2M3 = Int128(MOD1 * MOD2) * Int128(MOD3)
    proc residues(values: seq[T]; prime: static[uint]): seq[int] =
      result = newSeq[int](values.len)
      for i, value in values:
        when T is SomeUnsignedInt:
          result[i] = int(uint64(value) mod uint64(prime))
        else:
          result[i] = int(value) mod int(prime)
    bind convolution
    let
      c1 = convolution(residues(a, MOD1), residues(b, MOD1), MOD1)
      c2 = convolution(residues(a, MOD2), residues(b, MOD2), MOD2)
      c3 = convolution(residues(a, MOD3), residues(b, MOD3), MOD3)
      half = M1M2M3 div Int128(2)
    var c = newSeq[Int128](n + m - 1)
    for i in 0..<n + m - 1:
      var x = Int128(0)
      x += Int128((c1[i].uint * i1) mod MOD1) * Int128(M2M3)
      x += Int128((c2[i].uint * i2) mod MOD2) * Int128(M1M3)
      x += Int128((c3[i].uint * i3) mod MOD3) * Int128(M1M2)
      # Each summand is in [0, M). Normalize, then select the unique signed
      # representative in [-floor(M/2), floor(M/2)].
      if x >= M1M2M3: x -= M1M2M3
      if x >= M1M2M3: x -= M1M2M3
      if x > half: x -= M1M2M3
      c[i] = x
    return c
