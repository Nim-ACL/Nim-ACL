# 床関数のべき和（旧実装）

xのべきと床関数のべきの積を区間で総和する旧実装。

## コンパイル失敗の再現

> **既知の不具合の再現** v0.5.3 の検証で Nim 1.6.20／2.2.4／2.2.10 は失敗しました。

```nim
import atcoder/extra/math/floor_sum_general

let counts = floor_sum_of_linear_polynomial[int, 0, 1, int](0..3, 2, 1, 3)
doAssert counts[0][1] == 4
```

## 仕様と使い分け

`floor_sum_of_linear_polynomial` は各i,jについて `x^i floor((ax+b)/m)^j` を区間で足す設計です。mを正にし、積ax+bが中間整数型に収まることを前提とします。実装ではユークリッド型の縮約とモノイド累乗を使います。上の単独import例はNim 1.6.20、2.2.4、2.2.10で確認済みです。一次の床関数の和だけなら [floor_sum](../../math.html) を使えます。

floor_sum_of_linear_polynomialは閉区間にわたって x^i floor((ax+b)/m)^j を求めます。mを正とし、区間長、中間演算、求める全てのモーメントがそれぞれの型に収まることが前提です。これらを表現できれば、符号付き整数の上端だけを含む区間も扱えます。Nim 1.6.20 ORCの既存混在再現は未修復です。通常の床関数和は [floor_sum](../../math.html) を参照してください。

係数型が`atcoder/modint` の動的modintの場合、法変更後は新しい法でPascal係数を再生成します。以前の法に属する計算結果を新しい法の値として使用することはできません。
