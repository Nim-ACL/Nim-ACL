# 約数列挙と試し割り

正の整数の約数、または素因数と指数を求めます。試し割りの対象はn≥1としてください。

- `divisor(n)`は昇順の約数seq。`divisor(1)==@[1]`です。
- `prime_factorization(n)`は昇順の素数と指数`(p,e)`のseq。1の分解は空です。
- `divisor(f: openArray[(p,e)])`は分解済みの情報から約数を列挙します。pは異なる素数、eは非負とし、生成する積がintに収まる必要があります。
- `divisor(primes: openArray[int])`では素因数を重複分だけ渡します（12なら2,2,3）。この入口は内部でソートします。空の分解からの約数は1だけです。

試し割りはO(√n)回の割り算、約数のソートには約数数Dに対しO(D log D)が加わります。分解からの生成は因子数Kに対しO(K+D log D)程度、領域O(D)。重複素因数入力にはさらに入力のソート費用が加わります。現実装はループ条件にi*iやp*pを使うため、それらの中間値も表せる範囲で利用してください。int.high付近の全整数に対するoverflow安全性は保証しません。

小さい上限まで多数分解するなら動的/静的の素数篩、√nが重すぎる大きな整数なら[factorization](factorization.html)を検討します。

## 最小例

```nim
import atcoder/extra/math/divisor
let factors = prime_factorization(12)
doAssert factors == @[(p: 2, e: 2), (p: 3, e: 1)]
doAssert divisor(12) == @[1, 2, 3, 4, 6, 12]
doAssert divisor(factors) == divisor(12)
doAssert divisor(@[2, 2, 3]) == divisor(12)
doAssert prime_factorization(1).len == 0
```
