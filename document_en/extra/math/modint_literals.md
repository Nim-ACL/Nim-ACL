# Scoped modular integer literals

Import `atcoder/extra/math/modint_literals` and call `useModint(Mint)` in the intended scope. Prefix `%x` and `%(x+y)` explicitly convert integer expressions. The decimal suffix in `5'm` uses the modulus of `Mint`. Static decimal literals are reduced during compilation. Dynamic types use the current modulus at evaluation time. Unary minus applies after conversion, as in `-3'm`. The binding is local to the scope in which it is defined.
