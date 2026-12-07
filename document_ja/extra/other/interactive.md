# 対話問題の出力と模擬応答

> v0.5.3で利用できる既存インターフェースを使ってください。索引の非収録項目は利用できません。

質問を即座にflushし、テスト時はJudge節から応答を返す。

## 出力を確認した最小例

```nim
import std/strutils
import atcoder/extra/other/interactive

const DO_TEST = false
solveInteractive query():
  askEcho("? ", 1)

query()
```

## 仕様と使い分け

`solveInteractive` は `askEcho` を定義します。質問の値を連結し、改行とflushを行うので、空白が必要な位置には明示します。`DO_TEST` が真なら `Judge` 節を展開し、POSIX pipeで標準入力を差し替えます。下の例は本番モードの出力だけを確認しました。費用は出力文字数と対話ラウンド数に依存します。入力を1トークンずつ扱うだけなら [Interactive Reader](interactive_reader.html) を選べます。
