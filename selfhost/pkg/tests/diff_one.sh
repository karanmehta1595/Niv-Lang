#!/bin/bash
# OBSOLETE (S21): the old Rust niv is gone, so there is no reference to diff against; use tests/golden (run_all.sh).
# Usage: bash diff_one.sh <path/to/test.niv>
# Runs one test EXACTLY like run_all.sh does (same env, same path swap, stdout only) and shows the difference.
# "<" = nivc's program, ">" = niv run (the reference)
f="$1"; [ -f "$f" ] || { echo "no such file: $f"; exit 1; }
P="$(cd "$(dirname "$0")/.." && pwd)"; ROOT="$(cd "$P/../.." && pwd)"
export NIV_HOME="$P" NO_COLOR=1
N="$P/target/release/nivc"; REF=$(command -v niv || echo "$HOME/.cargo/bin/niv"); RT="$P/nvrt.a"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
inp=/dev/null; [ -f "${f%.niv}.in" ] && inp="${f%.niv}.in"
cd "$(dirname "$f")"
echo "[1/3] nivc builds the program ..."
"$N" llvm "$f" "$T/p.ll" "$P/runtime.ll" "$P/stdlib.niv" > "$T/build.txt" 2>&1 && clang -O0 -w "$T/p.ll" "$RT" -o "$T/prog" -lm >> "$T/build.txt" 2>&1 || { echo "BUILD FAILED:"; cat "$T/build.txt"; exit 1; }
echo "[2/3] nivc program runs ..."
( cd "$(dirname "$f")"; "$T/prog" < "$inp" ) > "$T/got.txt" 2>/dev/null; echo "exit $?" >> "$T/got.txt"
sed "s#$ROOT#ROOT#g" "$T/got.txt" > "$T/got.n" && mv "$T/got.n" "$T/got.txt"
echo "[3/3] niv run (reference) runs ..."
( cd "$(dirname "$f")"; env -u NIV_HOME "$REF" run "$f" < "$inp" ) > "$T/ref.txt" 2>/dev/null; echo "exit $?" >> "$T/ref.txt"
sed "s#$ROOT#ROOT#g" "$T/ref.txt" > "$T/ref.n" && mv "$T/ref.n" "$T/ref.txt"
echo "---- diff   (< = nivc,  > = niv run) ----"
diff "$T/got.txt" "$T/ref.txt" && echo "(no difference)"
echo "---- nivc output ----"; cat "$T/got.txt"
