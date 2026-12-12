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

十進文字列は `initBigInt`、出力は `$`、算術は通常の演算子を使います。内部では基数10⁹の桁列を持ち、加減算は桁数に比例します。小さい乗算は桁同士の積を使い、両方が128内部桁を超える乗算は、[Convolution Int128](convolution_int128.html) を通ります。大桁乗算のv0.5.3での誤答とネイティブ整数境界の不具合は[master の修正コミット](https://github.com/Nim-ACL/Nim-ACL/commit/81e8f9c477d4f0455ade439fd51d9d7fa9ac3af4)で修復されました。Expanderのplain/embedには既知の制約があり、bundleを使用してください。下の例で確認したのは短い桁列の演算です。ビット幅が確定している場合は [Int128](../numeric/int128.html) も参照してください。

ネイティブ整数からの構築は符号付き最小値と符号なし整数の全範囲に対応します。`to_int` は `low(int)` を含む Nim の `int` 範囲内で使ってください。

## ゼロの正規化

符号付き十進文字列のゼロと空桁列を同じ非負のゼロに正規化します。文字列化、比較、整数変換で同じ結果になります。plain・embedでInt128のモジュール修飾名が失われる場合、BigIntにはbundle展開を使用してください。

```nim
import atcoder/extra/math/bigint
let fromText = initBigInt("-000")
let fromLimbs = initBigInt(true, newSeq[int32]())
doAssert fromText == fromLimbs and fromLimbs.to_int == 0
doAssert $fromText == "0"
```
