# zlib・gzipデータの展開

zlibまたはgzipのバイト列をzlibライブラリで展開する。

## 制約の再現

> **外部依存・環境制約** libz.so.1が必要です。検証用macOSではロードに失敗しました。 3版とも実行PASSに含めていません。

```nim
import atcoder/extra/other/uncompress

let compressed = "\x78\x9c\x4b\x4c\x4a\x06\x00\x02\x4d\x01\x27"
doAssert uncompress(compressed) == "abc"
```

## 仕様と使い分け

`uncompress` は圧縮バイト列と長さ、または文字列を受け取ります。戻り値は展開済みのバイト列です。zlibが入力を読みながら、出力バッファを必要に応じて倍増します。時間は圧縮入力と展開した出力の量に依存し、メモリは展開量に比例します。現行コードは `libz.so.1` を指定しており、macOSではコンパイル後のロードが3版とも失敗しました。

圧縮解除の例には対応する共有ライブラリが必要です。 [導入手順](../../guide/installation.html)
