## Temperature functions for an explicit search loop.
## Progress must be finite and in [0, 1]. The schedules do not read a clock.

import std/math

proc requireTemperatureFinite(value: float; name: string) =
  if classify(value) in {fcNan, fcInf, fcNegInf}:
    raise newException(ValueError, name & " must be finite")

proc checkProgress(progress: float) =
  requireTemperatureFinite(progress, "progress")
  if progress < 0.0 or progress > 1.0:
    raise newException(ValueError, "progress must be in [0, 1]")

proc checkEndpoints(start, finish: float; strictlyPositive: bool) =
  requireTemperatureFinite(start, "start temperature")
  requireTemperatureFinite(finish, "finish temperature")
  if strictlyPositive:
    if start <= 0.0 or finish <= 0.0:
      raise newException(ValueError, "geometric endpoints must be positive")
  elif start < 0.0 or finish < 0.0:
    raise newException(ValueError, "linear endpoints must be nonnegative")

proc linearTemperature*(start, finish, progress: float): float =
  ## Linear interpolation. Zero endpoints are supported; heating is allowed.
  checkEndpoints(start, finish, false)
  checkProgress(progress)
  if progress == 0.0:
    return start
  if progress == 1.0:
    return finish
  if start == finish:
    return start
  # Avoid forming finish-start, which may overflow for other signed domains.
  result = (1.0 - progress) * start + progress * finish
  requireTemperatureFinite(result, "interpolated temperature")

proc geometricTemperature*(start, finish, progress: float): float =
  ## Geometric interpolation in the logarithmic domain. Both endpoints must
  ## be positive. In particular finish=0 is not accepted as a silent fallback.
  checkEndpoints(start, finish, true)
  checkProgress(progress)
  if progress == 0.0:
    return start
  if progress == 1.0:
    return finish
  if start == finish:
    return start
  result = exp((1.0 - progress) * ln(start) + progress * ln(finish))
  requireTemperatureFinite(result, "interpolated temperature")
  if result <= 0.0:
    raise newException(ValueError, "interpolated temperature underflowed")

proc temperatureFromLoss*(loss, acceptProbability: float): float =
  ## Temperature giving exp(-loss/T) = acceptProbability in real arithmetic.
  ## Domain: finite loss > 0 and finite 0 < acceptProbability < 1.
  ## Raises ValueError when the float result overflows or underflows to zero.
  requireTemperatureFinite(loss, "loss")
  requireTemperatureFinite(acceptProbability, "accept probability")
  if loss <= 0.0:
    raise newException(ValueError, "loss must be positive")
  if acceptProbability <= 0.0 or acceptProbability >= 1.0:
    raise newException(ValueError, "accept probability must be in (0, 1)")
  when compileOption("infChecks"):
    try:
      result = -loss / ln(acceptProbability)
    except FloatOverflowDefect, FloatUnderflowDefect:
      raise newException(ValueError, "calibrated temperature must be finite")
  else:
    result = -loss / ln(acceptProbability)
  requireTemperatureFinite(result, "calibrated temperature")
  if result <= 0.0:
    raise newException(ValueError, "calibrated temperature underflowed")
