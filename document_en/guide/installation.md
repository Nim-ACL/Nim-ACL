# Installation and local checks

> Use the interfaces shipped with v0.5.3. Entries marked unavailable in the index are not shipped in this release.

Place `main.nim` in the repository root:

```nim
import atcoder/dsu
var d = initDSU(3)
discard d.merge(0, 1)
doAssert d.same(0, 1)
```

```sh
nim cpp --path:./src main.nim
```

From another directory, point `--path` at this repository's `src` directory.
The existing library policy uses `nim cpp`. An individual module compiling as C
does not establish C support for the entire library. The package minimum remains
Nim 2.2.4. Additional Nim 1.6.20 candidate and regression checks do not certify
the whole package on that version.

## Local Expander preview

```sh
python3 expander.py main.nim --lib . --source-ref HEAD --tool-source-ref HEAD --preview --output combined.nim
nim cpp -d:release --opt:speed combined.nim
```

This checks a local candidate. `--preview` does not mean that the source was
publicly released. Bundle/embed compilation also requires Python. The existing
README and Expander reference describe modes, provenance and content checks.
To check the AtCoder submission limit, add `--atcoder-size-check` to the
Expander command. It reports the final UTF-8 byte count, percentage and
remaining bytes on standard error. The limit is 524,288 bytes. If the
generated source exceeds it, the command exits with status 2 before replacing
the output. Chain a clipboard step with `&&` so it only runs after generation
succeeds. General-purpose expansion uses its usual behavior without this flag.

See [version scope](version_compatibility.html), [AtCoder practice2](https://atcoder.jp/contests/practice2?lang=en)
and [Library Checker coverage](library_checker_coverage.html). Local verification
and online AC are separate results.
