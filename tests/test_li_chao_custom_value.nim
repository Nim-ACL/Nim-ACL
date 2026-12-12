import atcoder/extra/structure/li_chao_tree

type Quantized = distinct int

proc `*`(a, b: Quantized): Quantized = Quantized(int(a) * int(b))
proc `+`(a, b: Quantized): float = float(int(a) + int(b)) / 10.0
proc `<`(a, b: Quantized): bool = int(a) < int(b)
converter quantize(value: float): Quantized = Quantized(int(value))

let a = initLine(Quantized(1), Quantized(0))
let b = initLine(Quantized(2), Quantized(0))
let x = Quantized(1)
doAssert int(a.get(x)) == 0 and int(b.get(x)) == 0
doAssert not a.over(b, x)
