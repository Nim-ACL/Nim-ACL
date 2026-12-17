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

Nim 2.2.4／2.2.10 で掲載例を確認済みです。`ifft(spectrum, E)` は正規化前の逆変換を返すため、往復変換の結果は入力のL倍です。`multiply_fft` は内部で正規化します。plain/embedには依存モジュール展開時の既存の `get_pow2_root` 衝突が残ります。通常importとbundleで逆変換の回帰を確認しています。

## 順変換と逆変換

```nim
import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]

type Quad = QF[modint998244353, 5]
let input = @[Quad.init(2, 3), Quad.init(4, 5)]
let restored = input.fft().ifft(Quad)
doAssert restored == @[Quad.init(4, 6), Quad.init(8, 10)]
```

fft_doublingとinplace_fft_doublingは、長さLの非空の変換を、係数の後ろにゼロを補った長さ2Lの変換へ拡張します。基礎法には長さ2Lの変換の台が必要です。逆変換を正規化してから追加の周波数成分を求めます。時間はO(L log L)、一時領域はO(L)です。plain・embedのget_pow2_rootの既存衝突は残ります。

## 使用例 — 倍長化

```nim
import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]
type Coeff = QF[modint998244353, 5]
let inputValues = @[Coeff.init(1, 2), Coeff.init(3, 4)]
let extended = fft_doubling(fft(inputValues))
doAssert extended == fft(inputValues & @[Coeff.init(0), Coeff.init(0)])
```

## FFT 積と入力の所有権

`multiply_fft(a, b)` は係数列を受け取り、積の係数列を返します。入力の内容と長さは、同一のバッファを共有する場合も変化しません。出力長以上の最小の二の冪を L とすると、法は長さ L の NTT をサポートする必要があり、時間 O(L log L)、追加領域 O(L) です。明示的な in-place 変換は渡された列を更新します。正式性能と実ジャッジは未確認です。

## 空の入力と零多項式

`multiply(a, b)`、`multiply_naive(a, b)`、`multiply_fft(a, b)` は係数列を受け取ります。どちらかが空なら空列を返します。両方が非空なら係数列の長さは常に `a.len + b.len - 1` です。全係数が零でも、この長さを保持します。空入力の時間は O(1) です。


```nim
import atcoder/modint
import atcoder/extra/math/[quadratic_field, ntt_quadratic_field]

type Q = QF[modint998244353, 5]
let empty = newSeq[Q]()
let zeros = @[Q.init(0), Q.init(0)]
let a = @[Q.init(2), Q.init(3)]
doAssert multiply(empty, a).len == 0
doAssert multiply(zeros, a) == @[Q.init(0), Q.init(0), Q.init(0)]
```

正式性能と実ジャッジは未確認です。

## 点ごとの積と混合import

`dot` と `inplace_partial_dot` には同じ二次拡大係数型のスペクトル二本と、その係数型を指定します。長さは一致させ、部分更新範囲は有効な添字に収めてください。`dot` は長さLの結果列を一つ確保し、入力を変更しません。部分積は第1引数の指定範囲だけを更新します。計算量は処理する要素数に比例します。通常NTTと同時にimportできます。
