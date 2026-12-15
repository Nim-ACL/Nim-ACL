# 型を指定する数値定数

| モジュール | 入力と結果 |
| --- | --- |
| `primitive_identities`、`primitive_pi` | 組込み整数・浮動小数点の `zero(T)`、`one(T)` と、組込み浮動小数点の `pi(T)`。各関数は T を返し O(1)。 |
| `modint_identities`、`rational_identities` | ModInt または整数係数 Rational の零元と単位元。動的な法は値を使う前に設定する。 |
| `bigint_identities`、`mpfr_providers` | 所有権を持つ BigInt・MPFR 値を構築する。費用はバインディングと精度に依存する。MPFRのpiは有効精度で固有の計算を使う。 |
| `quadratic_identities` | 基礎型の零元と、単位元の場合は基礎型の一も使ってQFの係数対を作る。費用は基礎型の構築に従う。 |

係数型に必要なproviderを import する。genericで呼出し側の定義を検索する場合は `mixin zero, one, pi` を使える。任意型を対象とする変換は追加しない。MPFRは既存のネイティブ依存を必要とし、公開向けの試験はApple Siliconで行った。BigIntの既存plain/embed制約は適用される。

掲載例はリポジトリの実装を使います。正式性能は未測定です。

~~~nim
import atcoder/modint
import atcoder/extra/numeric/[primitive_identities, primitive_pi, modint_identities, quadratic_identities]
import atcoder/extra/math/quadratic_field
type M = modint998244353
type Q = QF[M, 5]
proc unitPair[T](_: typedesc[T]): (T, T) =
  mixin zero, one
  (zero(T), one(T))
doAssert unitPair(int) == (0, 1)
doAssert unitPair(Q) == (Q.init(0), Q.init(1))
doAssert pi(float32) > 3.14'f32
~~~
