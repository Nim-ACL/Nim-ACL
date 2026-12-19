import atcoder/modint
import atcoder/extra/math/quadratic_field
when defined(reverseProviders):
  import atcoder/extra/math/[fps_backend_qf, fps_backend_998244353]
else:
  import atcoder/extra/math/[fps_backend_998244353, fps_backend_qf]

type Naive = object
proc product[T](_: typedesc[Naive], a,b: seq[T]): seq[T] =
  if a.len == 0 or b.len == 0: return @[]
  result = newSeq[T](a.len+b.len-1)
  for i,x in a:
    for j,y in b: result[i+j] += x*y

template useProvider(provider: typedesc, a,b: untyped): untyped =
  when provider is Direct998 and compiles(fps_backend_998244353.product(provider,a,b)):
    fps_backend_998244353.product(provider,a,b)
  elif provider is DirectQf and compiles(fps_backend_qf.product(provider,a,b)):
    fps_backend_qf.product(provider,a,b)
  elif provider is Naive and compiles(product(provider,a,b)):
    product(provider,a,b)
  else:
    {.error: "Unsupported coefficient type for requested FPS backend".}

const n = 65
var onePlusX, x: seq[Mint]
onePlusX = newSeq[Mint](n)
x = newSeq[Mint](n)
onePlusX[0] = Mint.init(1)
onePlusX[1] = Mint.init(1)
x[1] = Mint.init(1)
doAssert useProvider(Direct998,onePlusX,onePlusX) == useProvider(Naive,onePlusX,onePlusX)
let recip = Direct998.inverse(onePlusX,n)
let identity = fps_backend_998244353.product998(onePlusX,recip)
let expected = [1,3,3,1]
let cube = Direct998.power(onePlusX,3,n)
let log = Direct998.logarithm(onePlusX,n)
let exp = Direct998.exponential(x,n)
var factorial = Mint.init(1)
for i in 0..<n:
  doAssert identity[i] == Mint.init(ord(i==0))
  doAssert cube[i] == Mint.init(if i<4: expected[i] else:0)
  if i>0:
    factorial *= Mint.init(i)
    doAssert log[i]*Mint.init(i) == Mint.init(if i mod 2 == 0: -1 else: 1)
  doAssert exp[i]*factorial == Mint.init(1)

var q = newSeq[Quad](n)
q[0] = Quad.init(Mint.init(2),Mint.init(1))
q[1] = Quad.init(Mint.init(1),Mint.init(1))
doAssert useProvider(DirectQf,q,q) == useProvider(Naive,q,q)
let qReciprocal = fps_backend_qf.inverse(DirectQf,q,n)
let qIdentity = fps_backend_qf.product(DirectQf,q,qReciprocal)
for i in 0..<n: doAssert qIdentity[i] == Quad.init(ord(i==0))
type MintProduct = proc(a,b:seq[Mint]):seq[Mint] {.nimcall.}
let typedProduct: MintProduct = product998
doAssert typedProduct(onePlusX,onePlusX) == useProvider(Naive,onePlusX,onePlusX)

try:
  discard Direct998.inverse(x,n)
  doAssert false
except ValueError: discard
when defined(unsupported): discard useProvider(Direct998,q,q)
echo "Provider, typed proc, capacity and oracle checks passed"

# Keep the conventional arbitrary-modulus API available in the same program.
import atcoder/extra/math/ntt
type Other = modint1000000007
var other = newSeq[Other](65)
other[0] = Other.init(1)
other[1] = Other.init(2)
let otherProduct = ntt.multiply(other,other)
doAssert otherProduct.len == 129
doAssert otherProduct[0..2] == @[Other.init(1),Other.init(4),Other.init(4)]
for i in 3..<otherProduct.len: doAssert otherProduct[i] == Other.init(0)
