# Six-face dice rotations

Store six face values, rotate their positions, and compare orientations.

## Minimal example

```nim
import atcoder/extra/other/dice
var die = initDice[int]()
for face in FACE: die[face] = ord(face) + 1
let original = die
for i in 0 ..< 4: die.roll_x()
doAssert die == original
die.roll_y()
doAssert die != original
doAssert die.equivalent_to(original)
doAssert original.all_rolls().len == 24
```

## Recommended API

Construct with `initDice[T]()` and access TOP/BOTTOM/FRONT/BACK/LEFT/RIGHT. Use `roll_x`, `roll_y`, `roll_z`; `equivalent_to` allows rotation, while `==` compares the current face values.

## Preconditions and limitations

Face values start at default(T), not automatically 1..6. roll(a,b,c,d) cycles a←b←c←d←old a; named rotations follow that existing convention. Reference payloads are not deep-cloned. `all_rolls` returns 24 orientations, starting with the input pose. It leaves the input unchanged and includes poses with identical face values.

## Cost and alternatives

A rotation/comparison is O(1) for six faces. equivalent_to checks at most 24 orientations. `all_rolls` returns a 24-element sequence. Use `equivalent_to` when you only need to check rotational equivalence.

[Examples with existing APIs](../../guide/api_examples.html) · [Version scope](../../guide/version_compatibility.html)
