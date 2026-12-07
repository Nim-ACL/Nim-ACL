# AND・OR畳み込み

添字のbitwise AND/ORでまとめた積和を求めます。通常の添字和の畳み込みとは異なります。

## 最小実行例

```nim
import atcoder/extra/math/bitwise_convolution
let a = @[1, 2, 3, 4]
let b = @[2, 0, 1, 5]
var expectedAnd, expectedOr = newSeq[int](4)
for i in 0 ..< 4:
  for j in 0 ..< 4:
    expectedAnd[i and j] += a[i] * b[j]
    expectedOr[i or j] += a[i] * b[j]
doAssert AndConvolution(a, b) == expectedAnd
doAssert OrConvolution(a, b) == expectedOr
doAssert a == @[1, 2, 3, 4] and b == @[2, 0, 1, 5]
```

## 推奨API

`AndConvolution(a,b)` は出力kへ i and j=k の積を加え、`OrConvolution(a,b)` は i or j=k の積を加えます。長さnのseqを2本渡し、長さnのseqを返します。

## 前提条件・注意

nは2冪、または両入力が空であること。サイズの一致だけがassertされ、2冪条件の検査はありません。加算・減算・積が閉じ、加法が可換で積が分配する係数を使います。除算は使いませんが逆変換には減算が必要なので、一般のsemiringではありません。整数の中間値は型に収まる必要があります。入力をコピーして変換し、元のseqは変更しません。

## 計算量・使い分け

O(n log n)時間、O(n)追加空間。これはAND/ORの2種類で、XORの関数を追加したAPIではありません。

[畳み込み・FPS・線形漸化式のガイド](../../guide/polynomials.html) · [検証問題との対応](../../guide/library_checker_coverage.html)
