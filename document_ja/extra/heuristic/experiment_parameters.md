# オフライン実験パラメータ

`let temperature = experimentParameter("temperature", 200.0)` と `randomize(experimentSeed(42'i64))` を既存コードで使えます。`-d:naclAhcExperiment` の場合のみ `NACL_AHC_PARAMETERS`（JSON object）、`NACL_AHC_SEED`（符号付き64bit整数）を読むため、通常の提出時は既定値の式に展開されます。乱数生成器や探索方式を指定する必要はありません。

パラメータは整数・浮動小数点・真偽値・文字列。戻り値の型は既定値で決まります。整数はJSONの符号付き64 bit表現内で、さらに指定型の範囲を検査します。未指定キーには既定値を返します。型が違う値や範囲外の値は `ValueError` です。用途固有の制約（温度の正値、確率の総和等）は探索側で検査します。既存のコマンドライン引数方式も利用可能です。
