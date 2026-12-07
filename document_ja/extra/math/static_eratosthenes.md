# Static Eratosthenes

## 何ができるか / Purpose

コンパイル時に決まる上限Nまで、固定長の素因数テーブルを作ります。
型の上限がstaticであり、篩の計算自体は通常のinit呼出しで実行します。

## 最小例 / Example

```nim
import atcoder/extra/math/static_eratosthenes
var sieve = initEratosthenes(128)
doAssert sieve.isPrime(127)
doAssert not sieve.isPrime(1)
doAssert sieve.factor(1).len == 0
doAssert sieve.divisor(12) == @[1, 2, 3, 4, 6, 12]
```

## 推奨API / APIs

| API | 意味 |
|---|---|
| `initEratosthenes(N)` | staticな上限Nで構築し、返り値の型を推論させる |
| `sieve.init()` | 同じ上限の表を初期化し直す |
| `sieve.isPrime(n)` | 0<=n<=Nの素数判定。0と1はfalse |
| `sieve.primeDivisor(n)` | 2<=n<=Nの素因数を一つ返す。最小とは限らない |
| `sieve.factor(n)` | 1<=n<=Nの素因数・指数の組。1なら空列 |
| `sieve.divisor(n)` | 1<=n<=Nの正の約数を昇順で返す |

## 仕様・計算量 / Contracts

Nは非負のコンパイル時定数です。pdivは`array[N+1,int32]`で、上限Nを含みます。
表の要素、添字、p*p等の中間値が表現可能であり、領域を確保できる範囲で使います。
公開pdivの書換えは正しさを壊します。0の素因数分解を数学的に定義するAPIではありません。

構築O(N log log N)、表の領域O(N)です。既に構築した表の素数判定・素因数取得はO(1)、
分解はO(log n)以下、約数の列挙にはτ個の出力とO(τ log τ)の整列が必要です。
factor/divisorはvar receiverなので、例のようにvarで保持します。

固定長配列を含む値型なので、Nの大きいobjectをコピーするコードは記憶領域とコピーを考慮してください。
コンパイラがコピーを省くかは利用箇所によります。動的版より高速という認証はしていません。

## 使い分け・検証 / Validation

上限を後から広げる、i番目の素数を取得する、素数iteratorが必要なら
[動的Eratosthenes](eratosthenes.html)を使います。静的版にgetPrimeやenumPrimeはありません。
両moduleのfactory名が同じなので、併用例は[数論ガイド](../../guide/number_theory.html)を参照してください。

`tests/documentation/sieve_selection.nim`は上限128で、動的版と独立な素朴分解・約数を照合します。
