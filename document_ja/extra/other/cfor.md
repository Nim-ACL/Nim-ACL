# C形式の反復処理

**現行baselineの`For`直接呼出しは、Nim 1.6.20/2.2.4/2.2.10のC++ refc checkedでコンパイルFAILです。** 展開されたstatementが「expression has no type」と診断されます。新しい変更による回帰ではなく、本体修正・全構成確認は未実施です。最小例は推奨する手書きwhileの対照です。

次はAPIの意図の説明であり、検証済みの動作保証ではありません。`For(preLoop, condition, postLoop): body`は、初期処理を1回実行し、条件が真の間bodyを繰り返し、2回目以降の条件判定前にpostLoopを実行します。`cfor`はそのtemplate入口です。通常のNim whileで十分なら標準構文を選べます。

continueでも次のpostLoopへ進み、break/returnではその回のpostLoopを実行しません。引数はコンパイル時に構文として展開されます。preLoopに宣言を書く場合のscopeは外側の展開位置で、新しい独立scopeを自動で作るものではありません。bodyの例外・returnは通常のNimと同じです。1反復の補助費用はloop制御のみで、seqやclosureを作りません。

## 最小例

```nim
import atcoder/extra/other/cfor
var i, total: int
while i < 4:
  total += i
  inc i
doAssert total == 6 and i == 4
```
