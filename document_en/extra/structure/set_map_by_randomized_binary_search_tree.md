# Ordered sets and maps backed by the legacy RBST

Maintain sets or maps in key order with bound searches and rank queries.

## Generic-instantiation reproducer

> **Known library failure** The v0.5.3 check failed with Nim 1.6.20, 2.2.4, 2.2.10.

```nim
import atcoder/extra/structure/set_map_by_randomized_binary_search_tree
var s = initSortedSet[int]()
s.insert(4)
doAssert s.contains(4)
```

## Contract and alternatives

`initSortedSet`, `initSortedMap` and their multi variants create ordered containers. Search follows a path whose length depends on tree height. The example above passes with Nim 1.6.20, 2.2.4, and 2.2.10 on the current parent-aware implementation. The [sequence tree](randomized_binary_search_tree_with_parent.html) is a separate API with a verified minimal example.

Set and map constructors, including the multiset and multimap forms, use the parent-aware RBST backend. Searches and rank queries follow a path proportional to tree height. Initialize a new instance to get its own sentinels. Copies share nodes and are not independent mutable containers. Use the [sequence tree](randomized_binary_search_tree_with_parent.html) for positional split, merge, aggregates, or lazy updates.
