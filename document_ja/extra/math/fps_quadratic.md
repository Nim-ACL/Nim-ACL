# 二次拡大代数の形式的冪級数

| API | 引数と戻り値 |
| --- | --- |
| `multiplyQuadraticSplit(f, g)` | 同じ根号定数の ModInt 上の QF 係数列2本。新しい積全体を返す。どちらかが空なら空。 |
| `f.inv(deg)` | ModInt 上の QF 係数列と出力長。省略または −1 なら入力長。0なら空。正の長さでは定数項のノルムが可逆であることが必要。 |

逆数は共役とノルム級数の逆数を使う。定数ノルム `a₀² − D b₀²` は基礎環の単元でなければならない。D が平方・非平方・0の場合や合成数の法でも同じ条件を使う。定数項の欠落、非単元、不正な長さ、計算方式の容量超過は個別の診断付き `ValueError`。入力列を変更しない。

積は長さ p、q の基礎畳み込み3回、追加作業と領域 O(p+q)、および方式固有の作業領域を使う。min(p,q) ≤ 60 では O(pq) の愚直積を使う。直接NTTには対応する静的素数と十分な根が必要。CRT代替は法 2..high(int32)、積全体の長さ 2^24 以下に対応する。高速畳み込みは変換長 L に対して時間 O(L log L)、空間 O(L)。逆数は基礎FPSのNewton法と畳み込みを使い、途中の積や変換長が要求出力長を超え得る。利用にはこのモジュールを import する。ほかのFPS提供モジュールとの組み合わせでは既存のplain/embed名衝突が残る。

掲載例はリポジトリの実装を使います。正式性能は未測定です。

展開時もFPSが畳み込みproviderを解決できるよう、呼出し側でnttをimportする。

~~~nim
import atcoder/modint
import atcoder/extra/math/[fps_quadratic, quadratic_field, ntt]
useStaticModInt(M17, 17)
type Q = QF[M17, 3]
let f = @[Q.init(1, 1), Q.init(2, 0)]
let product = multiplyQuadraticSplit(f, f.inv(3))
doAssert product[0 ..< 3] == @[Q.init(1), Q.init(0), Q.init(0)]
~~~
