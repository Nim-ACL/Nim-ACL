discard """
  cmd: "nim cpp -r $file"
"""

import std/algorithm
import atcoder/extra/structure/wavelet_matrix

proc checkDomain[T: SomeInteger](values, bounds: seq[T]) =
  const width = sizeof(T) * 8
  let raw = initWaveletMatrix(values, width)
  let compressed = initCompressedWaveletMatrix(values, 4)
  for i, value in values:
    doAssert raw[i] == value
    doAssert compressed[i] == value

  for r in 0..values.len:
    for bound in bounds:
      var count = 0
      for i in 0..<r:
        if values[i] == bound: inc count
      doAssert raw.rank(bound, r) == count
      doAssert compressed.rank(bound, r) == count

  for l in 0..values.len:
    for r in l..values.len:
      let span = l..<r
      let ordered = values[span].sorted()
      for i, value in ordered:
        doAssert raw.kth_smallest(span, i) == value
        doAssert raw.kth_largest(span, ordered.high - i) == value
        doAssert compressed.kth_smallest(span, i) == value
      for upper in bounds:
        var count = 0
        for value in ordered:
          if value < upper: inc count
        doAssert raw.range_freq(span, upper) == count
        doAssert compressed.range_freq(span, upper) == count
        when T is SomeSignedInt:
          let previous = if count > 0: ordered[count - 1] else: T(-1)
          let following = if count < ordered.len: ordered[count] else: T(-1)
          doAssert raw.prev_value(span, upper) == previous
          doAssert raw.next_value(span, upper) == following
          doAssert compressed.prev_value(span, upper) == previous
          doAssert compressed.next_value(span, upper) == following
        for lower in bounds:
          if lower <= upper:
            var bandCount = 0
            for value in ordered:
              if lower <= value and value < upper: inc bandCount
            doAssert raw.range_freq(span, lower, upper) == bandCount

proc checkSigned[T: SomeSignedInt]() =
  let bounds = @[low(T), low(T) + 1, T(-2), T(-1), T(0), T(1), T(2), high(T) - 1, high(T)]
  checkDomain(@[T(0), high(T), T(-1), low(T), T(1), T(-1), high(T)], bounds)
  checkDomain(@[low(T)], bounds)
  checkDomain(newSeq[T](), bounds)

proc checkUnsigned[T: SomeUnsignedInt]() =
  let midpoint = T(1) shl (sizeof(T) * 8 - 1)
  let bounds = @[T(0), T(1), T(2), midpoint - 1, midpoint, midpoint + 1, high(T) - 1, high(T)]
  checkDomain(@[midpoint, high(T), T(0), T(1), high(T), midpoint - 1], bounds)

checkSigned[int8]()
checkSigned[int16]()
checkSigned[int32]()
checkSigned[int64]()
checkSigned[int]()
checkUnsigned[uint8]()
checkUnsigned[uint16]()
checkUnsigned[uint32]()
checkUnsigned[uint64]()
checkUnsigned[uint]()
