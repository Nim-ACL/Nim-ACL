# Grid neighbors

`dir4` lists (1,0),(0,1),(-1,0),(0,-1); `dir8` includes diagonals. `p.neighbor(d)` yields coordinates in offset order. The bounded overload takes a pair of **inclusive Slices**. For H rows and W columns use `(0 ..< H, 0 ..< W)`.

No wall or visited-state filtering is performed. Custom offsets work; coordinate addition must fit int. For k offsets the iterator takes O(k) time and O(1) auxiliary space without materializing a neighbor sequence. BFS and shortest-path algorithms are separate operations.

## Minimal example

```nim
import atcoder/extra/other/direction
var cells: seq[(int, int)]
for p in (0, 0).neighbor(dir4, (0 .. 1, 0 .. 1)):
  cells.add p
doAssert cells == @[(1, 0), (0, 1)]
```
