# 線形計画の二段階単体法（係数型の制約あり）

`twoStageSimplex(A, b, c)` は非負の変数に対する等式 `A x = b` を満たし、`c・x` を最小化する実装です。返り値は状態・最適値・解の組です。

## コンパイル失敗の再現

> **過去版の検証。** v0.5.3の使用例はNim 1.6.20、2.2.4、2.2.10でコンパイルに失敗しました。以下の使用例では既存APIが必要とする係数型のフックを指定します。

```nim
import atcoder/extra/math/simplex

proc getEps(T: typedesc[float64]): float64 = 1e-9
proc clone(x: float64): float64 = x

let answer = twoStageSimplex(@[@[1.0]], @[3.0], @[2.0])
doAssert answer.status == OPTIMAL
doAssert abs(answer.v - 6.0) < 1e-8
doAssert answer.x == @[3.0]
```

## 仕様と使い分け

Aは少なくとも1行の長方形行列とし、bの長さを行数、cの長さを列数に合わせます。補助変数を含む表にO(N(M+N))の空間が必要で、実行時間はピボット回数に依存します。係数型には演算のほか `getEps` と `clone` が必要です。float64でも上記のフックを指定します。

今回の変更は診断関数に必要なimportを補います。冗長な制約や悪条件の問題では、Phase Iで人工変数が残り、一部の境界入力で誤った `OPTIMAL` が返る既存問題があります。そのような問題で結果を使う場合は、実行可能性と最適性を独立に確認してください。使用例の検証範囲は条件のよい単純な等式です。正式性能は未測定です。 [公開版の制約](../../guide/development_status.html)

## 厳密な零行

入力の等式 A x = b で、係数が厳密にすべて零かつ右辺が非零なら実行不能です。EPSで近似した零、tableau更新後の行、slackを省いた不等式には適用しません。Phase I、偽OPTIMAL、数値安定性の既存問題は残ります。正式性能は未測定です。

```nim
import atcoder/extra/math/simplex
proc getEps(T: typedesc[float64]): float64 = 1e-9
proc clone(x: float64): float64 = x

for rhs in [1.0 / 35184372088832.0, -1.0 / 35184372088832.0]:
  let impossible = twoStageSimplex(@[@[0.0], @[1.0]], @[rhs, 2.0], @[3.0])
  doAssert impossible.status == NOSOLUTION
```

### 離脱行の比率判定

比率判定はピボット係数が許容誤差を超える正の制約行を比較します。Phase IではPhase IIの目的関数行を除外し、Phase IIでは最後の制約行も比較します。比率差が許容誤差以内なら基底変数の添字で比較します。たとえば `0 ≤ x ≤ 1`、`0 ≤ y ≤ 5`、`-4y ≤ 3` の下で `-x + y` を最小化すると、`x = 1`、`y = 0`、目的値 `-1` を得ます。

許容誤差があるため、退化に近い入力での保証には制約があります。Phase I、人工変数の除去、冗長制約、偽の `OPTIMAL`、数値安定性の既知問題は残ります。正式性能は未測定です。
