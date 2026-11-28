#!/bin/bash
# tests of `nivc bench`, `nivc profile`, `nivc trace` (S20).  usage: bash tests/bench/run.sh   (result: ALL OK or the diff;  WRITE=1 writes expected.txt)
# Numbers of a clock are never compared: only the shape (which words, how many lines) and the exact order of a trace.
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
N="$(cd "$(dirname "$N")" && pwd)/$(basename "$N")"
cd "$P/tests/bench"
T=$(mktemp -d)
mkdir -p $T/home $T/bin
ln -s "$N" $T/bin/nivc
export PATH=$T/bin:$PATH HOME=$T/home TMPDIR=$T
# shape of a bench / profile report: numbers and time units become N and U
shape() { perl -pe 's/[0-9]+\.[0-9]+ (ps|ns|us|ms|s)\b/T/g; s/\b[0-9]+ (ps|ns|us|ms|s)\b/T/g; s/[0-9]+\.[0-9]%/P/g; s/\b[0-9]+\b/N/g'; }
{
echo "== bench program";            nivc bench fib.niv -n 3 2>&1 | shape
echo "== bench program, no -n";      nivc bench fib.niv 2>&1 | shape
echo "== bench fn with args";        nivc bench fib.niv --fn fib --args "10" -n 4 2>&1 | shape
echo "== bench fn two args";         nivc bench fib.niv --fn add --args "2, 3" -n 4 2>&1 | shape
echo "== bench fn gives nothing";    nivc bench fib.niv --fn say_hi -n 4 2>&1 | shape
echo "== bench errors"
echo "-- no such file";              nivc bench nofile.niv 2>&1 | head -3
echo "-- compile error";             nivc bench bad.niv 2>&1 | head -3
echo "-- program stops with 3";      nivc bench stops.niv -n 2 2>&1 | grep -v '^ *|' | shape
echo "-- -n abc";                    nivc bench fib.niv -n abc 2>&1 | head -2
echo "-- -n 0";                      nivc bench fib.niv -n 0 2>&1 | head -2
echo "-- unknown option";            nivc bench fib.niv --nope 2>&1 | head -2
echo "-- args without fn";           nivc bench fib.niv --args 3 2>&1 | head -2
echo "-- no such fn";                nivc bench fib.niv --fn nothing 2>&1 | head -2
echo "-- two files";                 nivc bench fib.niv tree.niv 2>&1 | head -2
echo "== package folder";           nivc bench pkg1 --fn sq --args 7 -n 3 2>&1 | shape; nivc bench pkg1 -n 2 2>&1 | shape; nivc trace pkg1 2>&1
echo "-- tiny function is not dropped"; nivc bench pkg1 --fn sq --args 7 -n 3 2>&1 | grep -c " 0 ps"
echo "== profile";                   nivc profile heavy.niv --hz 2000 2>&1 | head -4 | shape
echo "-- profile top function";      nivc profile heavy.niv --hz 2000 --top 1 2>&1 | grep -c ' fib$'
echo "-- profile errors";            nivc profile nofile.niv 2>&1 | head -2; nivc profile stops.niv 2>&1 | head -3 | shape; nivc profile heavy.niv --hz 5 2>&1 | head -2
echo "== trace tree";                nivc trace tree.niv 2>&1
echo "== trace depth 0";             nivc trace tree.niv --depth 0 2>&1
echo "== trace depth 1";             nivc trace tree.niv --depth 1 2>&1
echo "== trace limit 3";             nivc trace tree.niv --limit 3 2>&1
echo "== trace all has more";        nivc trace tree.niv --all 2>&1 | grep -c ' '
echo "-- trace errors";              nivc trace nofile.niv 2>&1 | head -2; nivc trace tree.niv --limit 0 2>&1 | head -2; nivc trace stops.niv 2>&1 | head -3
echo "== old commands still there";  nivc help 2>&1 | grep -c -E 'nivc (bench|profile|trace)'
} > $T/got.txt
if [ -n "$WRITE" ]; then cp $T/got.txt expected.txt; echo written; rm -rf $T; exit 0; fi
if diff $T/got.txt expected.txt > $T/d.txt; then echo "ALL OK"; else cat $T/d.txt; fi
rm -rf $T
