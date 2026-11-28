#!/bin/bash
# tests/std: compress, encrypt, random bytes (S23).  usage:  bash selfhost/pkg/tests/std/run.sh
# Every s23_*.niv is made with nivc (llvm) + clang, run, and its output compared with expected/<name>.out.
# Lines that start with "ok" must stay "ok"; a line that starts with FAIL is a failure.  WRITE=1 writes the expected files.
# The last line:  STD: pass/total
P="$(cd "$(dirname "$0")/../.." && pwd)"
H="$(cd "$(dirname "$0")" && pwd)"
export NIV_HOME="$P" NO_COLOR=1
N=${NIVC:-$HOME/.niv/nivc}
[ -x "$N" ] || { echo "no nivc ($N)"; exit 1; }
bash "$P/tools/build_rt.sh" "$P/nvrt.a" > /dev/null || exit 1
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
pass=0; total=0
for f in "$H"/s23_*.niv; do
  name=$(basename "$f" .niv); total=$((total + 1)); t0=$SECONDS
  printf '%-16s ' "$name"
  if ! "$N" llvm "$f" "$T/p.ll" "$P/runtime.ll" "$P/stdlib.niv" > "$T/b.txt" 2>&1 || ! clang -O0 -w "$T/p.ll" "$P/nvrt.a" -o "$T/prog" -lm >> "$T/b.txt" 2>&1; then
    echo "FAIL (build: $(head -c 200 "$T/b.txt" | tr '\n' ' '))"; continue
  fi
  ( cd "$H"; "$T/prog" ) > "$T/got.txt" 2>&1; echo "exit $?" >> "$T/got.txt"
  if [ -n "$WRITE" ]; then mkdir -p "$H/expected"; cp "$T/got.txt" "$H/expected/$name.out"; fi
  if grep -q '^FAIL' "$T/got.txt"; then echo "FAIL ($(grep -m1 '^FAIL' "$T/got.txt"))"; continue; fi
  if [ -f "$H/expected/$name.out" ] && ! cmp -s "$T/got.txt" "$H/expected/$name.out"; then echo "FAIL (differs from expected/$name.out)"; diff "$T/got.txt" "$H/expected/$name.out" | head -5; continue; fi
  pass=$((pass + 1)); echo "ok ($((SECONDS - t0))s, $(grep -c '^ok' "$T/got.txt") checks)"
done
echo "STD: $pass/$total"
[ "$pass" = "$total" ] && echo "tests/std ALL OK"
