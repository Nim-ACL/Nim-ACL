# 格子の近傍

`dir4`は(1,0),(0,1),(-1,0),(0,-1)、`dir8`は斜めも含む8方向です。`p.neighbor(d)`は指定offsetを足した座標を順にyieldします。境界付き版のlimitは**両端を含むSliceの組**です。縦H・横Wの格子なら`(0 ..< H, 0 ..< W)`を渡します。

壁や訪問済みの判定は行いません。offsetの順序を維持し、独自の方向配列も使えます。座標加算はintに収めてください。dの長さkに対しO(k)時間、iteratorの補助領域O(1)。不要な近傍seqを作りません。BFS/最短路はGraphの別処理です。

## 最小例

```nim
import atcoder/extra/other/direction
var cells: seq[(int, int)]
for p in (0, 0).neighbor(dir4, (0 .. 1, 0 .. 1)):
  cells.add p
doAssert cells == @[(1, 0), (0, 1)]
```
