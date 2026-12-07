# 行列の特性多項式

正方行列 A に対して、特性多項式 det(xI − A) の係数を次数の小さい順に求めます。下の例では x² − 5x − 2 になります。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/[matrix, characteristic_polynomial]

type Mint = modint998244353
type M = DynamicMatrixType(Mint)
let a = M.init([[1, 2], [3, 4]])
doAssert a.characteristicPolynomial() == @[Mint(-2), Mint(-5), Mint(1)]
```

## APIと制約

`characteristicPolynomial(A)` は N×N の静的または動的行列を受け取り、N+1 個の係数を返します。最高次の係数は 1 です。0×0 行列では定数多項式 1 を返します。入力は変更しません。

非零ピボットを逆元で割るため、係数には体の演算が必要です。整数行列や任意の合成数を法とする Modint をそのまま渡す用途には向きません。素数法の Modint を使うと、その法での正確な係数を得られます。

行列のコピーと Hessenberg 形への変換、係数の漸化式に、係数演算 O(N³)、追加領域 O(N²) を使います。係数が要らず行列式だけを求めるなら、[Matrix の determinant](matrix.html)を使います。

[Library Checker: Characteristic Polynomial](https://judge.yosupo.jp/problem/characteristic_polynomial)
