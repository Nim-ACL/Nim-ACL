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
import atcoder/extra/other/debug
var calls = 0
proc nextValue(): int =
  inc calls
  calls
debug(nextValue())
doAssert calls == 1
```

## 推奨APIと必要なimport

const DEBUG = trueが見える位置ではdebugを有効にします。出力に必要な名前はモジュール内で解決します。debugImplは常に展開します。無効時は引数を評価せず、有効時は非リテラル引数を左から一度ずつ評価してから整形します。

## 評価と名前解決

修正版は式名を保持し、stderrへ出力します。

## 費用・使い分け

無効時の分岐はコンパイル時に除去され、有効時は値の表示とstderr I/Oの費用がかかります。オンラインjudgeへ提出するstdoutの答えとは区別します。単に1値を表示するだけなら標準のstderr.writeLineも使えます。既定でconst DEBUGがない場合は無効で、コマンドラインのdefineと同じ規則だとは仮定しません。
