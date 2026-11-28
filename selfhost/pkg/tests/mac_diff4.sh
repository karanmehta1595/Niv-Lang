#!/bin/bash
# S11: the 4 tests that came out different from `niv run` on the Mac: compiled output (nivc + clang + nvrt.a) against `niv run` output, with the diff.
# usage:  bash ~/Desktop/Codes/Calculator_Practice/Niv/selfhost/pkg/tests/mac_diff4.sh
# env:    NIVC=<nivc to test>  (default: selfhost/pkg/target/release/nivc, else ~/.niv/nivc)   REF=<niv>   ONLY=<part of a name>
# It prints a line for every step with the seconds, then PASS/FAIL per test (+ the diff), and the last line  TESTS: pass/total
P="$(cd "$(dirname "$0")/.." && pwd)"; ROOT="$(cd "$P/../.." && pwd)"
export NIV_HOME="$P" NO_COLOR=1
N="${NIVC:-}"; if [ -z "$N" ]; then if [ -x "$P/target/release/nivc" ]; then N="$P/target/release/nivc"; else N="$HOME/.niv/nivc"; fi; fi
REF="${REF:-}"; if [ -z "$REF" ]; then if command -v niv >/dev/null 2>&1; then REF="$(command -v niv)"; else REF="$ROOT/target/release/niv"; fi; fi
say() { printf '[%3ss] %s\n' "$SECONDS" "$*"; }
[ -x "$N" ] || { echo "no nivc at $N"; echo "TESTS: 0/0"; exit 2; }
[ -x "$REF" ] || { echo "no niv (the old Rust one) at $REF - give it:  REF=/path/to/niv bash $0"; echo "TESTS: 0/0"; exit 2; }
say "nivc=$N  niv=$REF"
say "nvrt.a (the C part of the runtime, clang of this Mac)"
bash "$P/tools/build_rt.sh" "$P/nvrt.a" || { echo "TESTS: 0/0"; exit 2; }
T="$(mktemp -d "${TMPDIR:-/tmp}/s11diff.XXXXXX")"; trap 'rm -rf "$T"' EXIT
pass=0; total=0
for t in "cg_files_more|$P/tests|cg_files_more.niv" "cg_math_path_random|$P/tests|cg_math_path_random.niv" "files_modules|$ROOT/examples|files_modules.niv" "27_math_args_env_stdin|$ROOT/examples/lessons|27_math_args_env_stdin.niv"; do
  id="${t%%|*}"; rest="${t#*|}"; dir="${rest%%|*}"; file="$dir/${rest#*|}"
  case "$id" in *"${ONLY:-}"*) ;; *) continue;; esac
  total=$((total + 1))
  say "$id: nivc makes the LLVM text"
  if ! ( cd "$dir" && "$N" llvm "$file" "$T/$id.ll" "$P/runtime.ll" "$P/stdlib.niv" ) > "$T/$id.build" 2>&1; then echo "FAIL $id (nivc)"; head -5 "$T/$id.build"; continue; fi
  say "$id: clang links it with nvrt.a"
  if ! clang -O0 -w "$T/$id.ll" "$P/nvrt.a" -o "$T/$id.bin" -lm >> "$T/$id.build" 2>&1; then echo "FAIL $id (clang)"; head -8 "$T/$id.build"; continue; fi
  say "$id: run the compiled program"
  ( cd "$dir" && "$T/$id.bin" < /dev/null > "$T/$id.got" 2>/dev/null; echo "exit $?" >> "$T/$id.got" )
  say "$id: run  niv run  (the reference, slow: Rust compiles first)"
  ( cd "$dir" && "$REF" run "$file" < /dev/null > "$T/$id.ref" 2>/dev/null; echo "exit $?" >> "$T/$id.ref" )
  if cmp -s "$T/$id.got" "$T/$id.ref"; then echo "PASS $id"; pass=$((pass + 1))
  else echo "FAIL $id   (- = niv run, + = compiled)"; diff -u "$T/$id.ref" "$T/$id.got" | sed -n '3,40p'; fi
done
say "done"
echo "TESTS: $pass/$total"
[ "$pass" -eq "$total" ]
