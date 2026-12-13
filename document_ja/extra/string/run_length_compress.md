# 連続する同じ要素の圧縮（旧API）

隣り合う同じ値を`(c, n)`にまとめます。文字列ではcは文字、nは連続数です。

## 最小例

```nim
import atcoder/extra/string/run_length_compress
let runs = encode("aaabbc")
doAssert runs == @[(c: 'a', n: 3), (c: 'b', n: 2), (c: 'c', n: 1)]
doAssert decode(runs) == "aaabbc"
doAssert encode("").len == 0
doAssert decode(encode(@[1, 1, 2, 1])) == @[1, 1, 2, 1]
```

## API・契約

`encode(string)`と`encode(seq[T])`は連続する等しい要素をまとめ、空入力には空seqを返します。等しい値でも離れていれば別のrunです。文字列はUTF-8の文字数ではなくbyte（char）単位です。

`decode(seq[(c:char,n:int)])`は文字列を返します。seq用generic版は適用可能な場合に従来のrepeat演算を使います。整数など、それ以外の型では要素を反復します。**特に文字列のseqでは各runを連結した1つのstringにします。** 例として`decode(@[(c:"ab", n:2)]) == @["abab"]`であり、要素の反復`@["ab","ab"]`ではありません。nは非負、復元長はintと利用可能なメモリに収まる必要があります。

入力長NのencodeはO(N)、結果の保存はrun数Rに対しO(R)。stringのdecodeは総復元長に比例します。generic版のコストはTのrepeatとコピーにも依存します。

新規コードには[run_length_encoding](../algorithm/run_length_encoding.html)の`runLengthEncode`、`runLengthDecode`、`runLengthDecodeString`を推奨します。要素反復の契約が明確でopenArrayにも対応します。旧importと`c,n`というfield名は互換性のため維持しています。
