# 多点評価（剰余木）

1つの多項式を複数の点で評価し、点と同じ順序の値列を返します。

## 最小実行例

```nim
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
import atcoder/extra/math/multipoint_evaluation
let f = initFormalPowerSeries[Mint](@[1, 2, 3])
let xs = initFormalPowerSeries[Mint](@[0, 1, 2, 1])
doAssert f.multipointEvaluation(xs) == initFormalPowerSeries[Mint](@[1, 6, 17, 6])
```

## 推奨API

`f.multipointEvaluation(xs)` / `multipointEvaluation(f,xs)` を使います。評価点の重複はそのまま重複した値として返します。補間APIとは別で、点が相異なる必要はありません。

## 前提条件・注意

型はFormalPowerSeries[T]とseq[T]。この例は非空の係数列・非空の評価点とModintを使い、NTTとFPSを明示importします。積木と多項式剰余に必要な除算・backend条件を満たす必要があります。空列や零多項式の全組合せは、FPSの既知の定数除算・空剰余境界と切り離して保証できません。

## 計算量・使い分け

高速多項式演算を使う場合、次数d・点数mについて保守的にO(M(d+m) log(d+m))時間、積木の係数はO(m log m)領域です。少数点なら既存のevalによるHorner法の反復も簡潔です。

[畳み込み・FPS・線形漸化式のガイド](../../guide/polynomials.html) · [検証問題との対応](../../guide/library_checker_coverage.html)
