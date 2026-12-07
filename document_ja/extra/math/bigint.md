# 多倍長整数（BigInt）

固定幅整数に収まらない整数を、十進文字列から読み込み計算する。

## 最小例

```nim
import atcoder/extra/math/bigint

let a = initBigInt("100000000000000000000")
doAssert $(a + initBigInt(2)) == "100000000000000000002"
doAssert $(a * initBigInt(-3)) == "-300000000000000000000"
```

## 仕様と使い分け

十進文字列は `initBigInt`、出力は `$`、算術は通常の演算子を使います。内部では基数10⁹の桁列を持ち、加減算は桁数に比例します。小さい乗算は桁同士の積を使い、両方が128内部桁を超える乗算は、既知の誤答がある [Convolution Int128](convolution_int128.html) を通ります。下の例で確認したのは短い桁列の演算です。ビット幅が確定している場合は [Int128](../numeric/int128.html) も参照してください。
