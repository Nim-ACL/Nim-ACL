# 小さなFPSの構築記法を有効にする

atcoder/extra/math/fps_literalをimportし、使うスコープでseq型のFPSと係数型を明示します。

```nim
type Mint = modint998244353
type F = FormalPowerSeries[Mint]
block:
  enableFpsLiterals(F, Mint)
  let t = polynomialX(Mint)
  let f = F{t^2 + 3*t + 2}
  let g = F{2, 3, 1}
  doAssert f == g
```

F{}は空、F{0}は係数1個です。F{a,b,c}で係数列、F{@[a,b,c]}でseq、F{expr}で型付き数式から構築します。F.initと明示変換F(a)は従来どおりです。polynomialX(Mint)はPolynomialExpression[Mint]型の値を返し、変数名は通常のスコープに従います。整数は指定したModint係数型に構築でき、別の法の静的Modintは型で区別します。実行時に法を設定する型はこの候補の対象外です。既存FormalPowerSeriesはFieldElemを要求するため、整数の例にはseq[int]を使います。今回の候補にQFの構築演算は含めません。

加減算、単項マイナス、乗算、コンパイル時に0～32と分かる指数に対応します。乗算の中間係数数が257を超えるとValueErrorを返します。通常の係数列からの構築は標準の確保条件に従います。加減算は線形、乗算は左右の係数数の積、二分累乗は指数の対数回の積を行います。各積の費用は中間の長さに依存します。相殺された上位係数は零のまま保持します。大規模な積には通常のFPS演算を使います。係数式はNimの引数評価順に従います。同じseq型の別名でも有効化したスコープ内のoverloadは共有されます。完全な実行例はexamples/math/fps_literal_usage.nimです。

同じFPS・係数型の組に対する有効化は、1つのスコープにつき1回です。同じスコープで繰り返すと演算子の解決が曖昧になります。別スコープでは同じ型を独立に有効化でき、異なる静的Modint型は同一スコープで併用できます。
