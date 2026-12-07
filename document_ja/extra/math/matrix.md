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

`StaticMatrixType`／`DynamicMatrixType` で係数型を選び、`init` で構築します。行列積は内寸を揃え、冪は正方行列と非負指数が必要です。密な n×n 行列の冪は O(n³ log k)。`inv` は可逆な体上の行列に使います。v0.5.3では `tryInv` とベクトル付き `pow` は利用できません。積だけが欲しい場合は上の `(a ^ k) * v` を使います。[畳み込み・FPSガイド](../../guide/polynomials.html)
