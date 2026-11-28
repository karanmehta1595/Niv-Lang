#!/bin/bash
# tests of `nivc repl` (S19).  usage: bash tests/repl/run.sh      (result: ALL OK or the diff;  WRITE=1 writes expected.txt)
#  - t*.in: lines given to `nivc repl` through a pipe (no terminal): values, let, fn/struct/enum/const, many lines, mistakes, lists, import, exit
#  - scenario.py: a real terminal (python3 pty): arrow keys (history), home/delete/backspace, Ctrl-C, Ctrl-D, paste, many lines, Hindi letters
export LC_ALL=C
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
N="$(cd "$(dirname "$N")" && pwd)/$(basename "$N")"
cd "$P/tests/repl"
T=$(mktemp -d)
mkdir -p $T/home $T/bin
# the repl builds its lines with the nivc that is on the PATH: here that is the nivc under test
ln -s "$N" $T/bin/nivc
export PATH=$T/bin:$PATH
for f in t*.in; do
  echo "== $f"
  HOME=$T/home timeout 300 "$N" repl < "$f" 2>&1
  echo "exit $?"
done > $T/got.txt
if command -v python3 >/dev/null 2>&1; then
  echo "== terminal (scenario.py)" >> $T/got.txt
  python3 scenario.py "$N" >> $T/got.txt 2>&1
fi
if [ -n "$WRITE" ]; then cp $T/got.txt expected.txt; echo written; rm -rf $T; exit 0; fi
if diff $T/got.txt expected.txt > $T/d.txt; then echo "ALL OK"; else cat $T/d.txt; fi
rm -rf $T
