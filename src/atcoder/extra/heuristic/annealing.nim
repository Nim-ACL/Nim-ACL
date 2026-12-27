when not declared(ATCODER_EXTRA_HEURISTIC_ANNEALING_HPP):
  const ATCODER_EXTRA_HEURISTIC_ANNEALING_HPP* = 1
  import std/[math, random]
  import atcoder/extra/heuristic/[acceptance, budget, sampling, temperature]
  export acceptance, budget, sampling, temperature

  type
    TemperatureSchedule* = enum
      linearSchedule, geometricSchedule
    AnnealingSchedule* = object
      kind: TemperatureSchedule
      first, last, logFirst, logLast: float
    AnnealingDecision* = enum
      rejected, accepted, newBest
    AnnealingScore*[S: SomeNumber] = object
      current*, best*: S
      direction*: ObjectiveDirection

  proc initAnnealingSchedule*(first, last: float;
      kind = geometricSchedule): AnnealingSchedule =
    ## Validate once and cache logarithms. The temperature functions remain
    ## available for users who maintain their own schedules.
    result = AnnealingSchedule(kind: kind, first: first, last: last)
    case kind
    of linearSchedule: discard linearTemperature(first, last, 0.0)
    of geometricSchedule:
      discard geometricTemperature(first, last, 0.0)
      result.logFirst = ln(first)
      result.logLast = ln(last)

  proc temperatureAt*(schedule: AnnealingSchedule; progress: float): float {.inline.} =
    ## Progress must be finite and in [0,1]; endpoints are exact.
    if not (progress >= 0.0 and progress <= 1.0):
      raise newException(ValueError, "progress must be in [0, 1]")
    if progress == 0.0 or schedule.first == schedule.last: return schedule.first
    if progress == 1.0: return schedule.last
    case schedule.kind
    of linearSchedule:
      result = (1.0 - progress) * schedule.first + progress * schedule.last
    of geometricSchedule:
      result = exp((1.0 - progress) * schedule.logFirst + progress * schedule.logLast)
    if classify(result) in {fcInf, fcNegInf, fcNan} or
        (schedule.kind == geometricSchedule and result <= 0.0):
      raise newException(ValueError, "interpolated temperature is out of range")

  proc initAnnealingScore*[S: SomeNumber](score: S;
      direction: ObjectiveDirection): AnnealingScore[S] {.inline.} =
    when S is SomeFloat:
      if classify(score) in {fcInf, fcNegInf, fcNan}:
        raise newException(ValueError, "initial score must be finite")
    AnnealingScore[S](current: score, best: score, direction: direction)

  proc consider*[S: SomeNumber](score: var AnnealingScore[S]; proposed: S;
      temperature: float; rng: var Rand): AnnealingDecision {.inline.} =
    ## Change only score bookkeeping. The caller owns state, apply/undo and
    ## the best-state snapshot. An accepted equal score is not a new best.
    let take = when S is SomeInteger:
      acceptsTransition(score.current, proposed, score.direction, temperature, rng)
    else:
      acceptsMetropolis(objectiveGain(float(score.current), float(proposed),
        score.direction), temperature, rng)
    if not take: return rejected
    score.current = proposed
    if (score.direction == maximize and proposed > score.best) or
        (score.direction == minimize and proposed < score.best):
      score.best = proposed
      return newBest
    accepted
