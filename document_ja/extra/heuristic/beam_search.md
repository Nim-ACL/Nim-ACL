# ビーム候補の選択

| API | 引数と戻り値 |
| --- | --- |
| `selectBeam(candidates, width, better)` | 読み取り専用の候補列、最大候補数、狭義弱順序の比較関数。評価順の新しい列を返す。 |
| `selectBeamUnique(candidates, width, key, better)` | キー関数も指定し、等しいキーから最大1候補を返す。 |

負の幅では `ValueError`。幅0または空入力ではコールバックを呼ばない。候補を選ぶ場合は nil 以外のコールバックが必要。同点は入力順。同一キーでは最良候補を残し、その評価も同じなら先に現れた候補を残す。出力順は残った候補の入力位置に従う。ハッシュ衝突時はキーの等値性を比較する。今後の展開に必要な状態をキーに含め、処理中はキーを変えない。

ソートに比較 O(N log N)、一時領域 O(N)。重複除去に平均 O(N) のハッシュ処理と最大 min(width, N) キーの領域を追加する。衝突が偏ると重複確認は二次時間になり得る。コピーとコールバックの費用は型と実装に依存する。状態と親IDの arena は呼出し側が管理し、結果中の参照先は共有され得る。完全例は `examples/heuristic/beam_grid.nim`。時間制限下の探索品質は未評価。

掲載例はリポジトリの実装を使います。正式性能は未測定です。

~~~nim
import atcoder/extra/heuristic/beam_search
let selected = selectBeam([3, 1, 2], 2, proc(a, b: int): bool = a < b)
doAssert selected == @[1, 2]
~~~
