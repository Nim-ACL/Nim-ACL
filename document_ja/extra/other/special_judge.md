# ローカルの出力検証

解答が出力した文字列をストリームに保存して検証する。

## 捕捉を確認した最小例

> **入力・実行環境** 例は出力捕捉とチェック用のストリームを使います。 一括実行検証では対象外です。

```nim
import std/[streams, strutils]

proc toStr[T](value: T): string = $value
const DEBUG = true
include atcoder/extra/other/special_judge

echo 7
check:
  doAssert strm.readLine() == "7"
```

## 仕様と使い分け

`DEBUG = true` を定義して `include` すると、`echo` は標準出力とストリームの両方に書き、`check` は先頭へ戻してから検証コードを実行します。例のとおり `streams`、`strutils`、値の変換 `toStr` を用意します。記憶量は捕捉する文字数に比例します。出力の合否は利用者が検査します。対話の応答生成には [対話問題の出力と模擬応答](interactive.html) を参照してください。
