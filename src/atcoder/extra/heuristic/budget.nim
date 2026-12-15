## Cooperative search budgets. Time budgets are not pre-emptive deadlines.
## Construct a time budget when its clock should start (e.g. before input reading).
## One nextStep call consumes one proposal attempt, including invalid proposals.

import std/[monotimes, times]

type
  BudgetKind = enum
    iterationBudget, timeBudget
  SearchBudget* = object
    kind: BudgetKind
    count: int
    limit: int
    checkEvery: int
    started: MonoTime
    usableMs: float
    cachedMs: float
    fraction: float
    ended: bool

proc initIterationBudget*(iterations: int): SearchBudget =
  ## Run exactly iterations attempted steps unless the caller breaks/stops early.
  ## The first step has progress 0 and the last has progress 1, except a one-step
  ## budget whose only step has progress 0. A zero budget runs nothing.
  if iterations < 0:
    raise newException(ValueError, "iterations must be nonnegative")
  SearchBudget(kind: iterationBudget, limit: iterations)

proc initTimeBudget*(milliseconds: int; reserveMs = 0;
                     checkEvery = 64): SearchBudget =
  ## Wall-clock budget from construction time. reserveMs is held back for output
  ## or cleanup. At most checkEvery steps occur between clock samples; one step
  ## can itself be arbitrarily slow. The caller must choose an adequate margin.
  if milliseconds < 0 or reserveMs < 0 or reserveMs > milliseconds:
    raise newException(ValueError, "require 0 <= reserveMs <= milliseconds")
  if checkEvery <= 0:
    raise newException(ValueError, "checkEvery must be positive")
  SearchBudget(kind: timeBudget, started: getMonoTime(),
    usableMs: float(milliseconds - reserveMs), checkEvery: checkEvery)

proc refreshTime*(budget: var SearchBudget) =
  ## Force a clock sample without consuming a step. Useful inside expensive
  ## caller-controlled operations. This is a no-op for iteration budgets.
  if budget.kind == timeBudget:
    budget.cachedMs = float((getMonoTime() - budget.started).inNanoseconds) / 1e6
    if budget.usableMs <= 0.0:
      budget.fraction = 1.0
      budget.ended = true
    else:
      budget.fraction = min(1.0, max(0.0, budget.cachedMs / budget.usableMs))
      if budget.cachedMs >= budget.usableMs:
        budget.ended = true

proc nextStep*(budget: var SearchBudget): bool =
  if budget.ended:
    return false
  if budget.count == high(int):
    budget.ended = true
    return false
  case budget.kind
  of iterationBudget:
    if budget.count >= budget.limit:
      budget.ended = true
      return false
    budget.fraction =
      if budget.limit > 1: float(budget.count) / float(budget.limit - 1)
      else: 0.0
  of timeBudget:
    if budget.count mod budget.checkEvery == 0:
      budget.refreshTime()
    if budget.ended:
      return false
  inc budget.count
  true

proc progress*(budget: SearchBudget): float {.inline.} =
  ## Current cached fraction, in [0,1].
  ## Time mode changes only when the clock is sampled.
  budget.fraction

proc steps*(budget: SearchBudget): int {.inline.} =
  budget.count

proc stop*(budget: var SearchBudget) {.inline.} =
  ## Permanently stop this budget. Construct a new budget to restart.
  budget.ended = true

proc stopped*(budget: SearchBudget): bool {.inline.} =
  ## Cached status, not a fresh deadline check. Call refreshTime to sample now.
  budget.ended
