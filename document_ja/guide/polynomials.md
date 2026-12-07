# 畳み込み・FPS・線形漸化式

## 目的から選ぶ

| 目的 | ライブラリ | 選ぶ条件 |
|---|---|---|
| 係数列の積 | [Convolution](../convolution.html) | 対応modとNTT長の条件を確認。 |
| 形式的冪級数の逆数・指数等 | [FPS](../extra/math/fps.html) | 必要精度と定数項条件を明示する。 |
| 既知漸化式の遠い項 | [Bostan–Mori型の係数抽出](../extra/math/coef_of_generating_function.html) | 次数と係数体の条件を確認。 |
| 列から最短線形漸化式を復元 | [Berlekamp-Massey](../extra/math/berlekamp_massey.html) | 有限体上の通常版を合成数modへそのまま使わない。 |
| 小さい遷移行列の累乗 | [Matrix](../extra/math/matrix.html) | (A ^ k) * vで必要な列vectorだけを求める。 |

## 前提条件と使い分け

FPSは係数列だけでなく、求めたい精度を伴う計算です。末尾の零の削除と指定精度の切り詰めは異なります。多項式除算と形式的除算の契約を混同しないでください。FPS divModの不採用候補は統合されていません。

## 使用例と詳細仕様

各リンク先の最小例・型指定・計算量を参照してください。

[ライブラリ索引](../index.html)

## prefix全体と遠い一項を区別する

先頭n項が必要なら既存の `f.inv(n)` 等を使い、必要な係数数を明示します。
次数dの漸化式から遠い第k項だけが必要なら、既存の
[`(P // Q)[k]`](../extra/math/coef_of_generating_function.html)を選べます。
Matrixの `(A ^ k) * v` は、小さい状態遷移や半環上の演算で比較対象になります。

[Berlekamp–Massey](../extra/math/berlekamp_massey.html)は有限prefixと整合する漸化式を求めます。
その漸化式が未知の全項にも成り立つことは、問題の構造から別途保証してください。
有理FPSの定数分母・空剰余は保存済みの未修正問題FPS-R03であり、今回再試行していません。
詳細ページの安全な使用例と既知の制限を区別して使ってください。

## 係数と精度から畳み込みを選ぶ

| 欲しい積 | 選択 | 確認すること |
|---|---|---|
| 一次元の剰余 | [Convolution](../convolution.html) | NTT経路では法が変換長に対応すること。整数を渡す入口も出力は剰余。 |
| 符号付き整数の正確な係数 | [convolution_ll](../convolution.html) | 真の係数が符号付き64ビット範囲に収まること。 |
| 浮動小数点での変換 | [FFT](../extra/math/fft.html) | 変換や丸めに誤差がある。厳密な整数結果が必要なら値域を確認して整数版を使う。 |
| 格子や二変数多項式 | [二次元畳み込み](../extra/math/fft2d.html) | 入力は行×列の係数表。剰余上で積を求める。 |

128ビット出力の[整数畳み込み](../extra/math/convolution_int128.html)には現行統合版で誤答が確認されています。独立修正候補を検証中です。

```nim
import atcoder/[convolution, modint]

let a = @[2, 3]
let b = @[4, 5]
doAssert convolution(a, b, 998244353'u) == @[8, 22, 15]
doAssert convolution_ll(a, b) == @[8, 22, 15]
```

小さな素数でも、現行の整数入力版はNTTの実体化が必要です。例えば法7ではバタフライの定数が生成できません。
