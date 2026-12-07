# 文字列の周期的なrunの列挙

`RunEnumerate(s)`は周期のある区間を`(period,left,right)`として返します。区間はbyte添字の半開区間[left,right)。同じ区間の候補は最小periodへまとめ、tupleの辞書順（period,left,right）でソートして返します。連続する同じ文字だけを数えるrun-length encodingとは異なります。

入力は**非空でNUL byteを含まない**文字列を対象にしてください。内部は長さ1で止まる再帰と、NULを区切りにしたZ algorithmを使います。空入力を安全に返す実装ではありません。UTF-8のコードポイント列ではなくbyte列の周期です。最小例は単純な周期の確認であり、全入力に対する新たなoracle証明とは区別しています。

分割統治・Zによる候補生成はO(N log N)規模で、返るR個の候補のsortにO(R log R)が加わります。文字列コピーと候補保存も含めた保守的な作業領域はO(N log N)です。`reversed(s)`はbyteを逆にした新しいstringをO(N)で作ります。通常の部分文字列検索だけならKMPやSuffix Array、連続値の圧縮ならrun_length_encodingを選んでください。

## 最小例

```nim
import atcoder/extra/string/run_enumerate
doAssert RunEnumerate("aaaa") == @[(1, 0, 4)]
doAssert RunEnumerate("a").len == 0
doAssert reversed("abc") == "cba"
```
