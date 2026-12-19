# 形式的冪級数の使い分け

係数は次数の昇順で並べます。公開済みのseq形式では [1,2,3] は 1+2x+3x² です。末尾に格納した零も列長に含まれるため、精度を指定するAPIでは意味を確認してください。

| やりたいこと | importと利用例 |
|---|---|
| 公開済みの構築と切り詰め | atcoder/modint、atcoder/extra/math/formal_power_series。type F = FormalPowerSeries[Mint] として F.init(@[1,2,3]) で構築し、f.pre(n) で先頭 n 係数を取ります。 |
| 通常の高速積 | atcoder/extra/math/ntt もimportして f*g。既定providerは係数型に応じて選ばれます。 |
| 多数の多項式を平衡に掛ける | atcoder/extra/other/fold_operators もimportし、polys.allProd() または乗算を渡した foldAssociative を使います。積の順序を維持して集約します。 |
| QF係数 | atcoder/extra/math/quadratic_field、fps_quadratic。type Q = Mint{5}、Q.init(1,1) などで係数を作り、公開済み分解積には multiplyQuadraticSplit(f,g) を使います。逆数で必要なノルムの単元性は別条件です。 |
| Matrix[FPS] | [二進列の完全例](../extra/math/matrix_fps_walks.html) は通常のFPSを行列係数にし、積ごとに打ち切り、A.pow(k,v) で列ベクトルへ作用させます。 |
| 多項式評価 | atcoder/extra/math/polynomial の polynomial.eval(f,x)。次数D、任意のM点では繰り返し評価にO((D+1)M)。A、A·W、A·W²のような点ではchirp_zをimportし、対応providerと非零公比の単元性を高速経路で満たします。 |

QF係数の代数と、その多項式を掛ける方式を区別します。[ABC381 G](https://atcoder.jp/contests/abc381/tasks/abc381_g)は、Binetの公式で二次拡大の係数を用い、一次式の積を作り、幾何点で評価する実用例です。環の条件と変換容量を確認して高速経路を選びます。公開APIだけで実行する例はexamples/math/fps_routes.nimです。 [ABC381 G公式解説](https://atcoder.jp/contests/abc381/editorial/11416)

モジュール間のFPS・多項式の別名で型推論が合わない場合は、完全例のように polynomial.eval[Mint](seq[Mint](f), x) と明示できます。

## opt-in構築と明示backend

多項式を構築し、その二乗に直接NTTのproviderを指定する例です。

```nim
import atcoder/modint
import atcoder/extra/math/[formal_power_series, fps_literal, fps_backend_998244353]

type
  Mint = modint998244353
  F = FormalPowerSeries[Mint]

enableFpsLiterals(F, Mint)
let t = polynomialX(Mint)
let f = F{t^2 + 3*t + 2}
let g = product(Direct998, f, f)
doAssert g == F{4, 12, 13, 6, 1}
```

opt-in構築は atcoder/extra/math/fps_literal をimportします。通常のFPSとModintをimportし、必要なスコープで enableFpsLiterals(F,Mint) を有効にします。F{1,2,3} は係数列、F{@[1,2,3]} はseqからの構築です。let t = polynomialX(Mint) を置けば F{t^2+3*t+2} を使えます。同じ型を同一スコープで有効化するのは1回です。指数32と中間257係数は短い式の構築だけの上限で、大きなFPSには既存のseq構築を使います。

明示選択には atcoder/extra/math/fps_backend_998244353 または atcoder/extra/math/fps_backend_qf をimportします。998244353なら product(Direct998,f,f)、対応QFなら product(DirectQf,q,q) と明示します。構築UIは不要です。現在の直接経路では、対応する非空入力で min(len(a), len(b)) <= 60 のとき愚直積を使います。法、変換長、型、定数項の条件は演算ごとに確認します。公開済みの既定演算も引き続き利用できます。

両方とも既存のseq表現を使い、単独でも併用でも利用できます。併用の完全例は examples/math/fps_published_combined.nim です。空でない積は両方式で len(a) + len(b) - 1 <= 2^23 が必要です。Direct998は逆数、指数、対数、非負整数べきに対応します。DirectQfは modint998244353 上の D = 5 のQFで積と逆数に対応します。逆数は定数項が単元であることが条件で、QFではノルムで確認します。容量や代数条件に違反するとValueErrorになります。非対応係数型はコンパイル時にoverload解決で拒否します。別法では従来のCRT経路を利用できます。

公開済みのChirp Zは、逆元を使う高速経路に限って公比の単元性を要求します。QFの単元判定は基礎環でのノルムを使います。零公比、定数、単点にはそれぞれの評価経路があります。変換長上限はproviderの実装条件です。対応外の入力を評価する場合は Horner 評価を明示して選びます。
