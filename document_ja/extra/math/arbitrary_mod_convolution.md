# 3素数CRTによるModint畳み込み

対象modで直接NTTできない場合に、167772161・469762049・754974721の3素数へ移して積を求め、Garner法で対象modへ戻します。Modint係数が対象で、一般の任意環の畳み込みではありません。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/arbitrary_mod_convolution
type Mint = modint1000000007
let a = @[Mint(1), Mint(2)]
let b = @[Mint(3), Mint(4)]
doAssert ArbitraryModConvolution.convolution(a, b) == @[Mint(3), Mint(10), Mint(8)]

```

`ArbitraryModConvolution.convolution(a,b)`が全積の入口です。`fft(type,a)`は3本の変換列のtupleを返し、`dot`、`inplace_partial_dot`、`ifft[T](...,deg)`でその表現を操作します。`ArbitraryModFFTElem`は3剰余の要素型です。低levelでは同じ長さ・形式を使い、raw変換には適切なpaddingを事前に行います。

convolutionには非空入力を渡してください。現実装は空の積の結果長を正規化するguardを持ちません。共通のNTT長上限は2^24です。係数を非負代表値として持ち上げた整数畳み込みが3素数の積から一意に復元できる範囲であること、uint中間演算が収まることを確認します。対象modが何でも無制限の係数・長さに対応する意味ではありません。

必要変換長LについてO(L log L)時間・O(L)領域、単一mod方式の定数倍です。直接対応modならParticularModConvolution、通常のFPSには[ntt](ntt.html)の選択を利用できます。
