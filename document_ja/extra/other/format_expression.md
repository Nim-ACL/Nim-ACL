# 数式風の文字列をtokenへ分割

数式風の文字列を分割し、隣り合う項へ暗黙の積を補います。

## 最小実行例

```nim
import atcoder/extra/other/format_expression
doAssert formatExpression("2x+3(y-1)") == @["2", "*", "x", "+", "3", "*", "(", "y", "-", "1", ")"]
doAssert formatExpression("") == newSeq[string]()
```

## 推奨API

`formatExpression(text):seq[string]`は数値を評価せずtoken列を返します。空白と+-*/^()を区切りとして扱い、2xのような数字prefixを分けて*を追加します。

## 前提条件・注意

一般の式parserではありません。小数・指数表記・関数呼出し・Unicodeの字句規則・構文妥当性を保証しません。例えば関数名と括弧の隣接も積として扱い得ます。返却文字列をそのまま安全な実行コードとみなさないでください。

## 計算量・使い分け

入力長Lに対し文字列・tokenの確保を含めて概ねO(L)時間・O(L)領域。数式表示など限定した入力書式の前処理として使います。

[既存APIの使用例](../../guide/api_examples.html) · [バージョンの検証範囲](../../guide/version_compatibility.html)
