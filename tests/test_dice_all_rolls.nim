discard """
  cmd: "nim cpp -r $file"
"""

import std/sets
import atcoder/extra/other/dice

var cube = initDice[int]()
for face in FACE: cube[face] = ord(face)+1
var other=cube
other.roll(TOP,LEFT,BOTTOM,RIGHT)
doAssert other[TOP]==cube[LEFT] and other[FRONT]==cube[FRONT]
var spun=cube
spun.roll_z()
doAssert spun[FRONT]==cube[RIGHT] and spun[TOP]==cube[TOP]
let orientations = cube.all_rolls()
var unique: HashSet[(int,int,int)]
for orientation in orientations:
  unique.incl((orientation[TOP],orientation[FRONT],orientation[LEFT]))
  doAssert (orientation[TOP]+orientation[BOTTOM]) in [3, 7, 11]
  doAssert cube.equivalent_to(orientation)
doAssert orientations.len==24 and unique.len==24
