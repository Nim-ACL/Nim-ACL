# 統合ランダムテスト

`atcoder/extra/debug/debug_case` はローカル用です。通常の解答を入力から出力を返す関数として用意し、愚直解と乱数生成器を追加します。

```nim
proc solve(x: seq[int]): int =
  for a in x: result += a

when defined(naclStress):
  import atcoder/extra/debug/debug_case
  proc naive(x: seq[int]): int =
    for a in x: result += a
  proc generate(rng: var Rand): seq[int] =
    rng.randomArray(rng.rand(0..10), -10..10)
  debugCase(generate, solve, naive)
else:
  echo solve(@[1, 2, 3])
```

通常の標準入力処理は `else` に置きます。複数引数はtupleにまとめるか、薄いラッパーを使います。出力は整数、文字列、配列、tuple等のJSONで往復可能な値を使います。両実装は入力を変更せず、毎回新しい状態で決定的に実行します。

- `valid` は問題の入力制約を検査する関数です。縮小で制約が破れる可能性があれば必ず指定してください。
- `simpler` で問題固有の縮小候補を返します。既定ではint、文字列、seq、tupleの構造的な縮小を行います。objectはカスタム縮小を使います。文字列はバイト単位です。
- `compare(input, expected, actual)` は一致時に空文字列、失敗時に理由を返します。既定は値または配列の最初の差です。縮小は既定でその理由を維持します。
- `formatInput` は問題の標準入力形式を返す関数です。指定しない場合はNimの表示形式になります。
- 既定1000試行、seed 1、縮小1000試行です。縮小済み反例の大域的最小性は保証しません。
- 高速解の捕捉可能な例外は不一致として保存します。愚直解の例外・生成制約違反は検証自体のエラーです。
- 実行トレースは縮小完了後だけ有効にして両実装を別プロセスで再実行します。既存のtraceXxxFileや明示的な論理チェックポイントを利用できます。内部観測がない場合も最終出力と入力を比較できます。
- 任意の標準入出力型のsolveを自動置換しません。stdinからの入力解析とsolveを分離します。状態付き入力は毎回初期化してください。

ローカルランナーは `python3 tools/local_trace/stress_preview.py path/to/main.nim --repo /path/to/Nim-ACL` で実行できます。オプション `--seed`、`--trials`、`--attempts`、`--timeout`、`--no-open`、`--replay-report` を利用できます。時間上限は1プロセスごとです。

Neovimでは `:source /path/to/Nim-ACL/tools/local_trace/stress_preview.vim` を実行すると、競合がなければ `,s` が設定されます。必要に応じて `let g:nacl_stress_repo='/path/to/Nim-ACL'` を指定します。未保存バッファは明示的に保存してください。元のファイルと設定は書き換えません。試行ごとに新しい一時ディレクトリを用います。

トレースJSONは個別ファイル名で保存してください。比較は同じ論理キーのチェックポイントを明示した場合に意味を持ちます。物理状態の違いから原因を断定しません。既存File APIの記録上限が適用されます。巨大入力・プロセス異常終了・任意コードの自動内部追跡は対象外です。

## chaemon_header の solveProc

既存の `when not defined(DO_TEST): ... else: discard` 形式では、入力処理やsolve呼び出しを編集する必要はありません。例えば既存の `solve(N, A)` が配列の総和をechoする場合は、末尾に以下を追記し、最後の非空行に明示マーカーを置きます。

```nim
when defined(naclStress):
  import atcoder/extra/debug/debug_case
  proc fast(a: seq[int]): string = solve(a.len, a, output_stdout = false)
  proc naive(a: seq[int]): string =
    var total = 0
    for x in a: total += x
    $total & "\n"
  proc generate(rng: var Rand): seq[int] = rng.randomArray(5, 1..9)
  debugCase(generate, fast, naive)
# naclStress: DO_TEST
```

`solveProc` は既存のechoを文字列として返すため、`output_stdout=false` で標準出力を抑制しつつ複数行を比較できます。愚直解も `solveProc brute(...):` と定義して同様に呼び出せます。文字列を返す愚直解は末尾改行を含めて実際の出力を返します。既存のNaiveブロックで生成される `solve_naive` も再利用可能です。

マーカーはローカルランナーだけが解釈し、`-d:DO_TEST` を通常の探索と再実行の両方に付けます。明示指定 `--define DO_TEST` と同等です。通常コンパイルではコメントです。既存の入力処理が `when not DO_TEST:` のような定数分岐の場合、またはDO_TEST側に別のテスト処理がある場合は、`naclStress` を用いて通常入力と既存テストを明示的に除外してください。任意の入力処理を自動的に移動・変換しません。
