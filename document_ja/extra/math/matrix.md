# matrix

行列積、冪、体上での行列式・逆行列を扱います。

## 最小実行例

```nim
import atcoder/modint
import atcoder/extra/math/matrix
type M = StaticMatrixType(modint998244353)
let a = M.init([[1, 1], [1, 0]])
let v = M.initVector([1, 0])
doAssert ((a ^ 10) * v)[1] == 55
```

## 前提条件・使い分け

`StaticMatrixType`／`DynamicMatrixType` で係数型を選び、`init` で構築します。行列積は内寸を揃え、冪は正方行列と非負指数が必要です。密な n×n 行列の冪は O(n³ log k)。`inv` は可逆な体上の行列に使います。v0.5.3では例に示す同等の行列・ベクトル積を使用してください。[畳み込み・FPSガイド](../../guide/polynomials.html)

## 行列の累乗をベクトルに作用させる

`pow(A, k, v)` は、正方行列 `A`、非負整数の指数 `k`、列数に対応するベクトル `v` を受け取ります。係数の積の順序を保ち、`A^k * v` を返します。`k = 0` では `v` の値を返します。両入力を変更しません。密行列の二乗には O(n³ log k)、ベクトルとの積には1回 O(n²) で最大 O(log k) 回を要します。ベクトルの置き換えは積の評価が終わってから行います。

上の例では `doAssert a.pow(10, v)[1] == 55` と書けます。正式性能と実ジャッジは未確認です。

積を局所的な一時値に受けることで、対応処理系で入力の寿命を保ちます。数学的に正しい自己参照代入でもNim 1.6.20のARC・ORCは積が読む前に旧バッファを解放する場合があります。積を計算してから結果を移動するため、ベクトル全体の追加コピーは生じません。

[Matrix[FPS]の完全例](matrix_fps_walks.html)

空の行集合を渡すと0×0行列になります。0×NやN×0は `M.init(rows, cols)` で寸法を指定してください。
