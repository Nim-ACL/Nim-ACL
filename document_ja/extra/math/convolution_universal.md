# 係数型を拡張できる畳み込み

2べき根を供給できる係数型で数列を畳み込みます。整数列の入口では法を指定できます。

## 使用例

```nim
import atcoder/extra/math/convolution_universal

let c = convolution(@[1, 2], @[3, 4])
doAssert c == @[3, 10, 8]
```

タグ v0.5.3 では、この単独 import は型解決に失敗します。

## 仕様と使い分け

`convolution` は係数型の `get_pow2_root` を使います。短い入力では直接積 O(nm)、長い入力では変換長 L の数論変換 O(L log L) を使います。整数の既定の法は 998244353 です。

[標準Convolution](../../convolution.html)、Convolution Int128、ParticularMod、ArbitraryMod と併用する場合は通常 import または Expander の bundle を使用します。plain・embed はモジュール境界を失うため、標準版と Universal の公開名が衝突します。
