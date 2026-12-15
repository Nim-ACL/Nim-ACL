# Quadratic formal power series

| API | Arguments and return |
| --- | --- |
| `multiplyQuadraticSplit(f, g)` | Two QF coefficient sequences over ModInt with the same radicand. Returns a new full product, or empty if either input is empty. |
| `f.inv(deg)` | QF coefficient sequence over ModInt and output length. Omitted deg or −1 uses input length. Zero returns empty. A positive length requires a unit constant norm. |

The inverse uses the conjugate and the inverse of the norm series. The constant norm `a₀² − D b₀²` must be invertible in the base ring. This condition applies to square and nonsquare D and to D=0, including composite moduli. A missing constant, nonunit norm, invalid length or unsupported provider raises `ValueError` with a distinct diagnostic. Inputs are read-only.

The split product uses three base convolutions of lengths p and q, O(p+q) extra work and storage plus the chosen provider's workspace. The small-input product is O(pq) when min(p,q) ≤ 60. Direct NTT needs a suitable static prime and enough roots. CRT fallback supports moduli in 2..high(int32) and a full product length up to 2^24. Fast convolution uses O(L log L) time and O(L) space for transform length L. Inversion runs the base Newton algorithm and base convolutions; its transform workspace and intermediate product lengths can exceed the requested output length. Import this module to opt in. Existing plain/embed name conflicts remain possible when composing with other FPS providers.

The examples use the repository implementation. Formal performance has not been measured.

Import ntt in the caller so FPS can resolve its convolution providers when expanded.

~~~nim
import atcoder/modint
import atcoder/extra/math/[fps_quadratic, quadratic_field, ntt]
useStaticModInt(M17, 17)
type Q = QF[M17, 3]
let f = @[Q.init(1, 1), Q.init(2, 0)]
let product = multiplyQuadraticSplit(f, f.inv(3))
doAssert product[0 ..< 3] == @[Q.init(1), Q.init(0), Q.init(0)]
~~~
