#!/bin/bash
set -euo pipefail
packet=$(cd "$(dirname "$0")" && pwd)
url=https://github.com/chaemon/nim-gmp.git
pin=ea2802c38069da4df121968dc9e2d6454a295d13
destination=${1:?new directory}
test ! -e "$destination"
git init -q "$destination"
git -C "$destination" fetch -q --no-tags --depth=1 "$url" "$pin"
git -C "$destination" switch -q --detach FETCH_HEAD
test "$(git -C "$destination" rev-parse HEAD)" = "$pin"
git -C "$destination" apply --check --unidiff-zero "$packet/gmp-prerequisite.patch"
git -C "$destination" apply --index --unidiff-zero "$packet/gmp-prerequisite.patch"
git -C "$destination" diff --cached --check
tree=$(git -C "$destination" write-tree)
test "$tree" = 4e613ae106ff49ce678c190d99ae934b581c6ef9
printf 'upstream=%s\ncommit=%s\npatched_tree=%s\n' "$url" "$pin" "$tree"
