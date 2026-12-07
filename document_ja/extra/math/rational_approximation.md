# 分子・分母を制限した有理近似

Stern–Brocot木を使い、分子・分母の上限Nを満たす上下の有理近似を返します。

## 最小実行例

```nim
import atcoder/extra/math/rational_approximation
doAssert rational_approximation(5, 7, 3) == ((2, 1), (5, 2))
doAssert rational_approximation(10, 7, 5) == ((7, 5), (7, 5))
doAssert rational_approximation(5, 0, 3) == ((0, 1), (0, 1))
doAssert rational_approximation(5, 1, 0) == ((1, 0), (1, 0))
```

## 推奨API

`rational_approximation(N,num,den)` の返却値は `((p,q),(r,s))`。p/q<=num/den<=r/sで、下側は最大、上側は最小の候補です。既約な解を返す手続きで、有理数classではありません。

## 前提条件・注意

N>=1、num/den>=0でnumとdenの少なくとも一方が正。整数型Tで計算します。0は0/1、正の無限大は1/0として両端に返します。有限な上側候補がない場合も1/0がsentinelです。このsentinelに普通の除算をしないでください。

## 計算量・使い分け

連分数に沿ったEuclid型の反復で、算術演算数はO(log(num+den+1))、追加領域O(1)。負数・NaNを含む浮動小数点の丸めではありません。一般の単調判定ならbinary_searchを使います。

[畳み込み・FPS・線形漸化式のガイド](../../guide/polynomials.html) · [検証問題との対応](../../guide/library_checker_coverage.html)
