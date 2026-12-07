# 係数型を拡張できる畳み込み

2べき根を供給できる係数型で数列を畳み込む。通常の整数入口には型解決の制約がある。

## 既知の失敗を再現する

> **既知の不具合の再現** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。 対応する法での剰余畳み込みは [Convolution](../../convolution.html) を使えます。

```nim
import atcoder/extra/math/convolution_universal

let c = convolution(@[1, 2], @[3, 4])
doAssert c == @[3, 10, 8]
```

Nim 2.2.10ではこの例はコンパイルでき、実行時にモジュール内のassertで停止します。単独実行できる最小例は [標準Convolution](../../convolution.html) を参照してください。

## 仕様と使い分け

`convolution` は係数型の `get_pow2_root` を使い、短い入力では直接積、長い入力では数論変換を使います。長さn,mで直接積O(nm)、変換長LでO(L log L)です。普通の整数列では下の例が3版ともコンパイル時の型制約に失敗しました。この用途では標準の [convolution](../../convolution.html) を選んでください。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [標準畳み込み](../../convolution.html)
