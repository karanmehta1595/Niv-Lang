#!/bin/bash
# tests of `nivc lsp` with a real client (python3).  usage: bash tests/lsp/run.sh   (result: ALL OK or the diff; WRITE=1 writes expected.txt)
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
cd "$P/tests/lsp"
T=$(mktemp -d)
python3 scenario.py "$N" > $T/got.txt 2>&1
if [ -n "$WRITE" ]; then cp $T/got.txt expected.txt; echo written; rm -rf $T; exit 0; fi
if diff $T/got.txt expected.txt > $T/d.txt; then echo "ALL OK"; else cat $T/d.txt; fi
rm -rf $T
