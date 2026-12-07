# 二部グラフの最大マッチング・最小頂点被覆

左側と右側の頂点を重複して使わずに、できるだけ多くの辺を選びます。辺の重みを最適化する[割当問題](hungarian.html)とは異なります。

## 最小実行例

```nim
import atcoder/extra/graph/hopcroft_karp
var matching = initHopcroftKarp(3, 3)
for edge in [(0,0), (0,1), (1,1), (2,1), (2,2)]:
  matching.add_edge(edge[0], edge[1])
let pairs = matching.maximum_matching()
doAssert pairs.len == 3
let cover = matching.minimum_vertex_cover()
doAssert cover[0].len + cover[1].len == pairs.len
let stable = matching.maximum_stable_set()
doAssert stable[0].len + stable[1].len == 6 - pairs.len
```

## 推奨API

`initHopcroftKarp(n,m)` は左n頂点・右m頂点を作り、`add_edge(u,v)` で左0..<nと右0..<mを結びます。各端点は自分の側の添字です。すべての辺を追加してから問い合わせてください。最大マッチング等の結果をキャッシュするため、問い合わせ後の辺追加による増分更新は契約にしません。

`maximum_matching()` は最大マッチングの一例を `(左,右)` のseqで返します。昔の説明にあった `maximum_maching` は誤記です。複数の最適解があるときの選び方には依存しないでください。

`minimum_vertex_cover()` は全辺の少なくとも片方の端点を含む最小の頂点集合を、`(左seq,右seq)` で返します。大きさは最大マッチングの辺数に等しくなります。

`maximum_stable_set()` はその頂点被覆の補集合で、辺で結ばれた二頂点を同時に含まない**最大**独立集合を返します。旧説明の「最小独立集合」と `minimum_stable_set` は実装と一致しません。

## 追加API・前提条件

`minimum_edge_cover()` も公開されていますが、ソースには未テストとの注記が残っています。辺被覆が存在するには孤立頂点がないことが必要です。この関数が孤立頂点をエラーとして報告する保証はなく、今回の最小例の検証範囲にも含めません。頂点被覆と辺被覆を取り違えないでください。

空の両側、孤立頂点はマッチング・頂点被覆・独立集合では扱えます。多重辺はマッチング数を増やしません。探索は再帰DFSを使うため、スタック上限にも注意します。型の大きさとは別に、実際に確保できる頂点・辺数を使ってください。旧記載の10^8を実用的な最大値として保証しません。

## 計算量と使い分け

V=n+m、Eを辺数とします。構築はO(V)、辺追加は償却O(1)、保存領域はO(V+E)。Hopcroft–Karpの最大マッチングはO((V+E)√V)の標準的な上界です。問い合わせがまだなら、頂点被覆等には先にマッチングの費用がかかります。マッチング後の最小頂点被覆はO(V+E)です。

`maximum_stable_set()` は現行実装でseqへの所属判定を繰り返すため、最悪O(n²+m²+E)です。すべての追加APIを一律O(E)とはしません。返却列の値コピーにも通常の費用があります。

容量や流量を含めてモデル化するなら[MaxFlow](../../maxflow.html)、重み付き全割当なら[Hungarian](hungarian.html)を選びます。最小例と辺の被覆条件、空グラフを3バージョンで確認します。未テストの辺被覆を検証済みに変更する更新ではありません。
