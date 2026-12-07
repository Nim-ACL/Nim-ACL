# FPSの平方根

奇素数modの係数で、fの平方根をmod x^nで求めます。`sqrt(f,n)` / `f.sqrt(n)`は`Option[FormalPowerSeries[T]]`です。平方根がなければnone、あれば一方の根を返します。どちらの符号を選ぶかには依存しないでください。

## 最小例

```nim
import std/options
import atcoder/extra/math/fps
type Mint = modint998244353
var f = initFormalPowerSeries[Mint](@[1, 2, 1])
f.resize(4)
let root = f.sqrt(4)
doAssert root.isSome
doAssert (root.get * root.get).pre(4) == f

```

入力は非空、要求係数数nは正としてください。最初の非零係数の次数は偶数で、その係数にmod平方根が必要です。定数項が非零の経路では2の逆数を使うため標数2は対象外。合成数modや任意のFieldElemへ一般化した平方根ではありません。零多項式は必要な正の長さを持つ零seqにして渡します。精度0/空列の既知境界は呼出側で処理してください。

内部ではmodSqrtとFPS逆数を使うNewton doublingを行います。畳み込み費用M(n)に対して通常O(M(n))規模（一般的な上界O(M(n) log n)）、加えて定数項のmod平方根の費用が掛かります。畳み込みbackend・NTT長の制約も引き継ぎます。`fps`から利用するか、Modintとntt、formal_power_series_sqrtを明示importしてください。整数平方根は[sqrt_int](sqrt_int.html)です。

入力保存列の最初の非零係数を調べるため、要求精度より上の係数が存在判定へ影響する場合もあります。単にpre(n)した列の平方根を判定するAPIと同じとは限りません。
