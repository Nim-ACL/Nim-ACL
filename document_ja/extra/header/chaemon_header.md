# Chaemon Header

入力・列構築・列挙をまとめて利用する競プロ用ヘッダ.

> **Nim版・構成による制約** v0.5.3 の検証で Nim 1.6.20 は失敗しました。 Nim 2.2.4／2.2.10（C++／ORC、チェック有効）では実行できました。

```nim
include atcoder/extra/header/chaemon_header
```

`nextInt`, `Seq`, `Array`, `permutations`, `combinations`

includeで通常の名前空間へ読み込みます。DO_CHECK未指定時はchecksが有効になります。既存のsolveProc定義も読み込みますが、本作業では凍結中のsolveProcを実行・改修していません。通常procを使う新しい解答UIは[solution](../other/solution.html)を参照してください。
