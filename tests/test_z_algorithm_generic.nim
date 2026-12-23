import atcoder/string

type Token = enum a, b
doAssert z_algorithm(@[a,b,a,b,a]) == @[5,0,3,0,1]
doAssert z_algorithm(newSeq[Token]()) == newSeq[int]()

for n in 0..9:
  for mask in 0..<(1 shl n):
    var data = newSeq[Token](n)
    var chars = newString(n)
    for i in 0..<n:
      data[i] = Token((mask shr i) and 1)
      chars[i] = chr(ord('a') + ord(data[i]))
    var naive = newSeq[int](n)
    for i in 0..<n:
      while i+naive[i]<n and data[naive[i]] == data[i+naive[i]]:
        inc naive[i]
    doAssert z_algorithm(data) == naive
    doAssert z_algorithm(chars) == naive
echo "1023 binary sequences checked in both representations"
