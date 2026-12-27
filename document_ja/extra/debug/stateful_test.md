# 状態付きランダムテストと反例縮小

`atcoder/extra/debug/stateful_test` の stressOperations は既存の stressTest、shrinkSeq を組み合わせ、同じ操作列を高速解と愚直解で実行します。

- generator はシード付き Rand から操作列を生成。
- fast/reference は毎回新しい状態を構築し、操作ごとに1つの論理結果を返す。
- valid は問題制約を検査し、不正入力は実装へ渡さない。
- simpler は個々の操作を簡単な値へ縮小する候補を返す。
- compare は一致なら空文字列、異なる場合は理由を返す。省略時は既存の firstDifference を利用する。

戻り値は Option[OperationFailure]。失敗時は元の入力・シード・試行番号、縮小後の操作列、試行回数、両実装の結果、最初の不一致操作と理由を得られます。標準では縮小中も同じ比較理由を維持します。failurePath を指定すると元の失敗と .minimized.json を保存します。

トレース有効時の saveOperationReplay は縮小入力を両方の観測付き実装で再実行します。元の縮小結果と一致することを確認してからJSONを保存します。checkpointOperationValue は明示された処理済みの表示値を論理チェックポイントとして記録し、既存HTMLビューアで最初の不一致時点へ移動できます。時点と論理キーを対応させ、操作の内部順序が異なっても観測値の意味を維持できます。欠測や不適切な表示値がある場合、HTML上の論理比較が成立しないことがあります。

`stressOperations` はローカル検証用です。例外隔離やタイムアウトは従来の captureTestOutcome、外部プロセス監視を組み合わせます。乱数テストと縮小は数学的証明や大域的最小性の保証ではありません。
