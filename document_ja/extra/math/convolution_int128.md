# 整数畳み込みの128ビット出力

`convolution_int128` は通常の整数列を受け取り、3つの法での畳み込みを合わせて `seq[Int128]` を返す実装です。入力は任意の128ビット整数列ではありません。

## 誤答の再現

> この例はv0.5.3で誤答を再現し、[master の修正コミット](https://github.com/Nim-ACL/Nim-ACL/commit/81e8f9c477d4f0455ade439fd51d9d7fa9ac3af4)では正答します。

```nim
import atcoder/extra/math/convolution_int128
import atcoder/extra/numeric/int128

let c = convolution_int128(@[2, 3], @[4, 5])
echo c

doAssert c == @[toInt128(8), toInt128(22), toInt128(15)]
```

## 仕様と使い分け

空入力では空列を返します。非空の場合は3回の畳み込みと出力長に比例する復元処理を行います。結果が符号付き64ビット範囲に収まるなら [convolution_ll](../../convolution.html) を使えます。

## 修正候補の保証範囲

修正版が扱える真の係数の範囲は、三つの法の積をMとして −⌊M/2⌋〜⌊M/2⌋ です。Mは59501818244292734739283969です。Int128の全範囲とは異なります。非負入力でも、真の係数が上限を超える場合には負の代表元を返し得ます。係数が範囲内かは復元結果から検出できません。各入力の絶対値上限をA、Bとしたとき、短い方の長さにAとBを掛けた値が⌊M/2⌋以下なら十分です。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [標準畳み込み](../../convolution.html)
