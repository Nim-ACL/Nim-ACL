# 階乗・順列・二項係数のcache

Modint上の階乗・逆階乗を必要に応じて倍増cacheし、順列・組合せを求めます。`FieldElem`という構文上の制約だけで一般の体をすべて扱えるわけではなく、実装は`T.mod`も使います。通常は素数mod pのModintを用います。

## APIと次数の条件

`T.fact(k)`、`T.rfact(k)` / `T.invfact(k)`、`T.inv(k)`を提供します。階乗表の添字は0≤k<p、inv(k)は1≤k<pです。逆階乗に必要な階乗が可逆でなければなりません。合成数modを一般に扱う二項係数やLucasの定理の実装ではありません。

非負nに対する`P(n,r)`、`C(n,r)`、`H(n,r)`は通常の順列・組合せ・重複組合せです。P/Cはr<0またはr>nなら0、Hはr=0なら1です。通常版では使う階乗表の最大添字がp未満である必要があります。

`C(n,r)`は負のnにも拡張され、n=-mなら(-1)^r C(m+r-1,m-1)を使います。変換後の添字とint計算も有効にしてください。特にint.lowの符号反転は対象外です。

`P_large`、`C_large`、`H_large`はn全体の表を作らず積を計算します。非負nなら積の回数はO(r)、C/Hの逆階乗表はr（Hでは同等の選択数）が対象です。負のnのC_largeは上の変換後にm-1個の積を使うため、常にO(r)とは限りません。

## cache・費用

型に対する呼出しはその型のglobal cacheを共有します。`var cmb: Combination[Mint]`から呼べば個別cacheになります。cache済み添字の照会はO(1)、表をKまで伸ばす費用はO(K)の係数演算と各拡張の逆元計算で、領域O(K)。大きいnに通常版を使ってメモリを使い切らないよう、必要な最大添字で判断してください。

`T.resetCombination()`または`cmb.resetCombination()`でcacheを破棄できます。DynamicModIntのmodを変えたら既存のすべてのcacheをresetしてください。以前のmodの係数を再利用してはいけません。

## 最小例

```nim
import atcoder/modint
import atcoder/extra/math/combination
type Mint = modint998244353
doAssert Mint.fact(5) == 120
doAssert Mint.C(5, 2) == 10
doAssert Mint.P(5, 2) == 20
doAssert Mint.H(3, 2) == 6
doAssert Mint.C_large(100, 2) == 4950
doAssert Mint.C(-3, 2) == 6
doAssert Mint(7) * Mint.inv(7) == 1
```
