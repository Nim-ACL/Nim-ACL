# 特性多項式による行列累乗の作用

特性多項式で x^k を剰余化し、A^k b を求めます。係数列だけを受け取る一般的なkitamasa APIとは引数が異なります。

## 既知の失敗を再現する

> **既知の不具合の再現** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。 小規模な漸化式には [行列累乗](matrix.html) を使えます。

```nim
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
import atcoder/extra/math/[matrix, kitamasa]
type Mat = DynamicMatrixType(Mint)
let a = Mat.init([[1, 1], [1, 0]])
let b = Mat.initVector([1, 0])
doAssert a.kitamasa(b, 10) == Mat.initVector([89, 55])
doAssert a.kitamasa(b, 0) == b
```

このFibonacci対照はNim 2.2.10のORC・checked構成で期待値と一致しません。行列累乗の作用が必要な場合は [Matrix](matrix.html) の例を参照してください。

## 推奨API

`A.kitamasa(b,k)` を使い、Aはn×nのMatrix、bは長さnのVector、kは非負intです。現実装はa[1]を書き込むためn>=2が必要です。n=0/1を自動処理するAPIではありません。

## 前提条件・注意

既存Matrix/特性多項式/多項式剰余を再利用し、例はModint上の行列です。非零pivotの逆元等が必要なので、行列積だけに十分な一般semiringとは区別します。入力行列とvectorを変更しません。

## 計算量・使い分け

密行列の特性多項式と結果合成にO(n³)、多項式べきにO(M(n) log k)、追加領域O(n²)。公開版の `(A ^ k) * b` はより弱い代数条件で自然に使えるため、用途に応じて比較し、速度優位を仮定しません。

[畳み込み・FPS・線形漸化式のガイド](../../guide/polynomials.html) · [検証問題との対応](../../guide/library_checker_coverage.html)

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [Matrix](matrix.html)
