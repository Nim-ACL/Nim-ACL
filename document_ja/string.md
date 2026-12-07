# String

整数列に対するZ配列は `seq[int]` を入力に使います。

文字列アルゴリズム詰め合わせです。
文字列に関する様々なアルゴリズムが入っています。

文字列 `s` の $a$ 番目から $b - 1$ 番目の要素のsubstringを、`s[a..<b]`と表記します。

## 最小実行例

```nim
import atcoder/string
let s = "banana"
let sa = suffix_array(s)
doAssert sa == @[5, 3, 1, 0, 4, 2]
doAssert lcp_array(s, sa) == @[1, 3, 0, 0, 2]
doAssert z_algorithm("aaaa") == @[4, 3, 2, 1]
doAssert suffix_array("").len == 0
```

## suffix_array

```nim
(1) suffix_array(string s):seq[int]
(2) suffix_array[T](s:seq[T]):seq[int]
(3) suffix_array(s:seq[int], upper:int):seq[int]
```

長さ $n$ の文字列 `s` のSuffix Arrayとして、長さ $n$ の vector を返す。
Suffix Array `sa` は $(0, 1, \dots, n - 1)$ の順列であって、各 $i = 0,1, \cdots ,n-2$ について `s[sa[i]..<n] < s[sa[i+1]..<n]` を満たすもの。

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$
- (2) `T` は `int, uint, ll, ull`
- (3) $0 \leq \mathrm{upper} \leq 10^8$
- (3) $s$ のすべての要素 $x$ について $0 \leq x \leq \mathrm{upper}$

計算量

- (1) $O(n)$
- (2) 時間 $O(n \log n)$ 空間 $O(n)$
- (3) $O(n + \mathrm{upper})$

## lcp_array

```nim
(1) lcp_array(s:string, sa:seq[int]):seq[int]
(2) lcp_array[T](s:seq[T], sa:seq[int]):seq[int]
```

長さ $n$ の文字列 `s` のLCP Arrayとして、長さ $n-1$ の配列を返す。$i$ 番目の要素は `s[sa[i]..<n], s[sa[i+1]..<n]` の LCP(Longest Common Prefix) の長さ。

**@{keyword.constraints}**

- `sa` は `s` のSuffix Array
- $1 \leq n \leq 10^8$
- (2): `T` は `int, uint, ll, ull`

**@{keyword.complexity}**

- $O(n)$

## z_algorithm

```nim
(1) z_algorithm(s:string):seq[int]
(2) z_algorithm[T](s:seq[T]):seq[int]
```

入力の長さを $n$ として、長さ $n$ の配列を返す。
$i$ 番目の要素は `s[0..<n]`と`s[i..<n]`のLCP(Longest Common Prefix)の長さ。

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$
- (2): `T` は `int, uint, ll, ull`

**@{keyword.complexity}**

- $O(n)$

## Nimでの利用例と要素型

seq版の返却型は、要素型によらず添字・長さを表す `seq[int]` です。`suffix_array` には整合する大小比較と等値比較が必要です。`lcp_array` と `z_algorithm` は等値比較だけを使います。ACLの文書にある符号付き・符号なし32/64bit整数のほか、Nimのgeneric版は必要な比較演算を持つ型にも使えます。


`lcp_array` は非空入力と、それに対応するsuffix arrayが前提です。`suffix_array` と `z_algorithm` は空入力も扱います。string版はUnicodeのコードポイントではなくバイト単位です。generic版のsuffix arrayはO(n log n)、範囲付き整数版 `suffix_array(a, upper)` はO(n + upper)、LCPとZはO(n)です。

## @{keyword.examples}

@{example.sa_usage}

@{example.sa_practice}
