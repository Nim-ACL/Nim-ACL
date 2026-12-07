# オイラー路・オイラー閉路

各辺を一度ずつ使う道を、辺IDの列として求めます。Graph facadeを入力する関数ではなく、専用の可変builderを使います。

## 最小実行例

```nim
import atcoder/extra/graph/eulerian_trail
var paths = initEulerianTrail(4, true) # 有向、頂点は0..<4
paths.add_edge(0, 1)                  # 辺ID 0
paths.add_edge(1, 2)                  # 辺ID 1
let trails = paths.enumerate_semi_eulerian_trail()
doAssert trails == @[@[0,1]]
doAssert paths.get_edge(trails[0][0]) == (0,1)
```

## 推奨APIと返り値

`initEulerianTrail(V, directed)` のdirectedはstatic boolです。trueは有向、falseは無向。`add_edge(a,b)` の呼出し順に0始まりの辺IDが付き、`get_edge(id)` は挿入時の端点を返します。自己ループ・多重辺を許します。端点は0..<Vです。

`enumerate_eulerian_trail()` は**閉路**用です。有向では各頂点の出次数と入次数、無向では各頂点の次数の偶数性を調べます。`enumerate_semi_eulerian_trail()` は始点・終点が異なる道も許し、閉路も扱います。

返り値 `seq[seq[int]]` は、辺を持つ各連結成分の辺ID列です。非連結なら複数列を返し、孤立頂点だけの成分は出力しません。有効な道が作れない場合も、辺がない場合も空列を返すため、空だけで成功・失敗を区別できません。全体で一本の道が必要なら、非空成分数も確認します。

無向の辺ID列は通過方向を直接返しません。`get_edge` の端点と直前の頂点から向きを復元します。閉路の始点・探索順には依存しないでください。

## 入力の消費と計算量

列挙は内部の隣接列をpopし、訪問済み状態を変更します。**一つのbuilderにつき一度の列挙**を基本とし、別の列挙や辺追加を続ける用途には元の辺リストから再構築してください。通常の値コピーとユーザー定義payloadの共有を、永続snapshotやdeep cloneと混同しないでください。

構築は O(V+E) 領域、辺追加は償却O(1)。閉路列挙は O(V+E) 時間です。semi版は連結成分をDSUで調べるため O(V+E α(V)) 時間、いずれも出力を含め O(V+E) 領域です。歩行は明示stackで行います。次数・辺数はintへ収まる必要があります。

## 使い分け・検証

一つの閉路だけなら[cycle_detection](cycle_detection.html)、頂点を一度ずつ通る条件は別問題です。既存回帰 `tests/test_extra_graph_eulerian_trail.nim` は有向・無向の閉路、semi版と辺ID復元を確認します。このページの道・閉路・空builder例はNim 1.6.20/2.2.4/2.2.10で確認します。
