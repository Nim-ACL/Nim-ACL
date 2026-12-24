import atcoder/extra/dp/slide_min

proc naive[T](a: seq[T], k: int, cutFirst, maximum: bool): seq[T] =
  for i in 0..<a.len:
    if cutFirst and i < k - 1: continue
    var x = a[i]
    for j in max(0, i - k + 1)..i:
      if maximum:
        if x < a[j]: x = a[j]
      else:
        if a[j] < x: x = a[j]
    result.add x

proc check[T](a: seq[T], k: int) =
  doAssert slideMin(a,k) == naive(a,k,true,false)
  doAssert slideMax(a,k) == naive(a,k,true,true)
  doAssert slideMin(a,k,false) == naive(a,k,false,false)
  doAssert slideMax(a,k,false) == naive(a,k,false,true)

var cases = 0
proc enumerate(a: seq[int], n: int) =
  if a.len == n:
    for k in 1..n+2:
      check(a,k)
      inc cases
  else:
    for x in [low(int),0,high(int)]:
      enumerate(a & @[x], n)
for n in 0..7: enumerate(@[],n)
check(@[7],high(int))
check(@[high(uint), 0'u, 42'u], 2)
check(@["c","a","a","b"], 3)
echo cases, " exhaustive comparisons"

# A one-element window returns an independent result sequence.
var original = @[1, 2, 3]
var copy = slideMax(original, 1)
copy[0] = 99
doAssert original == @[1, 2, 3]
# Equal keys with distinct payloads preserve the most recent comparable value.
type Keyed = tuple[key, identity: int]
proc `<=`(a,b:Keyed):bool = a.key <= b.key
let ties: seq[Keyed] = @[(1,1),(1,2),(1,3)]
doAssert slideMin(ties,3) == @[(1,3)]
doAssert slideMax(ties,4,false) == ties
