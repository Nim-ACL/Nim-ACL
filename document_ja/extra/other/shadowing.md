# 局所的な変数の再宣言

`shadow(x,y,...)`は各識別子について`var x = x`を展開します。外側の値を初期値にして、同じ名前の変更可能な局所変数を宣言します。例のように新しいblockを使うと、外側との有効範囲の違いが明確です。

任意の式をaliasにする機能ではありません。右辺は宣言時に評価し、通常のNimのコピー規則に従います。ref objectなら同じ参照であり、深いsnapshotにはなりません。既存の宣言と同じscopeでの衝突やmacroが生成する名前については通常の名前解決を維持します。実行時費用は書いた`var x=x`そのものです。field aliasや暗黙selfとは別の機能です。

## 最小例

```nim
import atcoder/extra/other/shadowing
let x = 3
block:
  shadow x
  inc x
  doAssert x == 4
doAssert x == 3
```
