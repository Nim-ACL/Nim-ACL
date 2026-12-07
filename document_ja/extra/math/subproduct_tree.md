# 一次式の積を保持する積木

点列xsから一次式 (x-xs[i]) の積を持つ二分木を作ります。

## 最小実行例

```nim
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
import atcoder/extra/math/subproduct_tree
let xs = initFormalPowerSeries[Mint](@[1, 2])
let tree = subproduct_tree(xs)
doAssert tree.len == 4
doAssert tree[1] == initFormalPowerSeries[Mint](@[2, -3, 1])
doAssert tree[2] == initFormalPowerSeries[Mint](@[-1, 1])
doAssert tree[3] == initFormalPowerSeries[Mint](@[-2, 1])
doAssert subproduct_tree(newSeq[Mint]())[1] == @[Mint.init(1)]
```

## 推奨API

`let tree=subproduct_tree(xs)` と型推論します。kを点数以上の最小2冪（最低1）とすると、長さ2kのseqでrootはtree[1]、点iの葉はtree[k+i]。tree[0]は使いません。余る葉は定数1です。

## 前提条件・注意

係数は既存FormalPowerSeries/畳み込みの条件に従います。空の点列でもrootは定数1。重複点も保持します。返却値は通常のseqであり、rootだけを書き換えて残りの木を自動再計算する動的構造ではありません。

## 計算量・使い分け

点数mに対し高速畳み込みならO(M(m) log m)時間・O(m log m)係数。多点評価の部品で、単に全因子の積だけが必要ならrootを使います。

[畳み込み・FPS・線形漸化式のガイド](../../guide/polynomials.html) · [検証問題との対応](../../guide/library_checker_coverage.html)
