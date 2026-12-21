# 部分文字列のRolling Hash

mod 2^61-1のprefix hashから、部分文字列の比較・連結・LCPを計算します。`initRollingHash(s, base=1000000007'u)`のbaseはstatic uintで、同じ基数のhash同士を扱います。64bitのuintを前提とした実装です。

計算には基数を法で還元した値を使い、型には元の静的基数を保持します。比較には同じ静的基数を使ってください。整数の連結では、機械語整数へ変換した値を法で還元します。バイトの後置には値域が既知の経路を使います。

`h[l ..< r]`は長さも持つPartialRollingHashです。Nimの閉Sliceや末尾添字も使えますが、正規化後0≤l≤r≤s.lenが必要です。Partial同士の`==`は長さとhashを比較します。`&`で同じ基数の部分hashを連結し、char/stringの前置・後置連結も使えます。文字列連結では元の基数を使い、空文字列の連結も値と長さを保ちます。

`LCP(a,b,p1,p2)`は2つの範囲の共通prefix長をhashで二分探索します。**hash一致は文字列の厳密一致を保証しません。** default baseは固定値で、実行時に自動乱択する設計ではありません。衝突を許せない用途には直接比較、KMP、Suffix Array等を選んでください。charと添字はbyte単位です。

prefix構築はO(N)時間・領域。基数ごとの冪cacheは必要になった最大長までglobalに伸び、初めて長さLを要求する場合は追加のO(L)構築があり得ます。cache済みなら部分hash/部分hash連結はO(1)、LCPはO(log min(長さ1,長さ2))回の比較です。string連結はそのstringのhash構築費用も掛かります。公開のhashed/lenを書き換えて不整合にしないでください。

## 最小例

```nim
import atcoder/extra/string/rolling_hash
let h = initRollingHash("abacaba")
doAssert h[0 ..< 3] == h[4 ..< 7]
doAssert h.LCP(h, 0 ..< 7, 4 ..< 7) == 3
doAssert (h[0 ..< 2] & "a") == h[0 ..< 3]
doAssert (h[0 ..< 3] & h[3 ..< 7]) == h[0 ..< 7]
```
