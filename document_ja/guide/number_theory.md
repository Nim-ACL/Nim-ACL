# 素数・約数・数論

## 目的から選ぶ

| 目的 | ライブラリ | 選ぶ条件 |
|---|---|---|
| mod演算と中国剰余定理 | [Math](../math.html) | pow_mod / inv_mod / crt / floor_sum。 |
| 小さい整数をまとめて素因数分解 | [Prime Factor](../extra/math/eratosthenes.html) | 前計算上限と記憶領域を確認。 |
| 大きい整数の素数判定・分解 | [Factorization](../extra/math/factorization.html) | 対応整数幅と乱択の契約を確認。 |
| mod上の組合せ | [Combination Table](../extra/math/combination_table.html) | 階乗が可逆な範囲。合成数modには専用版。 |

## 前提条件と使い分け

加減乗算だけで足りる処理と逆元を必要とする処理を分けます。Modintという型名だけではmodが素数である保証になりません。ゼロの逆数や非可逆な分母は契約外です。

## 使用例と詳細仕様

各リンク先の最小例・型指定・計算量を参照してください。

[ライブラリ索引](../index.html)

## 動的な篩と固定上限 / Sieve bounds

```nim
import atcoder/extra/math/eratosthenes as growingSieve
import atcoder/extra/math/static_eratosthenes as fixedSieve
var dynamic = growingSieve.initEratosthenes(8)
var bounded = fixedSieve.initEratosthenes(128)
doAssert dynamic.isPrime(101) and bounded.isPrime(101)
```

動的版は領域を増やし、静的版の上限はコンパイル時に決まります。表の値は素因数の一つで、
最小素因数とは限りません。既に表に収まる判定のO(1)と、拡張の費用を区別します。
`tests/documentation/sieve_selection.nim`に素朴な約数・分解との比較を保存しています。
