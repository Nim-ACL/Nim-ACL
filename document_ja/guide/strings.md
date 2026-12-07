# 文字列アルゴリズムの選び方

## 目的から選ぶ

| 目的 | ライブラリ | 選ぶ条件 |
|---|---|---|
| 接尾辞順序・LCP | [String](../string.html) | suffix_array / lcp_array。Unicode文字とUTF-8 byteを混同しない。 |
| 先頭との最長共通接頭辞 | [Z algorithm](../string.html) | z_algorithm。空文字列も個別契約を確認。 |
| 部分文字列の高速な比較 | [Rolling Hash](../extra/string/rolling_hash.html) | ハッシュの一致だけでは衝突があり得る。 |
| 回文の半径 | [Manacher](../extra/string/manacher.html) | 偶数長・奇数長の表現を確認。 |

## 前提条件と使い分け

文字列の並べ替えによる辞書順最小化は制約ごとの貪欲法や交換法則が中心です。文字列ライブラリを呼ぶだけで任意の並べ替え問題が解けるわけではありません。

## 使用例と詳細仕様

各リンク先の最小例・型指定・計算量を参照してください。

[ライブラリ索引](../index.html)

## 一つの文字列から相異なる部分文字列を数える

[AtCoder practice2 I](https://atcoder.jp/contests/practice2/tasks/practice2_i)の計算部分は、
既存の `suffix_array` と `lcp_array` で短く書けます。新しいwrapperは追加しません。
接尾辞順に見たとき、前の接尾辞と共通するLCP長だけ既出のprefixを除きます。
各接尾辞のprefix総数 N(N+1)/2 から隣接LCPの和を引くので、相異なる部分文字列を重複なく数えられます。
答えにはint64を使います。空文字列は例の関数側で処理し、n>=1を要求する `lcp_array` へ渡しません。

```nim
import atcoder/string

proc countDistinctSubstrings(s: string): int64 =
  if s.len == 0: return 0
  let sa = suffix_array(s)
  let lcp = lcp_array(s, sa)
  let n = int64(s.len)
  result = n * (n + 1) div 2
  for length in lcp: result -= int64(length)

doAssert suffix_array("banana") == @[5, 3, 1, 0, 4, 2]
doAssert lcp_array("banana", suffix_array("banana")) == @[1, 3, 0, 0, 2]
doAssert countDistinctSubstrings("banana") == 15

let pattern = "aba"
let text = "ababa"
# This example uses '#' outside both alphabets and a nonempty pattern.
let joined = pattern & "#" & text
let z = z_algorithm(joined)
var positions: seq[int]
for i in pattern.len + 1 ..< joined.len:
  if z[i] >= pattern.len: positions.add(i - pattern.len - 1)
doAssert positions == @[0, 2]
```

## 型・計算量と検索方法の違い

- string版はbyte列の添字です。Unicodeの文字位置を求める場合は、先にcode point等へ変換します。
- `suffix_array(string)` は固定byte alphabetを使います。上限を明示する整数列版は O(N+upper)、
  一般の比較可能なseq版は座標圧縮のsortを含み O(N log N) です。
- `lcp_array` と `z_algorithm` は O(N)。LCPへは同じ文字列の正しい接尾辞配列を渡します。
- Zによる検索は、ここでは空でないpatternと両方の文字列に現れない区切りを使います。
  任意の文字列に固定の `#` を無条件で挿入してはいけません。
- 最初の一致だけならNim標準の `std/strutils.find` も選べます。全一致は既存の
  [KnuthMorrisPratt](../extra/string/knuth_morris_pratt.html)、多patternは
  [Aho-Corasick](../extra/string/aho_corasick.html) と使い分けます。
- Rolling Hashは便利ですが、hash一致を決定的な等値証明と扱いません。

同じ計算部分とZの例は `tests/documentation/string_selection.nim` にあります。
部分文字列を直接集合へ入れる独立oracleで長さ0〜7・3文字alphabetの3,280入力を比較し、
公開問題のsample4件もローカルで確認します。オンライン提出のAC証明や、大規模な速度測定とは別です。

[Library Checker: Number of Substrings](https://judge.yosupo.jp/problem/number_of_substrings) ·
[Suffix Array](https://judge.yosupo.jp/problem/suffixarray) ·
[Z Algorithm](https://judge.yosupo.jp/problem/zalgorithm)
