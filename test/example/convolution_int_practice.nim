include atcoder/header
import atcoder/convolution
import atcoder/modint

let
  n, m = nextInt()
  a = newSeqWith(n, nextInt())
  b = newSeqWith(m, nextInt())

let c = convolution(a, b)
echo c.join(" ")
