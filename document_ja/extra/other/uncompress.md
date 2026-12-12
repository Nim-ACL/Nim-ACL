# zlib・gzipデータの展開

zlibまたはgzipのバイト列をzlibライブラリで展開する。

## 使用例

> **外部依存・環境制約** libz.so.1が必要です。検証用macOSではロードに失敗しました。 3版とも実行PASSに含めていません。

```nim
import atcoder/extra/other/uncompress

let compressed = "\x78\x9c\x4b\x4c\x4a\x06\x00\x02\x4d\x01\x27"
doAssert uncompress(compressed) == "abc"
```

## 仕様と使い分け

`uncompress` は圧縮バイト列と長さ、または文字列を受け取ります。戻り値は展開済みのバイト列です。zlibが入力を読みながら、出力バッファを必要に応じて倍増します。時間は圧縮入力と展開した出力の量に依存し、メモリは展開量に比例します。macOSではシステムの `libz.1.dylib` を読み込みます。他の環境では従来の `libz.so.1` の指定を使用します。実行時に対応するzlibが必要です。
