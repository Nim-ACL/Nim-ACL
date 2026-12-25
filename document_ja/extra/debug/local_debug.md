# ローカルのランダム試験とDPトレース

`atcoder/extra/debug/stress_test` は、明示した `Rand` から整数配列、順列、byte文字列、木、単純グラフ、クエリ列を生成します。整数配列は全整数範囲を指定でき、同値、単調、少数値の重複、0・±1と両端付近を選べます。単調モードは広義単調です。木はPrüfer列を使った一様なラベル付き木、パス、星、直近の親への偏りを選べます。連結グラフは木に辺を足す方式で、連結グラフ全体からの一様抽選は保証しません。有向・無向・DAG・二部グラフに対応し、辺数と孤立頂点数を指定できます。候補辺の列挙には二次の領域を使います。

```nim
import std/[options, random]
import atcoder/extra/debug/stress_test

proc generate(rng: var Rand): seq[int] =
  rng.randomArray(8, -3..3, boundaryValues)
proc reference(a: seq[int]): int =
  for x in a: result += x
proc solve(a: seq[int]): int =
  for x in a: result += x
doAssert stressTest(generate, solve, reference, trials=300, seed=7).isNone
```

比較コールバックの空文字は合格、それ以外は診断です。これを使って許容誤差や複数正解を定義できます。JSONの失敗入力・出力は表示用表現です。同じgeneratorとNim環境、seed、0始まりの試行番号で `replayInput` を呼ぶと再生成できます。コールバック自体の停止は外部プロセスのtimeoutで管理してください。

`shrink_case` は区間・要素・byte・クエリの削除と、整数の絶対値を下げる編集を試します。グラフでは辺の削除と頂点の削除・再採番を試します。連結性や順列などを維持する場合は妥当性検査を指定してください。失敗の種別を維持する責任は失敗述語にあります。試行上限と適用する縮小操作により結果が変わり、大域的最小性は保証しません。

```nim
import atcoder/extra/debug/dp_trace

var dp = [1, 0, 0]
when defined(naclTraceDP):
  var log = initDPTrace(100)
traceDP(log, dp):
  for i in 0..<2:
    dp[i + 1] += dp[i]
when defined(naclTraceDP):
  log.saveDOT("dp.dot")
  log.saveJSON("dp.json")
```

トレースの対象は、直接指定した1・2次元セルの文としての代入、加算代入、chmax/chminです。値の読み取りを書き込みイベントの版に結び付け、同じセルを上書きしてもイベントは別になります。chmax/chminは利用者が定義したものを含め元の更新処理を呼び出します。通常のprocによる更新では添字を1回評価します。template・macroや呼出先を安全に分類できない更新は元の式をそのまま実行し、履歴を未知として扱います。値・添字の文字列化には副作用のない `$` が必要です。ログを有効にした状態で右辺からDPの格納領域を再確保するコード、別名・名前のシャドーイング、procや他のマクロ内部の読み取り、var引数として渡すセル、式としてのchmax/chminは対象外です。式としての更新はそのまま実行します。隠れた書き込みの後、次の記録対象にアクセスする前に `invalidateDP` を呼ぶと過去の依存を未知に切り替えられます。読み書きが分かる場合は `traceUpdate` で明示し、復元経路が得られていれば `saveDOT` に更新IDを渡して強調できます。

`initDPTrace` の上限と添字prefixで記録を絞れます。記録対象外の読み取りには、対応する更新を推測せず未知の版を付けます。Modintの値は表示用で、到達可能性は別の状態として扱ってください。コンパイルオプションを外すと `traceDP` は元の本体に展開されます。競技中の使用は各コンテストの規則を確認してください。

## 実行時エラーも比較する

各解法を `captureTestOutcome(proc(): T = solve(input))` で明示的に包むと、
値に加えて実行時エラーを比較できます。結果は `ok`、`value`、
`exceptionName`、`message` を持ちます。両方が成功した場合は値を、
両方が失敗した場合は例外名とメッセージを比較します。
縮小時は元の例外名を維持する述語を指定できます。
実行時チェックが有効で例外を捕捉できるビルドを使ってください。
未検査のメモリアクセス、プロセスの終了、停止しない処理には外部の隔離・監視が必要です。

通常のprocとして定義した `.max=` / `.min=` 形式の更新も追跡できます。復元済みの更新ID列を `saveExecution(path, chosen)` に渡すと、ビューアで明示復元経路を表示できます。
