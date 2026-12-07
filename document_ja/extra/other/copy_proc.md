# procへのforwarderを作る

引数0..3個のprocへ転送する、新しいproc値を作ります。

## 最小実行例

```nim
import atcoder/extra/other/copy_proc
proc value(): int = 42
proc add1(a: int): int = a + 1
proc add2(a, b: int): int = a + b
proc add3(a, b, c: int): int = a + b + c
let f0 = copyProc0(value)
let f1 = copyProc1(add1)
let f2 = copyProc2(add2)
let f3 = copyProc3(add3)
doAssert f0() == 42 and f1(4) == 5
doAssert f2(2, 3) == 5 and f3(1, 2, 3) == 6
```

## 推奨API

`copyProc0`, `copyProc1`, `copyProc2`, `copyProc3`を引数個数に応じて使います。返却procは元のprocを呼び、結果を返します。関数のASTや実装本体を複製するAPIではありません。

## 前提条件・注意

closureの環境、参照型payload、外部状態を独立cloneするわけではありません。元の関数式を一度だけ評価して固定する保証もなく、必要なら先にletへ保存してください。通常の引数・返却型・calling conventionの制約を満たす必要があります。

## 計算量・使い分け

wrapper自体は1回の転送です。inline指定があっても、全利用形で間接call・copy・allocationが消える性能認証ではありません。直接呼べるprocを無意味に包む必要はありません。

[既存APIの使用例](../../guide/api_examples.html) · [バージョンの検証範囲](../../guide/version_compatibility.html)
