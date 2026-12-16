when not declared ATCODER_FOLD_OPERATORS_HPP:
  const ATCODER_FOLD_OPERATORS_HPP* = 1
  import atcoder/extra/numeric/primitive_identities
  import atcoder/extra/other/internal/fold_impl

  template foldOperation(Element, op: untyped): untyped =
    block:
      when compiles((block:
        let typedOperation: proc(a, b: Element): Element = op
        typedOperation)):
        let typedOperation: proc(a, b: Element): Element = op
        typedOperation
      else:
        proc combine(a, b: Element): Element {.gensym.} = op(a, b)
        let typedOperation: proc(a, b: Element): Element = combine
        typedOperation

  template fold_associative*[T](v: openArray[T], f: untyped): T =
    foldWithOperation(v, foldOperation(T, f))

  proc foldWithIdentity[T](v: openArray[T], op: proc(a, b: T): T, identity: T): T =
    if v.len == 0:
      return identity
    foldWithOperation(v, op)

  template fold_associative*[T](v: openArray[T], op: untyped, identity: T): T =
    foldWithIdentity(v, foldOperation(T, op), identity)

  template foldWithProvider(v, op, provider: untyped): untyped =
    block:
      # Capture the view once without copying the underlying array. The
      # allocation for the reduction is owned by foldWithOperation.
      proc aggregate[T](input: openArray[T]): T {.gensym.} =
        mixin provider, op
        if input.len == 0:
          when compiles((block:
            let identity: T = provider(T)
            identity)):
            return provider(T)
          else:
            raise newException(ValueError, "empty aggregate requires a type provider or an explicit identity")
        fold_associative(input, op)
      aggregate(v)

  template allProd*[T](v: openArray[T]): T =
    foldWithProvider(v, `*`, one)

  template allSum*[T](v: openArray[T]): T =
    foldWithProvider(v, `+`, zero)

  template allProd*[T](v: openArray[T], identity: T): T =
    mixin `*`
    fold_associative(v, `*`, identity)

  template allSum*[T](v: openArray[T], identity: T): T =
    mixin `+`
    fold_associative(v, `+`, identity)
