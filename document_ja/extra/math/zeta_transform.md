# 集合のゼータ変換・メビウス変換

各集合について部分集合・上位集合の値を集約し、逆変換で元の値を戻します。

> 現行baselineはNim 2.2.4/2.2.10でimport時に既定callbackの型検査が失敗します。以下はNim 1.6.20で実行した例です。callbackの明示だけでは新しい版の失敗を回避できません。本体修正は未採用です。

## 最小実行例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 2.2.4／2.2.10 は失敗しました。 Nim 1.6.20（C++／ORC、チェック有効）では実行できました。

```nim
import std/sequtils
import atcoder/extra/math/zeta_transform
let f = @[1, 2, 3, 4]
let subsets = zeta_subset(f)
let supersets = zeta_superset(f)
doAssert subsets == @[1, 3, 4, 10]
doAssert supersets == @[10, 6, 7, 4]
doAssert movius_subset(subsets) == f
doAssert movius_superset(supersets) == f
```

## 推奨API

`zeta_subset(f)` / `zeta_superset(f)` が和を求め、`movius_subset` / `movius_superset` が既存の逆変換名です。`zeta_transform(f, subset)` / `movius_transform(f, subset)` のsubsetはstatic boolで、falseが上位集合、trueが部分集合です。

## 前提条件・注意

長さは正の2冪。入力はopenArrayで、返却seqへコピーします。現在のgeneric実装が使うtoSeqを解決するため、この最小例ではstd/sequtilsもimportします。和には可換な結合則、逆変換には対応する加法群の条件が必要です。構文上のcallback受理だけで代数条件を保証しません。

## 計算量・使い分け

O(n log n)回の演算、O(n)追加空間。Nim 1.6.20でcustomのsubtを使う場合は `movius_transform(f, true, subt)` を明示します。`movius_subset(f, subt)` の引数転送は別の既存不具合として記録しており、標準の減算での例と区別します。

[畳み込み・FPS・線形漸化式のガイド](../../guide/polynomials.html) · [検証問題との対応](../../guide/library_checker_coverage.html)
