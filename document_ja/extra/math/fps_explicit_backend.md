# FPSの畳み込みbackendを明示する

既存FPSの演算子は従来どおりproviderを選びます。特定の方式を要求する場合は対応モジュールをimportし、そのtypedescを指定します。

| 演算 | 既存の使い方 | 明示指定 |
|---|---|---|
| 998244353の積 | nttをimportして a * b | product(Direct998, a, b) |
| 998244353の逆数・指数・対数・冪 | a.inv(n)、a.exp(n)、a.log(n)、a.pow(k,n) | inverse、exponential、logarithm、power の第1引数にDirect998 |
| QFの積と逆数 | QF providerまたはfps_quadratic | product(DirectQf, a, b)、inverse(DirectQf, a, n) |
| 明示的な愚直積 | 既存multNaiveまたは自作ループ | 完全例の独立したNaive経路 |

関数は係数seqを受け、計算した係数seqを返します。typedescによる実行時の動的選択はありません。Mintの法は998244353、QFは同じ基礎体のa+b√5です。QFの逆数は定数ノルムの単元性が必要です。Mintの逆数には非零の定数項、指数には零、対数には1が必要です。冪の指数は非負です。精度は正で2^22以下とし、入力が精度を超える場合は拒否します。積は片方でも空なら空列、必要変換長が2^23を超える場合はエラーです。小入力は既存の小規模積を使い、他の対応入力は変換長Lに対しO(L log L)演算のNTTを使います。QF逆数では既存のノルム分解に伴う基礎体の複数回の積を使います。

別の法には既存の対応CRT経路を利用できます。補助素数の変換容量と復元範囲は従来どおりです。この明示経路が暗黙にCRTや大規模な愚直積を選ぶことはありません。係数型の不一致はコンパイル時に診断します。整数、実数、有理数の従来経路も利用できます。完全例 examples/math/explicit_fps_backend.nim は2つの明示provider、愚直oracle、型付きproc値、既存CRT積を併用します。
