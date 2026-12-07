# 無限大の番兵と飽和演算

最短路・DPなどで使う大きな値と、その表示・整数の飽和演算を提供します。

## 最小例

```nim
import atcoder/extra/other/inf
let unreachable = int.inf
doAssert unreachable == int.high div 2
doAssert unreachable.isInf
doAssert (unreachable - 2 +! 5) == unreachable
doAssert (unreachable *! 2) == unreachable
doAssert 12.infRepr == "12"
```

## API・注意事項

`T.inf` / `∞(T)`は整数なら`T.high div 2`、浮動小数点ならIEEEのInfです。`x.isInf`は`x >= T.inf`であり、負の無限大の判定ではありません。`infRepr`は番兵以上を`inf`、符号付きで負の番兵以下を`-inf`と表示します。seq/arrayの表示には呼出側で`std/strutils`の`join`も利用可能にしてください。

`+!`、`-!`はまず通常の加減算を行い、その後`[-T.inf, T.inf]`へ切り詰めます。**通常の演算自体がoverflowする入力を安全にするものではありません。** `*!`は絶対値と商による判定を使いますが、`abs(T.low)`は表せません。符号付き整数で、必要な中間値が表せる範囲を使ってください。全整数型の極値に対する汎用のchecked算術APIとは異なります。

番兵とスカラー演算はO(1)。表示は要素数・出力長に比例します。問題の有限な値が番兵未満に収まることを先に確認してください。厳密な最大値が必要なら型の`high`、表現可能性検査が必要なら明示的なchecked算術を選びます。

## 式の評価回数

infReprはtemplateで、引数の一度だけの評価を保証しません。有限のsigned整数を返す副作用付きの式では、正負のsentinel比較と表示で3回の評価を確認しました。副作用がある式は先にletへ保存してからinfRepr/debugへ渡してください。回数は型と値の分岐にも依存します。
