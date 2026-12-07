# Min-Plus Convolution

二列から、添字の和がkになる要素の和の最小値を求めます。通常の畳み込みの「積を足す」とは演算が異なり、NTTへ置き換える機能ではありません。

```text
answer[k] = min(a[i] + b[j])  (i+j=k)
```

## 最小実行例

```nim
import atcoder/extra/math/min_plus_convolution
let convex = @[0'i64,1,4]
let arbitrary = @[3'i64,0]
let expected = @[3'i64,0,1,4]
doAssert minPlusConvolutionConvexArbitrary(convex, arbitrary) == expected
doAssert minPlusConvolutionArbitraryConvex(arbitrary, convex) == expected
doAssert minPlusConvolution(convex, arbitrary) == expected
```

## 推奨API

- `minPlusConvolution(a,b)` は任意の二列を二重ループで処理します。
- `minPlusConvolutionConvexArbitrary(convex,arbitrary)` は第1引数が離散凸である場合の高速版です。
- `minPlusConvolutionArbitraryConvex(arbitrary,convex)` は第2引数が凸の場合の入口です。既存の第1引数版へ引数を交換して委譲します。

いずれも `openArray[int64]` を受け、長さn+m-1の新しい `seq[int64]` を返します。入力は変更しません。どちらかが空なら、凸性検査より先に空列を返します。

## 前提条件と例外

凸列は隣接差分が広義単調増加する列です。値自体は増加していなくても構いません。高速版は両方の入力が非空で凸性条件を満たさないと `ValueError` を送出します。

**候補の和だけでなく、凸性を調べる隣接差分もint64に収めます。** 長さの和もintへ収めて確保できる範囲にします。負値は使えますが、無限大を表す大きな整数を特別扱いする処理はありません。番兵を使うときも通常の加減算でoverflowしない必要があります。

## 計算量と使い分け

nを凸列、mを任意列の長さとすると、第1引数凸版は O(m log(n+m)+n+m) 時間、出力を含め O(n+m) 領域です。第2引数凸版は対応する引数の役割を入れ替えます。一般版は O(nm) 時間、O(n+m) の出力領域です。

凸性がないのに高速版を使わないでください。[Monotone Minima](../dp/monotone_minima.html)は、より一般的な単調な最適位置を利用する行最小値の道具です。通常の係数畳み込みは[Convolution](../../convolution.html)を使います。

## 検証

上例、空入力と凸性例外、200個の小さい入力を独立した添字対の全探索と比較します。Nim 1.6.20/2.2.4/2.2.10のC++/refc/checkedを対象とし、既存本体を変更しません。すべての整数境界や任意の係数環への一般化を認証する例ではありません。
