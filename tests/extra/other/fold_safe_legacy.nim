import atcoder/extra/other/fold
type P = proc(v: seq[int], f: proc(a,b:int):int):int
let operation: P = fold_associative[int]
doAssert operation(@[1,2],proc(a,b:int):int=a+b) == 3
echo "typed entry passed"
