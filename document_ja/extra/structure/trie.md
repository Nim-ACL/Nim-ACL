# Trieによる文字列の接頭辞照合

登録した文字列が問い合わせ文字列の接頭辞になるかを調べます。

## 最小実行例

```nim
import atcoder/extra/structure/trie
var words = initTrie[26, ord('a')]()
words.add("a", 10)
words.add("ab", 20)
words.add("abc", 30)
words.add("ab", 21)
var found: seq[int]
proc visit(id: int) = found.add(id)
words.query("abx", visit, 0, words.root)
doAssert found == @[10, 20, 21]
doAssert words.count == 4
# Empty words are queryable but excluded from root.exist/count.
words.add("", 99)
found.setLen(0)
words.query("abx", visit, 0, words.root)
doAssert found == @[99, 10, 20, 21]
doAssert words.count == 4
```

## 推奨API

`initTrie[文字種類数, 最初の文字のord]()`、`add(word, id)`、`query(text, callback, 0, words.root)`を使います。短縮形query(text,callback)は現行3版でselfの転送が抜けたcompile FAILがあるため、例では既存の明示入口を使います。queryは登録したwordがtextの接頭辞である場合、そのidをcallbackへ渡します。textを接頭辞に持つ全登録語を列挙するAPIではありません。短い接頭辞から処理し、同じ語の複数idは登録順で通知します。

## 境界・計算量

文字はUnicodeの符号位置ではなくNim stringのbyteとして扱います。各byteからmarginを引いた値が0..<char_sizeに入る必要があります。長さLの挿入は新nodeのarray初期化も含めO(L*char_size)、問い合わせはO(L+通知件数)、使用量はO(node数*char_size+登録id数)。再帰の深さは文字列長に比例します。

`len`は文字列数でなくnode数。`count`はroot.existで、空文字を除く挿入回数です。重複語も回数に含みます。空文字はroot.acceptへ入りqueryで通知されますがcountは増えません。空文字を使う場合は明示idを渡し、自動id=現在countを連番総数と見なさないでください。公開nodes/rootを変更すると構造の不変条件は利用者の責任になります。

## 使い分け

多数の登録語を文字列の現在位置から照合する処理向きです。単一patternはKMP、全ての開始位置の多数pattern処理にはAho–Corasick等も比較します。このmoduleには削除・接尾link・Unicode正規化はありません。

[文字列アルゴリズムの選び方](../../guide/strings.html)
