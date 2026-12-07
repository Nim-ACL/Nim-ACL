# 平面幾何のデバッグ描画

点・直線・線分などをキャンバスに追加してGUIで確認する。

## 制約の再現

> **外部依存・環境制約** NiGuiとGUI環境が必要です。 3版とも実行PASSに含めていません。

```nim
import atcoder/extra/geometry/[geometry_template, visualizer]

var canvas = initCanvas[float64]()
canvas.add(initPoint(1.0, 2.0), "P")
canvas.show()
```

## 仕様と使い分け

`initCanvas` で作り、`add` で図形を登録し、`show` でGUIを開きます。記録と描画の費用は登録した図形と描画する線分数に依存します。GUIのNiGuiが必要で、今回の環境ではimportが失敗し表示は未検証です。幾何演算だけなら [平面幾何テンプレート](geometry_template.html) を使用できます。

以下は関連機能の参照先です。このページのAPIと前提が異なることがあります。 [幾何の座標計算](../geometry/geometry.html)
