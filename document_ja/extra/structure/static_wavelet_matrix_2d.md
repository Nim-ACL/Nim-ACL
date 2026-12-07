# 二次元点集合の個数・順序統計

静的な整数座標の点集合に対して、矩形内の点数、x範囲内のy座標のk番目を求めます。同じ座標の点も別の要素として数えます。重み和を求めるAPIではありません。

## 最小例

```nim
import atcoder/extra/structure/static_wavelet_matrix_2d
let points = @[(x:1,y:2),(x:1,y:2),(x:3,y: -4)]
let table=initStaticWaveletMatrix2D(points)
doAssert table.pointCount()==3
doAssert table.rangeFreq(0,3,0,4)==2
doAssert table.kthSmallest(0,4,0)== -4
# k is zero-based; selection uses only the x interval.
doAssert table.kthLargest(0,4,1)==2
let empty=initStaticWaveletMatrix2D(newSeq[tuple[x:int,y:int]]())
doAssert empty.pointCount()==0 and empty.rangeFreq(-10,10,-10,10)==0
```

## 推奨API

| API | 意味 |
| --- | --- |
| `initStaticWaveletMatrix2D(points)` | `(x:int,y:int)` のopenArrayから構築 |
| `pointCount()` | 重複を含む点数 |
| `rangeFreq(xBegin,xEnd,yBegin,yEnd)` | 半開矩形内の点数 |
| `kthSmallest(xBegin,xEnd,k)` | x範囲内のyの小さい方からk番目 |
| `kthLargest(xBegin,xEnd,k)` | 同じy列の大きい方からk番目 |

`k` は0始まりで、x範囲内の点数未満でなければなりません。順序統計の関数にy範囲の条件はありません。xとyの端点はそれぞれ昇順、範囲は左閉右開です。空集合の個数問い合わせは0ですが、空範囲のk番目は契約外です。座標は負の値も扱い、内部で圧縮します。点の追加・削除・更新はできません。

## 実装と計算量

x順の点列と、yのCompressedWaveletMatrixを保持します。現在のrank用bit数Bは `sizeof(int)*8-1` です。構築 $O(N\log(N+2)+BN)$、記憶量は上界として $O(B(N+1))$、個数・k番目の問い合わせは $O(\log(N+2)+B)$ です。実際のbit列はブロック化されていますが、公開の設定可能なBを持つAPIではありません。`pointCount()` は $O(1)$ です。入力点はコピーしてsortし、入力列を変更しません。

## 使い分け・検証

重み付きの和は [StaticRectangleSum](static_rectangle_sum.html)、単なる密な格子上の個数は二次元累積和、一次元列の順序統計は [WaveletMatrix](wavelet_matrix.html) を選びます。矩形のx範囲とyの順位を混同しないでください。

関連回帰は `tests/extra/structure/static_wavelet_matrix_2d_contract.nim` です。最小例では重複・負座標・空集合を確認します。既存の大きなoracleの結果はソースと条件が一致する範囲で再利用し、最小例の成功を全構成の再認証とは扱いません。
