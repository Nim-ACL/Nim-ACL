# 形式的べき級数のcore

> 先頭に零がある級数の `pow` では旧実装の境界に注意し、精度外へ完全にずれる結果は呼出し側で零列として処理してください。

係数を昇冪順に持つseqとして、形式的べき級数の演算を提供します。典型的なModint用途には[まとめた入口fps](fps.html)もあります。理論の[従来の解説リンク](https://trap.jp/post/1657/)を保持します。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/[ntt, formal_power_series]
type Mint = modint998244353
let f = initFormalPowerSeries[Mint](@[1, -1])
let inverse = f.inv(5)
doAssert inverse == initFormalPowerSeries[Mint](@[1, 1, 1, 1, 1])
doAssert (f * inverse).pre(5) == initFormalPowerSeries[Mint](@[1, 0, 0, 0, 0])

```

## 構築・型・係数

`FormalPowerSeries[T]`、`Poly[T]`、`FPS[T]`は同じseq表現です。`initFormalPowerSeries[T](n)`はn個の零、`initFormalPowerSeries[T](@[...])`または`FormalPowerSeries[T].init(@[...])`は係数列から構築します。coreの数値array constructorには既知の長さ推論制限があるため、`@array`へ変換してください。fps facadeのFはarrayにも対応します。

添字はそのまま次数です。長さは数学的な次数ではなく保存係数数で、末尾零も含みます。`pre(n)`は高々n項へ切るだけ、`resize(n)`は必要なら零埋め、`shrink()`は末尾零の削除です。`shl` / `shr`は非負個の次数shift、`rev(n)`は指定した保存長に揃えて反転します。

## 演算と前提

加減算、積、scalarの乗除、`diff`、`integral`、`eval`を提供します。`/`はFPS除算、`div` / `mod`は多項式の商・剰余です。**同じ意味ではありません。** FPS除算は必要精度での商だけを自動で返すとは限らず、積の長さまで伸びる場合はpreで切ります。逆数だけなら`f.inv(n)`が簡潔です。

`inv(n)`は非空で定数項が可逆、`log(n)`は定数項1、`exp(n)`は定数項0が前提です。`pow(k,n)`は先頭零の次数と指数を考慮して必要な係数を求めます。通常は非負指数、定数項が可逆なら従来の負指数経路もあります。正の精度で指数0は単位列です。`powMod(k,M)`、`gcd`、疎な係数列・式構築の旧APIも維持しています。

素数modでも積分/log/exp/powの分母は可逆である必要があり、通常は要求精度をmod未満にします。FieldElemという構造的な検査は体の公理やmodの素数性を保証しません。多項式除数は非空で最高次係数が可逆、末尾零は正規化して渡します。

**空入力・精度0には演算ごとの既知の境界制限があります。** 必要精度0は呼出側で空seqを返し、exp/sqrtの零は正の必要長へresizeしてください。定数のlogは要求長より短い零列になる場合もあります。定数除数/空剰余の旧既知不具合を修正済みとは扱いません。詳しくは[fpsの係数と精度](fps.html#fps-coefficients)へ。

## backend・費用・使い分け

Modintはntt、float等はfftとcoreを明示importします。適切なfft/ifft/dotがない場合、高度な演算は利用できず、積が素朴計算へ落ちる経路もあります。必要な代数と畳み込みの対応mod・NTT長・CRT条件を確認してください。

保存長nの加減算/微積分/evalはO(n)。畳み込み費用をM(n)とすると、対応backendを使う逆数・log/expは通常O(M(n))規模のNewton doubling、一般的な安全な上界はO(M(n) log n)です。素朴積ならO(nm)。係数演算自体が重い型ではその費用も掛かります。sqrtは[別module](formal_power_series_sqrt.html)、軽い小次数の素朴多項式は[polynomial](polynomial.html)です。

静的Modint 998244353の `inv(n)` は、256係数以上が確定済みで残りが1～8係数の場合、逆数の定数項を再利用して末尾だけを補完します。スカラー経路でも最後の倍長変換を省きます。

## 係数の文字列化

`toStr` は保存されているゼロ係数を含め、各係数を次数順に `係数 x^次数` として `+` で結びます。空の係数列は空文字列になります。係数の表記には各型の `$` を使います。

```nim
import atcoder/modint
import atcoder/extra/math/formal_power_series
type Mint = modint998244353
let coefficients = initFormalPowerSeries[Mint](@[2, 0, 5])
doAssert coefficients.toStr == "2 x^0+0 x^1+5 x^2"
doAssert initFormalPowerSeries[Mint](0).toStr == ""
```

固定配列からの初期化では、入力を一度だけ評価して係数を直接FPSへ格納します。Nim 2.2.4と2.2.10で、空配列、単点、非ゼロ始まりの添字、通常のseq入力を確認しました。Nim 1.6.20のstatic長実体化の既存制約は残ります。

乗算代入 `f *= g` は、既存の畳み込み方式で両方の入力を読み終えてから `f` を置き換えます。同じFPSを両方の引数に渡す二乗にも使えます。積の一方が空なら空列を返します。refcの `system.shallow` で別々のseqに同じバッファを明示的に共有させると、既存の高速畳み込み経路で係数や長さが変わることがあります。独立した値として扱う入力にはこの指定を避けてください。

## 指数級数の係数と所有権

定数項が零の非空級数に対して、expは指定された正の個数の係数を計算します。高速な倍加経路では、積分時に零を先頭に付ける結果と微分時のスライス結果をそれぞれ求めてから作業領域を置き換えます。これにより影響を受けるNim 1.6.20 ARC・ORCでも係数が保たれ、呼び出し元の級数と漸近計算量も維持されます。

公開関数diffとintegralは別の級数を返します。空入力ではdiffは空級数、integralは零係数一個を返します。積分には係数型が対象の正の添字による除算をサポートしていることが必要です。独立した係数漸化式と入力の保存試験は倍加境界の前後を確認します。正式性能および実ジャッジは未確認です。

## 除算代入と所有権

定数項が可逆な非空の除数について、`f /= g` は有効なFPS backendの除算結果で `f` を置き換えます。直接計算の経路は被除数の係数数を維持します。対応する打ち切り長を明示する場合は `divNaive(f, g, n)` を使用します。多項式商の `div` は別の演算です。両引数が同じ係数列を表す場合も、直接計算では被除数を読み終えてから結果を移動します。backendの計算量と精度規則を維持します。

```nim
var f = @[Mint.init(2), Mint.init(1)]
let g = @[Mint.init(1), Mint.init(1)]
f /= g
doAssert f == @[Mint.init(2), Mint.init(-1)]
```

例は `atcoder/modint` と `atcoder/extra/math/formal_power_series` をimportし、`type Mint = modint998244353` を定義して使います。正式性能と実ジャッジは未確認です。

法998244353の標準静的Modintでは、密な係数列の加減算を内部で連続ループ処理します。係数列は従来どおり最大の入力長まで保持します。自己加減算、再代入、空の係数列も既存の演算で扱えます。
