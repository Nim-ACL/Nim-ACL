# 短い変数宣言の演算子

既存の:=構文で新しいvarを宣言します。ファイル名のwarlusは既存の綴りを維持します。

## 最小実行例

```nim
import atcoder/extra/other/warlus_operator
var calls = 0
proc nextValue(): int =
  inc calls
  calls
number := 3
doAssert number == 3
{firstValue, secondValue} := nextValue()
doAssert firstValue == 1 and secondValue == 2 and calls == 2
```

## 推奨API

`x := value`はvar x=valueを作り、単一targetでは宣言した値も返す形です。すでにある変数への通常の更新には `=` を使います。curly形式は各targetへ同じ式を展開します。

## 前提条件・注意

Pythonの代入式やGoの再代入規則と同じではありません。単一scopeでの再宣言と隠蔽はNimの規則に従います。例の {firstValue,secondValue} では右辺を2回評価し、snapshotを共有する構文ではありません。tuple構文はAST依存なので今回の推奨例へ含めていません。

## 計算量・使い分け

m個のtargetでは右辺の評価も最大m回で、通常の代入・所有権の費用がかかります。普通のvar宣言が十分ならNim標準構文を優先します。

[既存APIの使用例](../../guide/api_examples.html) · [バージョンの検証範囲](../../guide/version_compatibility.html)
