# FPS向けNTT backendの選択

FiniteFieldElem係数に対して、nttの具体的なbackendを選ぶ入口です。通常の積は`multiply(a,b)`、FPSの高度演算用にはfft/ifft/dotを提供します。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/ntt
type Mint = modint998244353
let a = @[Mint(1), Mint(2)]
let b = @[Mint(3), Mint(4)]
doAssert multiply(a, b) == @[Mint(3), Mint(10), Mint(8)]

```

`get_fft_type(T)`はstatic modでmod-1が2^20以上の2冪を因子に持つ場合にParticularModConvolution、それ以外にArbitraryModConvolutionを選びます。この条件だけでmodの素数性や任意長での変換可能性を保証するものではありません。FiniteFieldElemも構造的な型制約です。

`fft(seq)` / `ifft(transformed,T)`、`dot(a,b,T)`、`inplace_partial_dot(a,b,slice,T)`は内部の低level APIです。同じbackend・長さ・変換形式を使い、raw変換には適切な2冪長と単位根が必要です。raw fftは自動paddingする畳み込みAPIではありません。`fft_doubling`は現在の変換を倍長へ拡張するbackend向け処理です。

通常の積では非空入力と、n+m-1を覆う変換長がbackendに対応することを確認します。低level入口の空列対応は統一されていないので、空の畳み込みには明示guardまたはACLのconvolutionを使ってください。一般mod経路は3素数CRTの復元範囲も制約です。サイズLのNTTはO(L log L)時間・O(L)領域、CRT経路は3変換の定数倍。float用はfft、Modint用のまとめた入口は[fps](fps.html)です。

## 点ごとの積と混合import

直接NTTの列とCRTの三列のスペクトルは、いずれも係数型 `T` の既存providerを使用します。`fft` の出力と同じ係数型を指定してください。点ごとの積は長さLに対してO(L)係数演算です。`dot` は入力を変更せず結果を返し、`inplace_partial_dot` は第1引数の指定範囲だけを更新します。二次拡大係数のNTTと同時にimportできます。plain・embedで平坦化した場合には補助名の衝突が残ります。
