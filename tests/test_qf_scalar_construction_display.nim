import atcoder/modint
import atcoder/extra/math/quadratic_field

type Q = QF[float64, 5]
let x = Q.init(3.25)
doAssert x.a == 3.25 and x.b == 0.0
doAssert $x == "3.25"
doAssert $Q.init(3.0,4.0) == "3.0 + 4.0√5"

type Single = QF[float32, 5]
doAssert Single.init(2.0'f32).b == 0'f32
doAssert $Single.init(0'f32,0'f32) == "0"

type M = StaticModInt[7]
type Modular = QF[M,3]
let y = Modular.init(M.init(2))
doAssert y.a == M.init(2) and y.b == M.init(0)
doAssert $Modular.init(0,1) == " + 1√3"
