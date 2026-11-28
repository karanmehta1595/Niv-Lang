#!/bin/bash
# S29: two files of one package write the SAME function name; file.fn() picks the file, a bare fn() inside a file is that file's own.
# usage: NIVC=path bash tests/s29/run.sh      prints ALL OK or the differences (works on any machine with clang, no window)
P="$(cd "$(dirname "$0")/../.." && pwd)"
export NIV_HOME="$P" NO_COLOR=1
N=${NIVC:-$HOME/.niv/nivc}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/pk/src"
printf 'name = "pk"\nversion = "0.1.0"\nyear = "2026"\n' > "$T/pk/pack.kind"
cat > "$T/pk/src/mera.niv" <<'X'
fn square(x: Int) -> Int { x * x }
fn twice(x: Int) -> Int { square(x) + square(x) }
X
cat > "$T/pk/src/tera.niv" <<'X'
fn square(x: Int) -> Int { x * x * x }
fn show(x: Int) { print("tera cube {square(x)}") }
X
cat > "$T/pk/src/main.niv" <<'X'
fn square(x: Int) -> Int { x + 1000 }
print(mera.square(7))
print(tera.square(2))
print(mera.twice(3))
tera.show(3)
print(square(1))
print("{mera.square(2)} {tera.square(2)}")
X
cd "$T/pk" && "$N" build . -o "$T/out" > "$T/build.txt" 2>&1 || { echo "FAIL build:"; head -12 "$T/build.txt"; exit 1; }
"$T/out" > "$T/got.txt"
printf '49\n8\n18\ntera cube 27\n1001\n4 8\n' > "$T/want.txt"
if diff "$T/want.txt" "$T/got.txt" > "$T/d.txt"; then echo "ALL OK"; else echo "DIFF:"; cat "$T/d.txt"; exit 1; fi
