# Tuple Index（非公開試作）

これは非公開macroを含む比較用の試作ファイルです。安定した公開APIや互換入口としては使用しません。

## 公開版のimport

```nim
import atcoder/extra/other/tuple_indexing
```

添字tupleによる配列操作には[公開版Tuple Indexing](tuple_indexing.html)を使います。索引のcopy用importもこの公開版を案内します。

## 試作の現状

研究用のpathは`atcoder/extra/other/tuple_index`です。macroにexport指定がなく、このmoduleから公開される添字APIはありません。Nim 2.2.4/2.2.10ではimport時に`cannot evaluate at compile time: aType`で失敗する保存済み結果があります。

以前のimportだけを通す候補でもinclude後の操作が失敗しました。その研究は再開せず、sourceも変更していません。export追加やinclude専用APIの安定化には別途契約の判断が必要です。280件の索引はこの既存URLを残しますが、280個すべてを利用可能な公開APIと数えてはいけません。
