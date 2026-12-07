# Shared variables per type

Declare one global variable per type and access its storage.

## Minimal example

```nim
import atcoder/extra/other/static_var
staticVar SomeInteger:
  visits: int
int$.visits = 7
int32$.visits = 3
doAssert int$.visits == 7
doAssert int32$.visits == 3
doAssert get_global_addr_of_visits(int)[] == 7
```

## Recommended API

Declare name: Type inside `staticVar TypeClass:`. `T$.name` accesses the generated getter storage; `get_global_addr_of_name(T)` returns its pointer. A type-dependent declaration can use the generated type parameter U, such as `name: U.type`.

## Preconditions and limitations

This is neither an instance field nor implicit self. All calls for the same actual type share state; type aliases need not create separate storage. There is no thread-local or synchronization facility. Generated getters are ordinary exported names, so choose field names/scopes that avoid collisions.

## Cost and alternatives

Access is O(1), with one storage location per instantiated type/field. The macro uses text plus parseStmt rather than guaranteeing arbitrary name hygiene. Use ordinary object fields when each state instance needs independent values.

[Examples with existing APIs](../../guide/api_examples.html) · [Version scope](../../guide/version_compatibility.html)
