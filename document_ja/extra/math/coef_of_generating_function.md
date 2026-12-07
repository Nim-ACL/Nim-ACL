# 有理型母関数の係数：Bostan–Mori

## 何ができるか

有理型母関数 P(x)/Q(x) の一つの係数を、添字を半分にしながら求めます。
長い線形漸化式の遠い項に使えます。全prefixを計算するFPSのinvとは用途が異なります。

## 最小限の使用例

```nim
import atcoder/extra/math/[fps, coef_of_generating_function]
type Mint = modint998244353
let numerator = initFormalPowerSeries[Mint](@[0, 1])
let denominator = initFormalPowerSeries[Mint](@[1, -1, -1])
let fibonacci = numerator // denominator
doAssert fibonacci[10] == Mint(55)
```

## 推奨API

| API | 意味 |
|---|---|
| `P // Q` | 分子・分母を持つ `RationalFormalPowerSeries[T]` を構築 |
| `r[k]` | 0始まりの第k係数。kは非負でintに収まること |
| `r.num`, `r.den` | 公開されている分子・分母の係数seq |
| `r+s`, `r*s` | 有理式の加算・乗算。自動約分はしない |

既存名とimport経路を使います。新しいBostan–Moriの別名やwrapperは不要です。

## 仕様・前提条件・計算量

係数演算は可換な体として整合し、既存のFieldElemの構文条件も満たす必要があります。
分母は非空、定数項が可逆であることが必要です。
例は素数Modintと既存NTT backendを使います。NTT長や対応modの制約も引き継ぎます。

漸化式 `a[n] = c[0]*a[n-1] + ... + c[d-1]*a[n-d]` には、
Qを `[1,-c[0],...,-c[d-1]]`、Pの先頭d係数を `(a*Q).pre(d)` として使います。
これは係数の構成方法で、全aを先に生成する必要はありません。指定次数dは上限でよく、
実際の最短次数でなくても構いません。Pはd項、Qはd+1項という保存長を維持します。

この真分数の保存形では、一回の乗算の費用をM(d)として O(M(d) log(k+2)) 時間、
O(d) の作業領域です。係数型・畳み込みの一時領域は別途必要です。
非真分数には既存の多項式除算処理が入り、その費用が追加されます。
公開seqを書き換えれば有理式も変わります。参照型係数のdeep cloneは提供しません。

### 保存済みの未修正問題 FPS-R03

定数分母や、多項式除算後の剰余が空になる有効な有理式では、既存実装が空のP[0]を
参照する場合があります。これは契約外入力とは扱いません。FPS Phase2で正しさを確認した
修正試作は、一括候補の固定性能gate未達により未採用です。今夜は再試行していません。

上の例はP保存長<Q保存長、Q保存長>=2の経路を使います。有限多項式の係数だけなら
通常のseq添字を使い、範囲外を係数0として扱う方が簡潔です。定数分母を1に正規化した
有限多項式へ、この未修正経路を無理に使わないでください。

## 応用例と使い分け

- 小さい添字まで全係数が必要：既存FPSの `inv(n)` や積を使います。
- 漸化式の遠い一項：`(P // Q)[k]` を使います。
- 最初の数項から漸化式を推定：[Berlekamp–Massey](berlekamp_massey.html) を先に使います。
  素数modの体版を合成数modへ無条件に適用しません。
- 行列で状態遷移を表したい：[Matrix](matrix.html) と比較します。

## 講座・練習問題・検証

[線形漸化式の第K項](https://info.atcoder.jp/entry/algorithm_lectures/linearly_recurrent_sequence_kth_term) ·
[Library Checker](https://judge.yosupo.jp/problem/kth_term_of_linearly_recurrent_sequence)

`tests/documentation/rational_recurrence.nim` は素朴な漸化式3,900項と独立したFibonacciの
fast-doublingを使います。既存のFPS-R03再現・採否証跡はそのまま保持します。
