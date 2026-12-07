# 更新の採否を返す代入演算

`max=(a,b)`はa<bなら代入してtrue、そうでなければfalseを返します。`min=`は逆向きです。`>?=` / `<?=`もそれぞれの入口です。返り値はdiscard可能で、DP更新の成否にも使えます。比較・代入できる型の組が必要です。

`//`と`%`は整数のNim標準divとmodです。負数についてPythonの床除算/剰余とは異なります。床・天井の丸めは[divutils](divutils.html)を選んでください。

`generateAssignmentOperator`は指定した整数演算に対して`op=`を文字列生成します。mod/div/and/or/xor/shr/shl等の既存生成も含まれます。必要な元演算が利用可能で、中間値・変換・shiftが有効な入力だけを渡します。一般の算術overflow検査や任意型への拡張を行う機能ではありません。scalarの費用は基礎演算と同じです。

## 最小例

```nim
import atcoder/extra/other/assignment_operator
var best = 3
doAssert `max=`(best, 8)
doAssert not `max=`(best, 5)
doAssert best == 8
doAssert `min=`(best, 2)
doAssert best == 2
doAssert (-7 // 3) == -2
doAssert (-7 % 3) == -1
```
