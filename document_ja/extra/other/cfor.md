# C形式の反復処理

`For` と `cfor` は文として展開します。初期化は1回だけ実行されます。continueの後にもループの更新処理は実行されます。

`For(preLoop, condition, postLoop): body`は、初期処理を1回実行し、条件が真の間bodyを繰り返し、2回目以降の条件判定前にpostLoopを実行します。`cfor`はそのtemplate入口です。通常のNim whileで十分なら標準構文を選べます。

continueでも次のpostLoopへ進み、break/returnではその回のpostLoopを実行しません。引数はコンパイル時に構文として展開されます。preLoopに宣言を書く場合のscopeは外側の展開位置で、新しい独立scopeを自動で作るものではありません。bodyの例外・returnは通常のNimと同じです。1反復の補助費用はloop制御のみで、seqやclosureを作りません。

## 最小例

```nim
import atcoder/extra/other/cfor
var total = 0
For((var i = 0), i < 5, inc i):
  if i == 2: continue
  total += i
doAssert total == 8 and i == 5
```
