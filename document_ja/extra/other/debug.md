# debug出力

const DEBUGで有効化し、式名と値をstderrへ出力します。

## 無効時の最小例

```nim
import atcoder/extra/other/debug
var calls = 0
proc nextValue(): int =
  inc calls
  calls
debug(nextValue())
doAssert calls == 0
```

## 有効時の最小例

```nim
const DEBUG = true
import std/terminal
import atcoder/extra/other/[debug, inf]
var calls = 0
proc nextValue(): int =
  inc calls
  calls
let value = nextValue()
debug(value)
doAssert calls == 1
```

## 推奨APIと必要なimport

`debug(values...)`はconst DEBUG=trueが見える場合だけ展開します。現在のparseStmt生成は呼出側のstyledWriteLine/fgYellow/infReprを参照するため、有効な例ではstd/terminalとinfもimportしています。debugImplは条件付きではなく直接展開する下位macroです。

## 評価と名前解決

無効時は引数を評価しません。有効時のinfReprはtemplateなので評価回数を保証せず、この検証の有限signed int式では3回でした。副作用のある式は先にletへ保存します。無効時も評価を避けたい計算は、そのlet自体をwhen DEBUGの内側に置いてください。式のreprを文字列処理して再parseするため、一般のmacro hygieneや埋込みリテラルの同一性を保証する機能ではありません。

## 費用・使い分け

無効時の分岐はコンパイル時に除去され、有効時は値の表示とstderr I/Oの費用がかかります。オンラインjudgeへ提出するstdoutの答えとは区別します。単に1値を表示するだけなら標準のstderr.writeLineも使えます。既定でconst DEBUGがない場合は無効で、コマンドラインのdefineと同じ規則だとは仮定しません。
