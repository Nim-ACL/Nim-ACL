# 実数区間の二分探索

単調な判定関数の境界を、型ごとの許容誤差で近似します。

## 最小実行例

```nim
import std/math
import atcoder/extra/other/[binary_search_float, floatutils]
proc enough(x: float): bool = x * x >= 2.0
proc feasible(x: float): bool = x * x <= 2.0
let lower = minLeft(enough, 0.0 .. 2.0)
let upper = maxRight(feasible, 0.0 .. 2.0)
doAssert abs(lower - sqrt(2.0)) < 1e-8
doAssert abs(upper - sqrt(2.0)) < 1e-8
```

## 推奨API

`minLeft(f,l..r)`はfalse→trueの境界の右側、`maxRight(f,l..r)`はtrue→falseの境界の左側を返します。前者でf(r)がfalseなら正のINF、後者でf(l)がfalseなら負のINFです。

## 前提条件・注意

l<=rの有限区間と、目的の向きに単調な判定が必要です。停止条件はfloatutils.valid_rangeで、反復回数の上限はありません。l+rの中間値も有限で、丸めで中点が端点に固定される前に終了できる範囲・正のEPSを選びます。極端に小さいEPSは停止を保証しません。

## 計算量・使い分け

I回の反復でO(I)回の判定とO(1)作業領域。predicateの費用は別です。EPSはReal型全体で共有される設定です。整数の境界を正確に求める場合はbinary_searchを使います。

[既存APIの使用例](../../guide/api_examples.html) · [バージョンの検証範囲](../../guide/version_compatibility.html)
