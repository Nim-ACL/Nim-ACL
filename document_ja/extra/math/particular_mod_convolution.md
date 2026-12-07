# 単一modのNTT backend

ACLのbutterflyとconvolutionを、FPSのfft/ifft/dotという入口へ接続します。通常の利用は[ntt](ntt.html)またはconvolutionを推奨し、この型はbackendの明示指定に使います。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/particular_mod_convolution
type Mint = modint998244353
let a = @[Mint(1), Mint(2), Mint(0), Mint(0)]
let b = @[Mint(3), Mint(4), Mint(0), Mint(0)]
let transformed = ParticularModConvolution.dot(
  ParticularModConvolution.fft(a), ParticularModConvolution.fft(b))
doAssert ParticularModConvolution.ifft(transformed) == @[Mint(3), Mint(10), Mint(8), Mint(0)]

```

`fft` / `inplace_fft`はforward変換、`ifft` / `inplace_ifft`は逆変換と長さの逆数による正規化です。`dot`は対応する変換領域の要素積、`inplace_partial_dot`は指定Sliceだけを書き換えます。入力には対応する2冪長を用い、backend間の変換結果を混ぜません。これらraw変換はpaddingしません。逆変換には長さが可逆である必要があります。

`convolution(type,a,b)`はACLのconvolutionへ委譲します。`ntt_doubling`は変換長を2倍へ伸ばし、拡張先の単位根も必要です。標準の998244353では2^23までのNTT長が使えます。合成数や任意のmodへ一般化したbackendではありません。

長さLの変換はO(L log L)時間・O(L)出力/作業領域、要素積はO(L)。aliasしたseqや参照要素の独立cloneを付加するAPIではなく、現在のNimの値・所有権規則に従います。
