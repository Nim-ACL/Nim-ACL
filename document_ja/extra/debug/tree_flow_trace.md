# 木・フロー可視化の試用版

研究用の隔離 clone のみで試用する。競技用リポジトリおよび設定を更新する必要はない。
通常版に debug import とブロックを追加する。tree は構築後の HLD / doubling LCA、flow は変数として保持している MFGraph / MCFGraph を指定する。

```nim
import atcoder/extra/debug/tree_trace
traceTreeFile(h):
  echo h.lca(u,v)
```

```nim
import atcoder/extra/debug/flow_trace
traceFlowFile(g):
  echo g.flow(s,t)
  let cut = g.min_cut(s)
  traceFlowCut(cut)
```

最小費用流も traceFlowFile(g) を利用する。別々のスコープを使うときは第2引数に異なる JSON 名を指定する。
`-d:naclTraceGraph` または `-d:naclTraceAll` で観測する。指定なしでは本体のみ実行する。
実行ディレクトリに tree.trace.json / flow.trace.json を生成する。

試用コマンド (R はこの保存フォルダ)。

```bash
python3 "$R/scripts/preview.py" "$R/trial/abc294G/trace.nim" --repo "$R/debug" --kind auto
```

ソースと入力は保存済み。HTML の時点スライダーで前後に移動する。HLD の区間は実際にコールバックへ渡した半開区間で、swap は元の順序計算の観測である。既存queryの結合順序仕様は維持する。方向付きの新API queryDirected(u,v,identity,q,op,edge=false) は q(l,r,reverse) が半開区間を指定方向に畳むことを要求し、op を実際のパス順で結合する。
最大流の Dinic は逆向き DFS の残余更新を記録する。DFSの始点到達時に実際の再帰スタック上の残余辺ID列と流量を記録する。後続する残余更新は再帰から戻る際の集約更新なので、個々の経路と同時に更新されたとみなさない。min_cut は明示的に取得した結果を記録する。
MCF は CSR の残余辺ID、実際の reduced cost、距離・ポテンシャル、更新量と slope を記録する。負費用はライブラリの既存契約外。
方向付きHLDの組込みスカラー、tuple、配列の単純な要素を表示し、他の型の値は opaque と表示する。観測のために演算を再実行しない。保存時の I/O エラーは例外になる。
木のメタデータは最大250頂点、元辺は最大250本、イベントは標準4000件。欠測は部分記録として扱う。
Euler Tour は構築後の walk、DFS 順序、部分木区間を記録する。直径は既に計算した結果を traceTreeDiameter(diameter) で記録する。traceTreeCheckpoint(step, key, value) は明示した論理状態を比較する。
順辺・逆辺は残余IDで区別し、MCFでは各増加の限界費用と累積値を表示する。構築中DFSと任意の独自アルゴリズムの自動観測は今後の課題。
比較HTMLのフロー比較は最後に観測した最適値のみ。複数回呼び出しの履歴比較には別な論理チェックポイントを用意する必要がある。

対象は安定した変数（flow は var）を指定する。明示観測APIには計算済みの値を渡す。試用版の Neovim では \`:source\` で scripts/trial-neovim.vim を読み込み、隔離ファイルで ,d を押す。再起動で元の設定に戻る。

方向付き区間の値はコールバックの戻り値を表示する。利用者独自の演算子や任意の型のフォーマッタを呼び出さない。複数の可視化方式を同時実行するときは -d:naclTraceAll を指定し、異なるJSON名を利用できる。
