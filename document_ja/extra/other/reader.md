# 整数・実数・文字列の逐次入出力（Reader）

> v0.5.3ではFile入力の最後のトークンの後に改行または空白が必要です。

標準入力やファイルから、区切り文字で分けたトークンを一つずつ読みます。`nextInt`、`nextFloat`、`nextString` で読み取る型を選べます。標準出力には、値を区切って書く `print` と `print0` も用意しています。

## 最小例

> **入力・実行環境** 例の入力はコード内の文字列です。 一括実行検証では対象外です。

```nim
import std/streams
import atcoder/extra/other/reader

let input = newStringStream(" -42 word 2.5 ")
doAssert input.nextInt() == -42
doAssert input.nextString() == "word"
doAssert input.nextFloat() == 2.5
input.close()
```

## 仕様と前提


StreamではreadCharがEOFでNULを返します。最後のトークンは読み取れ、トークン前にEOFへ達した場合はEOFErrorを送出します。print0にseqを渡すと、各要素を既存の文字列表現で出力し、空白でつなぎます。対話入力のFileについては [interactive_reader](interactive_reader.html) を参照してください。

トークン読み取りは、読み飛ばす区切りとトークンの長さに比例します。`print0` は区切りを指定でき、末尾に改行を付けて書き込んだ文字列を返します。
