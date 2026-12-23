import std/[options,sets]
import atcoder/modint
import atcoder/extra/math/matrix
import atcoder/extra/other/operator

proc powers3(n:int):int =
  result = 1
  for _ in 0..<n: result *= 3

proc digit(code, place:int):int = code div powers3(place) mod 3

proc verifyFinite[T](elem: typedesc[T]): int =
  const field = getOperator(T):
    proc zero(): T = T.init(0)
    proc unit(): T = T.init(1)
    proc add(a,b:T): T = a+b
    proc subt(a,b:T): T = a-b
    proc mult(a,b:T): T = a*b
    proc divide(a,b:T): T = a/b
    proc isZero(a:T): bool = a.val == 0
  type Mat = DynamicMatrixType(T,field)
  for (h,w) in [(0,0),(0,3),(3,0),(1,1),(1,2),(2,1),(2,2),(2,3),(3,2)]:
    for ac in 0..<powers3(h*w):
      var a = Mat.init(h,w)
      for i in 0..<h:
        for j in 0..<w: a[i,j] = T.init(digit(ac,i*w+j))
      for bc in 0..<powers3(h):
        var b = Mat.initVector(h)
        for i in 0..<h: b[i]=T.init(digit(bc,i))
        var want = initHashSet[int]()
        for code in 0..<powers3(w):
          var good = true
          for i in 0..<h:
            var sum = 0
            for j in 0..<w: sum += digit(ac,i*w+j)*digit(code,j)
            if sum mod 3 != digit(bc,i): good = false
          if good: want.incl(code)
        let solution=a.linearEquations(b)
        doAssert solution.isSome == (want.len != 0)
        if solution.isSome:
          let (x,basis)=solution.get
          doAssert powers3(basis.len) == want.len
          var got = initHashSet[int]()
          for combination in 0..<powers3(basis.len):
            var code=0
            for j in 0..<w:
              var value = int(x[j].val)
              for k in 0..<basis.len:
                value += digit(combination,k)*int(basis[k][j].val)
              code+=(value mod 3)*powers3(j)
            got.incl(code)
          doAssert want == got
        inc result

type Static3 = StaticModInt[3]
type Dynamic3 = DynamicModInt[73]
Dynamic3.setMod(3)
echo "static GF(3) systems ", verifyFinite(Static3)
echo "dynamic GF(3) systems ", verifyFinite(Dynamic3)
type RealMat = DynamicMatrixType(float64)
let a=RealMat.init(@[@[0.0, -2.0, 4.0], @[0.0, 1.0, -2.0]])
let (x, basis) = a.linearEquations(RealMat.initVector(@[2.0, -1.0])).get
let b=a*x
doAssert abs(b[0]-2.0)<1e-9 and abs(b[1]+1.0)<1e-9 and basis.len==2
for v in basis:
  let image=a*v
  doAssert abs(image[0])<1e-9 and abs(image[1])<1e-9
doAssert a.linearEquations(RealMat.initVector(@[2.0, 0.0])).isNone

type DefaultMintMat = DynamicMatrixType(modint998244353)
let one = modint998244353.init(1)
let standard=DefaultMintMat.init(@[@[one,one]])
let (particular, kernel) = standard.linearEquations(DefaultMintMat.initVector(@[one])).get
doAssert (standard*particular)[0] == one
doAssert kernel.len==1 and (standard*kernel[0])[0].val == 0
