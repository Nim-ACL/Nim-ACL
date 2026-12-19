import atcoder/modint
import atcoder/extra/math/[formal_power_series, ntt, polynomial, chirp_z]
import atcoder/extra/math/[quadratic_field, fps_quadratic]
import atcoder/extra/other/fold_operators

type Mint = modint998244353
type F = FormalPowerSeries[Mint]
type Q = Mint{5}

let f = F.init(@[1,2,3])
let g = (f*f).pre(4)
doAssert g==F.init(@[1,4,10,12])
let polys = @[f, F.init(@[1,1]), F.init(@[2,1])]
let tree = polys.allProd()
doAssert tree == foldAssociative(polys,`*`)
doAssert tree == (polys[0]*polys[1])*polys[2]

let ratio = Mint.init(2)
let start = Mint.init(3)
let batch = ChirpZ(f,ratio,5,start)
var pt = start
for value in batch:
  doAssert value==polynomial.eval[Mint](seq[Mint](f),pt)
  pt *= ratio

let extension = @[Q.init(1,1),Q.init(2)]
let squared = multiplyQuadraticSplit(extension,extension)
doAssert squared == @[Q.init(6,2),Q.init(4,4),Q.init(4)]
echo "Published FPS, balanced product, evaluation, and quadratic example"
