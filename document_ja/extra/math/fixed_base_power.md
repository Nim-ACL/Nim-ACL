# 指数上限付き固定底累乗

二側単位元を明示し、結合的で保存値を変更しない乗算を使います。可換性と逆元は不要です。uint64の上限を含み、指数0は単位元、上限超過・未初期化・窓幅1〜12の範囲外は ValueError です。表のサイズは各桁に必要な要素数の合計で、窓幅8では指数上限255に256要素、2^48−1に1,536要素です。照会は桁ごとに高々1回の乗算です。行列では形状に応じた単位元を渡します。

```nim
import atcoder/modint
import atcoder/extra/math/quadratic_field
import atcoder/extra/math/fixed_base_power

type
  Mint = modint998244353
  Extension = QF[Mint, 5]
  Matrix = array[4, Mint]

proc `*`(a, b: Matrix): Matrix =
  [a[0]*b[0]+a[1]*b[2], a[0]*b[1]+a[1]*b[3],
   a[2]*b[0]+a[3]*b[2], a[2]*b[1]+a[3]*b[3]]


let a=Mint.init(2)
let bound=100000000'u64
let powers=initFixedBasePowers(a,Mint.init(1),bound)
doAssert powers.pow(bound)==a ^ int(bound)
let q = Extension.init(2, 1)
let quadratic = initFixedBasePowers(q, Extension.init(1), 1000'u64)
let q5 = quadratic.pow(5)
let exact = q*q*q*q*q
doAssert q5.a == exact.a and q5.b == exact.b
let m: Matrix = [Mint.init(1), Mint.init(1), Mint.init(1), Mint.init(0)]
let identity: Matrix = [Mint.init(1), Mint.init(0), Mint.init(0), Mint.init(1)]
let matrix = initFixedBasePowers(m, identity, 1000'u64)
doAssert matrix.pow(0) == identity
doAssert matrix.pow(3) == m*m*m
echo "fixed-base example PASS"
```
