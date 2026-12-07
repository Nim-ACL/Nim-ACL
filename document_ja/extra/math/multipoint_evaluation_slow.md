# 再利用できるProductTreeによる多点評価

> この例はNim 1.6.20のORCでは期待値と一致しません。Nim 2.2系を使用してください。

> 単独でimportする例には、展開時に必要な `std/sequtils` を明示してください。

積木を構築し、多項式を点列で評価します。小さい剰余ではHorner法へ切り替えます。

## 最小実行例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import std/sequtils
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
import atcoder/extra/math/multipoint_evaluation_slow
let f = initFormalPowerSeries[Mint](@[1, 2, 3])
let xs = initFormalPowerSeries[Mint](@[0, 1, 2, 1])
doAssert f.multipointEvaluation(xs) == initFormalPowerSeries[Mint](@[1, 6, 17, 6])
let tree = initProductTree(xs)
doAssert multipointEvaluationImpl(f, xs, tree) == f.multipointEvaluation(xs)
doAssert f.multipointEvaluation(newSeq[Mint]()).len == 0
```

## 推奨API

通常は `f.multipointEvaluation(xs)`。同じ点へ繰り返し評価する場合は `let tree=initProductTree(xs)` と `multipointEvaluationImpl(f,xs,tree)` が既存の明示APIです。privateなProductTreeの型名を利用者側へ書かず型推論に任せます。

## 前提条件・注意

この例はFiniteFieldElemのModintとNTT backendを使用します。xsは構築に使ったものと一致させ、treeを別の点集合と組み合わせません。上位wrapperは空のxsに空列、空のfにxs.len個の零を返します。下位Implには対応する正しいtreeを渡します。Field conceptは体の公理やmodの素数性を証明しません。

## 計算量・使い分け

高速backendで積木はO(M(m) log m)、保持係数はO(m log m)。名前のslowだけで他実装との速度順位を決めません。過去に不採用の性能研究を再試行したものではなく、今回の例は現行APIの正当性確認です。

[畳み込み・FPS・線形漸化式のガイド](../../guide/polynomials.html) · [検証問題との対応](../../guide/library_checker_coverage.html)
