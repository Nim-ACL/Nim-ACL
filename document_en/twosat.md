# 2-SAT

It solves 2-SAT.

For variables $x_0, x_1, \cdots, x_{N - 1}$ and clauses with form

- $(x_i = f) \lor (x_j = g)$,

it decides whether there is a truth assignment that satisfies all clauses.

## Minimal Nim example

```nim
import atcoder/twosat
var solver = init_TwoSAT(2)
solver.add_clause(0, true, 0, true)
solver.add_clause(0, false, 1, true)
doAssert solver.satisfiable()
let assignment = solver.answer()
doAssert assignment[0] and assignment[1]
solver.add_clause(1, false, 1, false)
doAssert not solver.satisfiable()
```

## Constructor

```nim
var solver = init_TwoSAT(n)
```

It creates a 2-SAT of $n$ variables and $0$ clauses.

**@{keyword.constraints}**

- $0 \leq n \leq 10^8$

**@{keyword.complexity}**

- $O(n)$

## add_clause

```nim
solver.add_clause(i, f, j, g)
```

It adds a clause $(x_i = f) \lor (x_j = g)$.

**@{keyword.constraints}**

- $0 \leq i \lt n$
- $0 \leq j \lt n$

**@{keyword.complexity}**

- $O(1)$ amortized

## satisfiable

```nim
solver.satisfiable(): bool
```

If there is a truth assignment that satisfies all clauses, it returns `true`. Otherwise, it returns `false`.

**@{keyword.constraints}**

- You may call it multiple times.

**@{keyword.complexity}**

- $O(n + m)$, where $m$ is the number of added clauses.

## answer

```nim
solver.answer(): seq[bool]
```

It returns a truth assignment that satisfies all clauses of the last call of `satisfiable`.
If we call it before calling `satisfiable` or when the last call of `satisfiable` returns `false`, it returns the vector of length $n$ with undefined elements.

**@{keyword.complexity}**

- $O(n)$

## @{keyword.examples}

@{example.twosat_practice}

## Nim usage notes

Use a mutable object for edge/clause insertion; satisfiable also updates its stored assignment. A size limit does not guarantee sufficient memory. Existing snake_case spellings and normal Nim UFCS are retained; no new naming aliases are introduced.
