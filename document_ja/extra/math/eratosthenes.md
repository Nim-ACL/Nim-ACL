# エラトステネス法

エラトステネス法で素数を列挙したり、与えられた整数を素因数分解したり約数を列挙したりします。

### コンストラクタ
```nim
var es = initEratosthenes(10000)
```

エラトステネス法のオブジェクトを作成します。サイズ$n$を指定すると$n$未満の整数についての配列を作ります。
非負の有効な添字に対して必要なら領域を倍増します。指定値と厳密に同じ保存長になる保証ではありません。
最大の確保長をMとすると構築・拡張の合計はO(M log log M)、領域はO(M)です。
以降のO(1)は拡張が不要な場合です。上限が決まっていれば先に構築すると拡張回数を減らせます。

### 素数判定
```nim
es.isPrime(n:int)
```
$n$が素数かどうかを判定する

**@{keyword.complexity}**

- $O(1)$

### 素因数
```nim
es.primeDivisor(n:int):int
```

$n$の素因数を一つ返します

**@{keyword.complexity}**

- $O(1)$

### 素因数分解
```nim
es.factor(n:int):seq[(int, int)]
```

$n$を素因数分解して素因数、指数の配列を返します

**@{keyword.complexity}**
- 拡張を除き、重複度を含む素因数数に比例しO(log n)以下です。返す素因数の並び順は前提にしません。

### 素数取得
```nim
es.getPrime(i:int):int
es[i: int]:int
```

インデックス$i$の素数を返します。つまり、小さい方から$i+1$番目の素数が返ります。

**@{keyword.complexity}**
- 既に列挙済みならO(1)です。拡張が必要なら、その篩の構築費用が追加されます。

### 約数取得
```nim
es.divisor(n: int): seq[int]
```

$n$の約数を返します。


## 最小限の使用例 / Example

```nim
import atcoder/extra/math/eratosthenes
var es = initEratosthenes(8)
doAssert es.isPrime(101)
doAssert es.factor(1).len == 0
let p = es.primeDivisor(84)
doAssert 84 mod p == 0
doAssert es.divisor(12) == @[1, 2, 3, 4, 6, 12]
var primes: seq[int]
for p in es.enumPrime(10): primes.add(p)
doAssert primes == @[2, 3, 5, 7]
```

## 契約と静的版の使い分け / Contracts

- `isPrime(n)`はn>=0、`primeDivisor(n)`はn>=2、`factor(n)`と`divisor(n)`はn>=1を使います。
  0の素因数分解を空列の数学的意味で保証するAPIではありません。
- `primeDivisor`は素因数を一つ返します。**最小素因数とは限りません**。
  現行実装は例えば12に3を返す場合があります。公開pdiv/prime/nの書換えは不変条件を壊します。
- `divisor(n)`は昇順で、分解に加え約数数τのO(τ log τ)の整列費用があります。
- `enumPrime(P)`はP以下を昇順で列挙します。有限の上限を指定し、必要なところでbreakできます。
  最大領域までの篩と、上限まで奇数を調べる費用を含みます。
- 動的版の取得操作は拡張するためvar receiverです。大きな64bit整数一つの判定に巨大な表を作らず、
  [素因数分解](factorization.html)との使い分けを検討します。
- 表はint32を使います。添字、倍増、p*p等の中間値が表現可能で、領域を確保できる範囲が必要です。
- `static_eratosthenes`は`initEratosthenes(N)`のNがコンパイル時定数で、0..Nの固定配列を持ちます。
  動的版と同じ型名があるので、両方を使うときはmoduleを別名importし、factoryを修飾してください。

`tests/documentation/sieve_selection.nim`は128個の正整数について素因数・約数を素朴な計算と照合し、
動的／静的の使い分けと列挙上限を確認します。大きな整数幅の全境界を認証する試験ではありません。

[数論の選び方](../../guide/number_theory.html) ·
[AAL 素数篩](https://info.atcoder.jp/entry/algorithm_lectures/prime_sieve)
