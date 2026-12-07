# Trie prefix matching

Find registered words that are prefixes of a query string.

## Minimal example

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

## Recommended API

Use `initTrie[alphabetSize, firstByteOrdinal]()`, `add(word, id)` and `query(text, callback, 0, words.root)`. The shorter query(text,callback) overload currently omits its receiver when forwarding and fails to compile in all three tested versions; the example uses the existing explicit entry point. The callback receives each registered id whose word is a prefix of text. It does not enumerate all stored words starting with text. Shorter matching prefixes are visited first; ids for the same word retain insertion order.

## Boundaries and complexity

Characters are bytes of a Nim string, not Unicode code points. Each byte minus margin must belong to 0..<char_size. Insertion of length L takes O(L*char_size) including initialization of new node arrays. Query takes O(L+reported ids), and storage is O(nodes*char_size+stored ids). Recursive depth is proportional to the string length.

`len` is the number of nodes, not words. `count` reads root.exist: the number of nonempty insertions, including duplicates. An empty word is stored in root.accept and reported by query, but does not increment count. Use explicit ids for empty words; automatic ids based on count are not a total-insertion counter. Directly changing the public nodes/root transfers responsibility for the invariants to the caller.

## Alternatives

Use it to match many stored words from a current text position. Compare KMP for one pattern and Aho–Corasick for matching many patterns at every position. This module has no deletion, failure links or Unicode normalization.

[Choosing string algorithms](../../guide/strings.html)
