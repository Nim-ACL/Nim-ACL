# 六面体の回転

六面の値を持ち、面の位置を90度ずつ回転して比較します。

## 最小実行例

```nim
import atcoder/extra/other/dice
var die = initDice[int]()
for face in FACE: die[face] = ord(face) + 1
let original = die
for i in 0 ..< 4: die.roll_x()
doAssert die == original
die.roll_y()
doAssert die != original
doAssert die.equivalent_to(original)
doAssert original.all_rolls().len == 24
```

## 推奨API

`initDice[T]()`で構築し、FACEのTOP/BOTTOM/FRONT/BACK/LEFT/RIGHTで読み書きします。`roll_x`, `roll_y`, `roll_z`を使い、`equivalent_to`で回転を許した一致を調べます。`==`は現在の向きでの値の一致です。

## 前提条件・注意

初期の面値はTの既定値で、数字1..6は自動で入りません。roll(a,b,c,d)はa←b←c←d←旧aの循環です。名前付き回転の面順は既存実装に従います。値の参照型payloadまで独立copyする機能ではありません。`all_rolls` は入力時の姿勢から24姿勢を列挙し、入力元を変更しません。同じ値の面がある場合も値による重複除去は行いません。

## 計算量・使い分け

1回の回転・比較は面数6のためO(1)。equivalent_toは最大24向きを比較します。`all_rolls` は24要素の列を作ります。回転同値の判定には `equivalent_to` を使えます。

[既存APIの使用例](../../guide/api_examples.html) · [バージョンの検証範囲](../../guide/version_compatibility.html)
