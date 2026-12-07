# 床関数のべき和（旧実装）

xのべきと床関数のべきの積を区間で総和する旧実装。通常のimportはコンパイル未対応。

## コンパイル失敗の再現

> **既知の不具合の再現** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。

```nim
import atcoder/extra/math/floor_sum_general

let counts = floor_sum_of_linear_polynomial[int, 0, 1, int](0..3, 2, 1, 3)
doAssert counts[0][1] == 4
```

## 仕様と使い分け

`floor_sum_of_linear_polynomial` は各i,jについて `x^i floor((ax+b)/m)^j` を区間で足す設計です。mを正にし、積ax+bが中間整数型に収まることを前提とします。ユークリッド型の縮約とモノイド累乗を使いますが、通常のimportでは `Int128` の解決に3版で失敗したため、動作例と計算量の確証は保留です。一次の床関数の和だけなら [floor_sum](../../math.html) を使えます。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [標準のfloor_sum](../../math.html)
