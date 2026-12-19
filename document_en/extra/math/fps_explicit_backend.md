# Choose an explicit FPS convolution backend

The default FPS operators still select a provider as before. Import the provider module and pass its typedesc to request a specific supported path.

| Operation | With the default API | With explicit selection |
|---|---|---|
| 998244353 product | a * b with ntt imported | product(Direct998, a, b) |
| 998244353 inverse, exp, log, power | a.inv(n), a.exp(n), a.log(n), a.pow(k,n) | inverse, exponential, logarithm, power with Direct998 as first argument |
| QF product and inverse | QF provider or fps_quadratic | product(DirectQf, a, b), inverse(DirectQf, a, n) |
| User-defined slow product | existing multNaive or own loops | the complete example supplies a separate Naive selection |

The signatures take coefficient sequences and return newly computed sequences. The typedesc does not add runtime dispatch. The Mint path uses modulus 998244353. The QF example uses a+b√5 over the same base. Its inverse needs a unit constant norm. For the Mint inverse the stored constant coefficient must be nonzero. The exponential requires a stored zero constant and the logarithm requires one. Power requires a nonnegative exponent. The requested positive precision is limited to 2^22 with no input longer than the precision. The product returns empty if either operand is empty and rejects sizes requiring transforms above 2^23. Small inputs can still use the existing short product. Larger supported inputs use NTT with O(L log L) arithmetic for transform length L. The QF inverse uses the existing norm decomposition, so its coefficient operations involve several base-field products.

Use the existing default CRT provider for compatible other moduli. Its auxiliary-root capacity and reconstruction range remain part of that provider's contract. The explicit paths in this example do not silently choose CRT or a large naive fallback. A wrong coefficient type is rejected at compile time. Ordinary integer, real and rational coefficient algorithms retain their original entry points. See examples/math/explicit_fps_backend.nim for a complete program that uses two explicit providers, a naive oracle, a typed proc value and the default CRT product side by side.
