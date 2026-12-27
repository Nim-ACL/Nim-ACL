---
title: 焼きなましの探索履歴
---

`traceAnnealingFile(log)` で探索ループを囲み、各操作の結果を `sampleAnnealing(log, elapsedMs, current, best, temperature, neighborhood, accepted, improved, worsened, newBest)` に渡します。`improved`/`worsened` は採否にかかわらず提案前後を比較した結果です。

`traceAnnealingFile(log, path, limit, every)` で記録先、件数上限、間引き間隔を指定できます。最初と毎 `every` 操作を記録し、途中の操作も累積カウンタに含めます。最終操作が間隔に一致しなければ最終値は未観測です。`annealingSnapshot(log, label, stateString)` で任意の状態表現を明示的に保存できます。

`-d:naclTraceGraph` で有効になります。共通ビューアでJSONをHTMLへ変換できます。無効時は観測引数の評価を含めて除去されます。なお有効時の計測・文字列化に要する時間で時間制限探索の反復数が変わり得ます。比較には固定反復数または同一条件の複数seedを使用してください。
