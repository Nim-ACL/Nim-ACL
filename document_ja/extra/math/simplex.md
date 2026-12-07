# 線形計画の二段階単体法（係数型の制約あり）

`twoStageSimplex(A, b, c)` は非負の変数に対する等式 `A x = b` を満たし、`c・x` を最小化する実装です。返り値は状態・最適値・解の組です。

## コンパイル失敗の再現

> **既知の不具合の再現** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。

```nim
import atcoder/extra/math/simplex

let (status, optimum, x) = twoStageSimplex(@[@[1.0]], @[3.0], @[2.0])
doAssert abs(optimum - 6.0) < 1e-8
doAssert x.len == 1 and abs(x[0] - 3.0) < 1e-8
echo status
```

## 仕様と使い分け

Aは少なくとも1行の長方形行列とし、bの長さを行数、cの長さを列数に合わせます。補助変数を含む表の構築にO(N(M+N))の空間が必要です。実行時間はピボット回数に依存します。係数型には演算のほか `getEps` と `clone` が必要です。下の通常のfloat64の呼び出しは3版でコンパイルに失敗しました。Nim-ACLで動作確認済みの一般float64向け代替APIは確認していません。

公開版で正常動作する代替の線形計画例は掲載していません。 [公開版の制約](../../guide/development_status.html)
