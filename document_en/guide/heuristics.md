# Heuristic search and independent candidates

## Choose by task

| Task | Library | Conditions |
|---|---|---|
| Existing hill climbing and annealing | Ordinary Nim loop / AHC candidate | There is no integrated general SA module; the new candidate is independent. |
| Randomness | `std/random` | Fix random-consumption order as well as the seed. |

## Preconditions and tradeoffs

The unpublished AHC candidate is separate from v0.5.3 and separates temperature, budgets, acceptance, randomness, beam selection and Zobrist parts from optional runners. It is not added to the integrated API index because formal time/RSS certification is pending. Candidate examples/heuristic compares manual loops, components and runners. Compare integer best scores exactly; distinguish raw delta from maximize/minimize orientation. Clone must save an independent best state; undo must restore state and caches.

## Examples and detailed contracts

Follow the references above for minimal examples, type parameters and complexity.

[Library index](../index.html)
