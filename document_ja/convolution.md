# Convolution

畳み込みを行います。数列 $a_0, a_1, \cdots, a_{N - 1}$ と数列 $b_0, b_1, \cdots, b_{M - 1}$ から、長さ $N + M - 1$ の数列

$$c_i = \sum_{j = 0}^i a_j b_{i - j}$$

を計算します。

## 最小実行例

```nim
import atcoder/convolution
import atcoder/modint
type Mint = modint998244353
doAssert convolution(@[1, 2], @[3, 4]) == @[3, 10, 8]
doAssert convolution(@[Mint(1), Mint(2)], @[Mint(3), Mint(4)]) == @[Mint(3), Mint(10), Mint(8)]
doAssert convolution_ll(@[-1, 2], @[3, 4]) == @[-3, 2, 8]
```

## convolution

```nim
(1) convolution[T: SomeInteger](a, b: seq[T], M: static[uint] = 998244353): seq[T]
(2) convolution[Mint: FiniteFieldElem](a, b: seq[Mint]): seq[Mint]
```

畳み込みを $\bmod m$ で計算します。$a, b$ の少なくとも一方が空配列の場合は空配列を返します。

**@{keyword.constraints}**

- $2 \leq m \leq 2 \times 10^9$
- $\mathrm{m}$ は素数
- $2^c | (\mathrm{m} - 1)$ かつ $|a| + |b| - 1 \leq 2^c$ なる $c$ が存在する
- (1) `T`は`int, uint, ll, ull`

**@{keyword.complexity}**

$n = |a| + |b|$ として

- $O(n\log{n} + \log{\mathrm{mod}})$

静的Modint 998244353では、C++バックエンドがLinux AMD64でCPUとOSのベクトル状態に対応する場合はAVX2、macOS ARM64ではNEONを選択します。条件を満たさない場合はスカラー経路を使います。ライブラリ全体へのSIMD用フラグは不要です。高速経路の対象は128から $2^{23}$ までの2冪の変換長です。変換順序、逆変換の正規化、畳み込みの短辺60の切替条件は従来どおりです。

## convolution_ll

```nim
convolution_ll(a:seq[int], b:seq[int]):seq[int]
```

畳み込みを計算します。$a, b$ の少なくとも一方が空配列の場合は空配列を返します。

**@{keyword.constraints}**

- $|a| + |b| - 1 \leq 2^{24}$
- 畳み込んだ後の配列の要素が全て`ll`に収まる

**@{keyword.complexity}**

$n = |a| + |b|$ として

- $O(n\log{n})$

## @{keyword.examples}

下の2例は同じ問題に対する実装です。整数列の例は既定の法998244353を使い、Modint列の例は係数型で同じ法を指定します。

@{example.convolution_int_practice}

@{example.convolution_practice}

## FFT 積と入力の所有権

`convolution_fft(a, b)` は係数列を受け取り、積の係数列を返します。入力の内容と長さは、同一のバッファを共有する場合も変化しません。出力長以上の最小の二の冪を L とすると、法は長さ L の NTT をサポートする必要があり、時間 O(L log L)、追加領域 O(L) です。明示的な in-place 変換は渡された列を更新します。正式性能と実ジャッジは未確認です。

```nim
import atcoder/[convolution, modint]

type Mint = modint998244353
let a = @[Mint.init(1), Mint.init(2)]
doAssert convolution_fft(a, a) == @[Mint.init(1), Mint.init(4), Mint.init(4)]
doAssert a == @[Mint.init(1), Mint.init(2)]
```
