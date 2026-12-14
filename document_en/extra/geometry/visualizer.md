# Debug visualization for plane geometry

The Visualizer compilation fixes qualify NiGui property setters and use explicit floating-point bounds. This was compiled and linked on Apple Silicon with Nim 1.6.20, 2.2.4 and 2.2.10. The plain, embed and bundle forms were also compiled and linked with Nim 2.2.10. These checks did not open a window or execute drawing.

## Limitation reproducer

```nim
import atcoder/extra/geometry/[visualizer, geometry_template]

var canvas = initCanvas[float]()
canvas.add(initPoint(0.0,1.0), "sample")
canvas.show()
```

## Contract and alternatives

Use an isolated checkout of NiGui and an existing GTK+ 3 runtime compatible with that checkout. GTK+ 3 was not available in the verification environment. A successful link alone cannot establish drawing support. Formal performance is unmeasured.

Use an isolated checkout of NiGui and an existing GTK+ 3 runtime compatible with that checkout. GTK+ 3 was not available in the verification environment. A successful link alone cannot establish drawing support. Formal performance is unmeasured.

```sh
git clone https://github.com/simonkrauter/NiGui.git nigui-pinned
git -C nigui-pinned checkout --detach ea5dd14c9bad94c0922667ae17cc8602a73cc27c
pkg-config --modversion gtk+-3.0
nim c --path:src --path:nigui-pinned/src tests/fixtures/visualizer_type_smoke.nim
```
