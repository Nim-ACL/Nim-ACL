# Suffix Arrayの検索wrapper

ACLのSuffix Arrayへ文字列を保持するwrapperを付け、検索範囲を求めます。型名SuffixArrayはprivateなので`initSuffixArray(s)`から推論してください。

`sa[k]`は辞書順k番目のsuffixの開始位置、`sa.size`はbyte長です。`lowerBound(t)`はsuffixがt以上になる最初のrank。`lowerUpperBound(t)`はtをprefixに持つsuffixのrank半開区間を返します。空textの検索範囲は空です。

**lowerUpperBoundは非空patternで、最後のbyteが255未満の場合だけ使ってください。** 現実装は最後のcharを1増やして上限を探すため、空patternや最大byteの一般的な上限検索には対応していません。`lt_substr(t,si,ti)`はs[si..]とt[ti..]の辞書順比較で、有効な位置が必要です。

構築は文字列用ACL Suffix Arrayの費用とO(N)保存領域。比較はpattern長Mに比例し、検索はO((M+1) log(N+1))。`output()`はsuffixを印字する診断用で、総出力長はO(N²)になり得ます。全く同じ値の有無だけならKMP、複数部分文字列の高速な確率的比較はRolling Hash、LCP配列などを自分で組み合わせるなら直接`atcoder/string`を使います。

## 最小例

```nim
import atcoder/extra/string/suffix_array_utils
let sa = initSuffixArray("banana")
doAssert sa.size == 6
doAssert sa[0] == 5
doAssert sa.lowerUpperBound("ana") == (1, 3)
for rank in 1 ..< 3:
  doAssert sa[rank] in [1, 3]
```
