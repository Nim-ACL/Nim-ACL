# 平面幾何のデバッグ描画

NiGuiのsetterを明示し、浮動小数点の境界指定を修正しました。Apple SiliconのNim 1.6.20、2.2.4、2.2.10でコンパイルとリンクを確認し、2.2.10ではplain、embed、bundleも確認しました。描画処理とGUI表示は未確認です。

## 制約の再現

```nim
import atcoder/extra/geometry/[visualizer, geometry_template]

var canvas = initCanvas[float]()
canvas.add(initPoint(0.0,1.0), "sample")
canvas.show()
```

## 仕様と使い分け

隔離checkoutのNiGuiと対応する既存GTK+ 3ランタイムが必要です。検証環境ではGTK+ 3を検出できませんでした。リンク成功だけでは描画可否は確認できません。正式性能は未測定です。

隔離checkoutのNiGuiと対応する既存GTK+ 3ランタイムが必要です。検証環境ではGTK+ 3を検出できませんでした。リンク成功だけでは描画可否は確認できません。正式性能は未測定です。

```sh
git clone https://github.com/simonkrauter/NiGui.git nigui-pinned
git -C nigui-pinned checkout --detach ea5dd14c9bad94c0922667ae17cc8602a73cc27c
pkg-config --modversion gtk+-3.0
nim c --path:src --path:nigui-pinned/src tests/fixtures/visualizer_type_smoke.nim
```
