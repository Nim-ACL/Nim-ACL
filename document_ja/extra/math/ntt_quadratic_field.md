# 二次拡大係数の数論変換（NTT）

剰余係数の a+b√d を並べた一次元の列を扱います。変換は a と b を別々に基礎の剰余型で行います。二次元配列を行と列に沿って変換する [2D NTT](fft2d.html) とは入力が異なります。

## 最小例

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]

type E = QF[modint998244353, 3]
let a = @[E.init(1, 1), E.init(1)]
let b = @[E.init(1, -1), E.init(2)]
let values = multiply_naive(a, b)
let expected = @[E.init(-2), E.init(3, 1), E.init(2)]
doAssert values.len == expected.len
for i in 0..<values.len:
  doAssert values[i].a == expected[i].a and values[i].b == expected[i].b
```

## 使い方と前提

非空の短い列には `multiply_naive` を使えます。時間 O(nm)、出力長 n+m−1 です。低水準の `inplace_fft` と `inplace_ifft` は非空かつ長さ L が二の冪の列を対象とします。基礎の剰余型がその長さの単位根を持つ必要があります。逆変換後は L で割って正規化します。時間 O(L log L)、作業領域 O(L) です。

Nim 2.2.4／2.2.10 で掲載例を確認済みです。現在の実装では `ifft` が逆変換に余分な引数を渡すため、`multiply_fft` とそれを参照する `multiply` はインスタンス化に失敗します。Nim 1.6.20 では基礎の [二次拡大の元](quadratic_field.html) の型解決に失敗します。
