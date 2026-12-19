# Nimでの導入とローカル検証

> v0.5.3で利用できる既存インターフェースを使ってください。索引の非収録項目は利用できません。

## 最小例

リポジトリのルートへ `main.nim` を置く場合です。

```nim
import atcoder/dsu
var d = initDSU(3)
discard d.merge(0, 1)
doAssert d.same(0, 1)
```

```sh
nim cpp --path:./src main.nim
```

別ディレクトリから使う場合は、`--path` にこのリポジトリの `src` のパスを指定します。
Nim-ACL本体の既存方針は `nim cpp` です。Cで通る単独モジュールがあっても、全体のC対応を意味しません。
現在のパッケージ最低依存条件はNim 2.2.4のままです。1.6.20は候補・選択した回帰を追加調査しており、全体対応済みとは扱いません。

## Expanderのローカル確認

```sh
python3 expander.py main.nim --lib . --source-ref HEAD --tool-source-ref HEAD --preview --output combined.nim
nim cpp -d:release --opt:speed combined.nim
```

これはローカル候補の確認例です。`--preview` は公開済みという意味ではありません。
bundle/embedではコンパイラ側にもPythonが必要です。モード、出典、一致検査の詳細は既存のREADME・Expander資料を参照してください。
AtCoderへの提出サイズを確認する場合は、Expanderのコマンドに
`--atcoder-size-check` を追加します。生成ソースのUTF-8バイト数、上限524,288バイトに
対する使用率、残量を標準エラーに表示します。上限を超える場合は出力を置き換える前に
終了コード2を返します。クリップボードへのコピーは `&&` でつなぐと、生成に
成功した場合だけ実行されます。このフラグを指定しない汎用展開は従来どおりです。

## 前提・練習問題

各ライブラリの前提条件・計算量を確認し、[版ごとの確認範囲](version_compatibility.html)を選んでください。
[AtCoder practice2](https://atcoder.jp/contests/practice2?lang=ja)、[Library Checker対応表](library_checker_coverage.html)から練習問題を探せます。
ローカルの試験通過とオンラインACは別の結果です。
