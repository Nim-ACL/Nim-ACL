when not declared(ATCODER_EXTRA_HEURISTIC_EXPERIMENT_PARAMETERS_HPP):
  const ATCODER_EXTRA_HEURISTIC_EXPERIMENT_PARAMETERS_HPP* = 1
  when defined(naclAhcExperiment):
    import std/[os, json, strutils, math]

    let experimentParameters = block:
      let text = getEnv("NACL_AHC_PARAMETERS", "{}")
      let parsed = parseJson(text)
      if parsed.kind != JObject:
        raise newException(ValueError, "NACL_AHC_PARAMETERS must be an object")
      parsed

    proc experimentParameter*[T: SomeInteger or SomeFloat or bool or string](name: string; fallback: T): T =
      if not experimentParameters.hasKey(name): return fallback
      let node = experimentParameters[name]
      when T is bool:
        if node.kind != JBool: raise newException(ValueError, "expected bool: " & name)
        result = node.getBool()
      elif T is string:
        if node.kind != JString: raise newException(ValueError, "expected string: " & name)
        result = node.getStr()
      elif T is SomeInteger:
        if node.kind != JInt: raise newException(ValueError, "expected integer: " & name)
        let value = node.getBiggestInt()
        when T is SomeUnsignedInt:
          if value < 0 or uint64(value) > uint64(T.high): raise newException(ValueError, "integer parameter out of range: " & name)
        else:
          if value < int64(T.low) or value > int64(T.high): raise newException(ValueError, "integer parameter out of range: " & name)
        result = T(value)
      else:
        if node.kind notin {JInt, JFloat}: raise newException(ValueError, "expected numeric: " & name)
        let value = node.getFloat()
        if classify(value) in {fcNaN, fcInf, fcNegInf} or abs(value) > float(T.high):
          raise newException(ValueError, "floating parameter out of range: " & name)
        result = T(value)
        if classify(float(result)) in {fcNaN, fcInf, fcNegInf}:
          raise newException(ValueError, "floating parameter out of range: " & name)

    proc experimentSeed*(fallback: int64): int64 =
      if existsEnv("NACL_AHC_SEED"):
        result = parseBiggestInt(getEnv("NACL_AHC_SEED"))
      else:
        result = fallback
  else:
    template experimentParameter*(name, fallback: untyped): untyped = fallback
    template experimentSeed*(fallback: untyped): untyped = fallback
