import atcoder/extra/math/floor_quotient_ranges

for n in 0..512:
  var divisors: seq[int]
  var floorSum = 0
  for (first, last, quotient) in floorQuotientRanges(n):
    doAssert first <= last and last <= n
    if first > 1:
      doAssert n div (first - 1) != quotient
    if last < n:
      doAssert n div (last + 1) != quotient
    for k in first..last:
      doAssert n div k == quotient
      divisors.add(k)
    floorSum += (last - first + 1) * quotient
  var expectedSum = 0
  for k in 1..n:
    doAssert divisors[k - 1] == k
    expectedSum += n div k
  doAssert divisors.len == n and floorSum == expectedSum

template checkFullWidth(T: typedesc) =
  var length = 0
  for (first, last, quotient) in floorQuotientRanges(high(T)):
    doAssert high(T) div first == quotient
    doAssert high(T) div last == quotient
    length += int(last) - int(first) + 1
  doAssert length == int(high(T))

checkFullWidth(uint8)
checkFullWidth(uint16)
checkFullWidth(int16)

for (first, last, quotient) in floorQuotientRanges(high(uint64)):
  doAssert first == 1 and last == 1 and quotient == high(uint64)
  break
