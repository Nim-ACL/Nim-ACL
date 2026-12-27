# 焼きなまし近傍統計

`profileAnnealingFile(profile, names, stages, path)` で探索を囲み、`profileAnnealingMove(profile, stage, neighborhood, feasible, accepted, newBest, gain, bestGain)` に観測済みの値を渡します。`stage` と `neighborhood` は0始まりです。利得は最小化・最大化とも改善を正とします。実行不能な操作は `feasible=false`、採択と最良更新をfalseとして記録します。観測できない利得は `NaN` とします。

`wallNs`、`cpuNs` は計測した操作だけにナノ秒で渡します。未計測は既定値−1。時計・乱数を自動呼び出ししません。決定的な間引きや既存の時計を利用できます。時計の費用を含むかは呼び出し側が定義します。サンプルの利得と時間のみを対応付け、全操作への外挿は行いません。

`-d:naclAnnealingProfile` で有効化します。無効時は観測式の評価も除去され、元のブロックを実行します。集計メモリは近傍数×段階数に比例。各操作のログは保存せず、集計JSONを最後に保存します。利得はfloat近似、非有限・範囲外や欠測を明示します。ヒストグラムの区間は `(-∞,-100),[-100,-10),[-10,0),{0},(0,10],(10,100],(100,1000],(1000,∞)` です。

既存の `traceAnnealingFile` と独立して使えます。探索段階は固定反復や経過時間の進捗から利用者が決めます。改善効率は探索の因果的な有用性を保証しません。
