# Debug visualization for plane geometry

Add points, lines and segments to a canvas for visual inspection.

## Limitation reproducer

> **External dependency or environment requirement** Requires NiGui and a graphical environment. No successful run is recorded for any of the three versions.

```nim
import atcoder/extra/geometry/[geometry_template, visualizer]

var canvas = initCanvas[float64]()
canvas.add(initPoint(1.0, 2.0), "P")
canvas.show()
```

## Contract and alternatives

Create a canvas with `initCanvas`, register shapes with `add` and open a window with `show`. Storage and drawing costs depend on the recorded figures and the number of line segments drawn. This requires NiGui. Import failed in the tested environment, so the GUI remains unverified. Use [geometry utilities](geometry_template.html) for geometry computations.

The related reference below may have different prerequisites or a different API. [coordinate geometry](../geometry/geometry.html)
