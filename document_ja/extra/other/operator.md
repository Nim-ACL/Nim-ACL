# 演算をまとめる既存のOperator tuple

> 浮動小数の零判定の修正は未収録です。負の係数を扱う演算でその判定を使う場合は注意してください。

行列などが使う零・単位元・算術演算を、型付きのtupleへまとめます。

## 最小実行例

```nim
import atcoder/extra/other/operator
const infinity = 1_000_000
const minPlus = getOperator(int):
  zero() = infinity
  unit() = 0
  add(a, b) = min(a, b)
  mult(a, b) = min(infinity, a + b)
doAssert minPlus.zero() == infinity
doAssert minPlus.unit() == 0
doAssert minPlus.add(4, 9) == 4
doAssert minPlus.mult(4, 9) == 13
```

## 推奨API

`const p=getOperator(T): ...`で必要な演算を定義します。DSLの推奨名はzero/unit/add/subt/mult/divide/isZeroで、getterはp.zero(),p.unit(),p.add(a,b),p.subt(a,b),p.mult(a,b),p.div(a,b),p.isZero(a)です。getDefaultOperator(T)と(T,zero,unit)も既存の入口です。

## 前提条件・注意

未定義の演算を使うとstaticな検査で拒否します。tupleの構築は結合則・分配則・逆元の存在を証明しません。行列積/累乗には適切なsemiring、消去法には非零pivotが可逆なfieldが必要です。整数の除算をTへcastできても体にはなりません。

## 計算量・使い分け

各getterは対応する演算を呼ぶtemplateで、費用はその演算次第です。defaultのfloat isZeroはabs(x)<1e-7で、floatutilsの変更可能なEPSとは独立です。Monoidのe/opとは要求する演算が違い、同じ型体系へ無理に統合しません。

[既存APIの使用例](../../guide/api_examples.html) · [バージョンの検証範囲](../../guide/version_compatibility.html)
