#!/bin/bash
# Niv: ALL tests in one go.  usage:  bash selfhost/pkg/tests/run_all.sh        (Mac; needs ~/.niv/nivc or target/release/nivc, clang, python3)
#   1) cg_* programs (tests/cg_*.niv, tests/err_go49, tests/ll_only)  -> nivc llvm -> clang -> run -> compare
#   2) tests/driver/run.sh   3) tests/lsp/run.sh   4) corpus (examples/*.niv, examples/lessons/*)   5) A==B (stage1 == stage2)
# The LAST line is always:  TESTS: pass/total   (failing names are printed before it as "FAIL: <name>").
# What a program's output is compared with:  tests/golden/<group>__<name>.out if it exists, else the old Rust `niv run`
#   (when `niv` is found), else only "compiles + runs" is checked (counted, marked "no-ref" in the summary).
# Env: NIVC=path  JOBS=4  SKIP_AB=1 (skip step 5)  ONLY=cg|driver|s18|s29|os|convert|lsp|corpus|ab  WRITE=1 (write golden from nivc's own output)  TMO=20 (seconds per program)
P="$(cd "$(dirname "$0")/.." && pwd)"          # selfhost/pkg
ROOT="$(cd "$P/../.." && pwd)"                 # Niv project folder
export NIV_HOME="$P" NO_COLOR=1
JOBS=${JOBS:-4}; TMO=${TMO:-20}
N=${NIVC:-}
if [ -z "$N" ]; then
  if [ -x "$P/target/release/nivc" ]; then N="$P/target/release/nivc"; elif [ -x "$HOME/.niv/nivc" ]; then N="$HOME/.niv/nivc"; fi
fi
REF=""   # the old Rust `niv` is gone (S21: niv = a copy of nivc): programs are compared with tests/golden only
TO=""; command -v timeout >/dev/null 2>&1 && TO=timeout; [ -z "$TO" ] && command -v gtimeout >/dev/null 2>&1 && TO=gtimeout
RT="$P/nvrt.a"       # the C part of the runtime (built below by tools/build_rt.sh with the clang of this machine); linked into every test program
export P ROOT N REF TO TMO WRITE RT

# ---------- one program:  run_all.sh --one <group> <file-or-dir> ----------
# prints exactly one line:  PASS|FAIL|SKIP <group>/<name> [note]
if [ "$1" = "--one" ]; then
  g=$2; f=$3; name=$(basename "$f" .niv); id="$g/$name"
  case "$name" in *window*) echo "SKIP $id (window: OS layer needs a Mac and a person to look)"; exit 0;; esac
  T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
  inp=/dev/null; [ -f "${f%.niv}.in" ] && inp="${f%.niv}.in"

  wantfail=0; case "$g" in err) wantfail=1;; esac; case "$name" in *_err_*|*_crash*) wantfail=1;; esac
  cd "$(dirname "$f")" 2>/dev/null || cd "$T"
  if [ -d "$f" ]; then
    "$N" build "$f" -o "$T/prog" > "$T/build.txt" 2>&1; bst=$?
  else
    "$N" llvm "$f" "$T/p.ll" "$P/runtime.ll" "$P/stdlib.niv" > "$T/build.txt" 2>&1; bst=$?
    if [ $bst -eq 0 ]; then clang -O0 -w "$T/p.ll" "$RT" -o "$T/prog" -lm >> "$T/build.txt" 2>&1; bst=$?; fi
  fi
  if [ $bst -ne 0 ]; then
    if [ $g = err ]; then   # a compile stop is the expected result here; compare the message with golden if there is one
      got=$(sed 's#'"$P"'#PKG#g' "$T/build.txt"); gold="$P/tests/golden/${g}__${name}.out"
      if [ -n "$WRITE" ]; then mkdir -p "$P/tests/golden"; printf '%s\n' "$got" > "$gold"; echo "PASS $id (golden written)"; exit 0; fi
      if [ -f "$gold" ] && [ "$got" != "$(cat "$gold")" ]; then echo "FAIL $id (error text changed)"; else echo "PASS $id (stops as expected)"; fi
    else echo "FAIL $id (build: $(head -c 120 "$T/build.txt" | tr '\n' ' '))"; fi
    exit 0
  fi
  if [ $g = err ]; then echo "FAIL $id (should have stopped at build)"; exit 0; fi
  ( cd "$(dirname "$f")"; if [ -n "$TO" ]; then $TO "$TMO" "$T/prog" < "$inp"; else "$T/prog" < "$inp"; fi ) > "$T/got.txt" 2>/dev/null; echo "exit $?" >> "$T/got.txt"
  sed "s#$ROOT#ROOT#g" "$T/got.txt" > "$T/got.n" && mv "$T/got.n" "$T/got.txt"   # a golden file must not hold the path of this machine
  gold="$P/tests/golden/${g}__${name}.out"
  if [ -n "$WRITE" ]; then mkdir -p "$P/tests/golden"; cp "$T/got.txt" "$gold"; echo "PASS $id (golden written)"; exit 0; fi
  [ "$g" = ll ] && [ -f "${f%.niv}.expected" ] && { ( cat "${f%.niv}.expected"; [ "$(tail -n 1 "${f%.niv}.expected")" = "exit 0" ] || echo "exit 0" ) > "$T/ref.txt"; cmp -s "$T/got.txt" "$T/ref.txt" && echo "PASS $id" || echo "FAIL $id (differs from .expected)"; exit 0; }
  if [ -f "$gold" ]; then cmp -s "$T/got.txt" "$gold" && echo "PASS $id" || echo "FAIL $id (differs from golden)"; exit 0; fi
  if [ -n "$REF" ] && [ ! -d "$f" ]; then
    ( cd "$(dirname "$f")"; if [ -n "$TO" ]; then $TO "$TMO" env -u NIV_HOME "$REF" run "$f" < "$inp"; else env -u NIV_HOME "$REF" run "$f" < "$inp"; fi ) > "$T/ref.txt" 2>/dev/null; echo "exit $?" >> "$T/ref.txt"
    sed "s#$ROOT#ROOT#g" "$T/ref.txt" > "$T/ref.n" && mv "$T/ref.n" "$T/ref.txt"   # same path swap as got.txt, else a program that prints its folder always differs
    if cmp -s "$T/got.txt" "$T/ref.txt"; then echo "PASS $id"; else echo "FAIL $id (differs from niv run)"; fi; exit 0
  fi
  # no reference: it compiled and ran; a program that is meant to stop must really stop
  last=$(tail -1 "$T/got.txt")
  if [ $wantfail = 1 ]; then [ "$last" != "exit 0" ] && echo "PASS $id (no-ref, stopped)" || echo "FAIL $id (should stop with an error)"
  else [ "$last" = "exit 0" ] && echo "PASS $id (no-ref)" || echo "FAIL $id ($last)"; fi
  exit 0
fi

# ---------- main ----------
SELF="$P/tests/run_all.sh"
R=$(mktemp -d); trap 'rm -rf "$R"' EXIT
: > "$R/all.txt"
want() { [ -z "$ONLY" ] || [ "$ONLY" = "$1" ]; }
say() { printf '[%ss] %s\n' "$SECONDS" "$*" >&2; }
if [ -z "$N" ] || [ ! -x "$N" ]; then say "STOP: nivc nahi mila (NIVC=... ya ~/.niv/nivc ya selfhost/pkg/target/release/nivc)"; echo "TESTS: 0/0"; exit 2; fi
command -v clang >/dev/null 2>&1 || { say "STOP: clang nahi mila"; echo "TESTS: 0/0"; exit 2; }
say "nivc=$N  ref=${REF:-none}  jobs=$JOBS"
say "[0] the C part of the runtime (nvrt.a)"
bash "$P/tools/build_rt.sh" "$RT" >&2 || { say "STOP: nvrt.a could not be built"; echo "TESTS: 0/0"; exit 2; }

runlist() { # file with lines "<group> <path>"
  tr '\n' '\0' < "$1" | xargs -0 -n1 -P "$JOBS" bash -c 'g=${0%% *}; f=${0#* }; bash "'"$SELF"'" --one "$g" "$f"' | tee -a "$R/all.txt"
}
if want cg; then
  say "[1] cg_* programs"
  : > "$R/cg.lst"
  for f in "$P"/tests/cg_*.niv; do echo "cg $f" >> "$R/cg.lst"; done
  for f in "$P"/tests/err_go49/*.niv; do echo "err $f" >> "$R/cg.lst"; done
  for f in "$P"/tests/err_vec2/*.niv; do echo "err $f" >> "$R/cg.lst"; done
  for f in "$P"/tests/ll_only/*.niv; do echo "ll $f" >> "$R/cg.lst"; done
  runlist "$R/cg.lst"
fi
if want driver; then
  say "[2] tests/driver"
  out=$(NIVC="$N" bash "$P/tests/driver/run.sh" 2>&1)
  if [ "$(printf '%s' "$out" | tail -1)" = "ALL OK" ] && [ "$(printf '%s\n' "$out" | wc -l | tr -d ' ')" = 1 ]; then echo "PASS driver/run.sh" >> "$R/all.txt"
  else echo "FAIL driver/run.sh (see $R-driver.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-driver.txt"; fi
fi
if want s18; then
  say "[2b] tests/s18 (package rules: main file, one file on its own, detach)"
  out=$(NIVC="$N" bash "$P/tests/s18/run.sh" 2>&1)
  if [ "$out" = "ALL OK" ]; then echo "PASS s18/run.sh" >> "$R/all.txt"; else echo "FAIL s18/run.sh (see $R-s18.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-s18.txt"; fi
fi
if want s29; then
  say "[2b2] tests/s29 (the same function name in two files of one package)"
  out=$(NIVC="$N" bash "$P/tests/s29/run.sh" 2>&1)
  if [ "$out" = "ALL OK" ]; then echo "PASS s29/run.sh" >> "$R/all.txt"; else echo "FAIL s29/run.sh (see $R-s29.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-s29.txt"; fi
fi
if want os; then
  say "[2c] tests/os (window { }: every word + mistakes, with NV_WIN_DUMP=1, no window opens)"
  # the scripts write their live progress ([n/total] title (Ns)) on stderr: it is left alone, so it shows on the terminal; only stdout is compared
  out=$(NIVC="$N" bash "$P/tests/os/run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/run.sh" >> "$R/all.txt"; else echo "FAIL os/run.sh (see $R-os.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-os.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/panel_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/panel_run.sh" >> "$R/all.txt"; else echo "FAIL os/panel_run.sh (see $R-panel.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-panel.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/show_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/show_run.sh" >> "$R/all.txt"; else echo "FAIL os/show_run.sh (see $R-show.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-show.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/textbox_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/textbox_run.sh" >> "$R/all.txt"; else echo "FAIL os/textbox_run.sh (see $R-textbox.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-textbox.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/editor_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/editor_run.sh" >> "$R/all.txt"; else echo "FAIL os/editor_run.sh (see $R-editor.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-editor.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/rect_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/rect_run.sh" >> "$R/all.txt"; else echo "FAIL os/rect_run.sh (see $R-rect.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-rect.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/hairline_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/hairline_run.sh" >> "$R/all.txt"; else echo "FAIL os/hairline_run.sh (see $R-hairline.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-hairline.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/terminal_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/terminal_run.sh" >> "$R/all.txt"; else echo "FAIL os/terminal_run.sh (see $R-terminal.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-terminal.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/key_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/key_run.sh" >> "$R/all.txt"; else echo "FAIL os/key_run.sh (see $R-key.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-key.txt"; fi
  out=$(bash "$P/tests/os/key_names_check.sh")
  case "$out" in "ALL OK"*) echo "PASS os/key_names_check.sh" >> "$R/all.txt";; *) echo "FAIL os/key_names_check.sh" >> "$R/all.txt";; esac
  out=$(NIVC="$N" bash "$P/tests/os/multiwin_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/multiwin_run.sh" >> "$R/all.txt"; else echo "FAIL os/multiwin_run.sh (see $R-multiwin.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-multiwin.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/scroll_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/scroll_run.sh" >> "$R/all.txt"; else echo "FAIL os/scroll_run.sh (see $R-scroll.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-scroll.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/container_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/container_run.sh" >> "$R/all.txt"; else echo "FAIL os/container_run.sh (see $R-container.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-container.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/list_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/list_run.sh" >> "$R/all.txt"; else echo "FAIL os/list_run.sh (see $R-list.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-list.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/tree_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/tree_run.sh" >> "$R/all.txt"; else echo "FAIL os/tree_run.sh (see $R-tree.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-tree.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/mac_integration_run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS os/mac_integration_run.sh" >> "$R/all.txt"; else echo "FAIL os/mac_integration_run.sh (see $R-macint.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-macint.txt"; fi
  out=$(NIVC="$N" bash "$P/tests/os/link_check.sh" 2>/dev/null)
  if [ "$out" = "ALL OK" ]; then echo "PASS os/link_check.sh" >> "$R/all.txt"; else echo "FAIL os/link_check.sh (see $R-link.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-link.txt"; fi
  echo "SKIP os/gui (window: OS layer needs a Mac and a person to look; programs in tests/os/gui)" | tee -a "$R/all.txt" >&2
fi
if want convert; then
  say "[2d] tests/convert (S44: float int uint string in three ways, right and wrong)"
  out=$(NIVC="$N" bash "$P/tests/convert/run.sh")
  if [ "$out" = "ALL OK" ]; then echo "PASS convert/run.sh" >> "$R/all.txt"; else echo "FAIL convert/run.sh (see $R-convert.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-convert.txt"; fi
fi
if want lsp; then
  say "[3] tests/lsp"
  if ! command -v python3 >/dev/null 2>&1; then echo "FAIL lsp/run.sh (python3 nahi mila)" >> "$R/all.txt"
  else
    out=$(NIVC="$N" bash "$P/tests/lsp/run.sh" 2>&1)
    if [ "$out" = "ALL OK" ]; then echo "PASS lsp/run.sh" >> "$R/all.txt"; else echo "FAIL lsp/run.sh (see $R-lsp.txt)" >> "$R/all.txt"; printf '%s\n' "$out" | head -40 > "${R}-lsp.txt"; fi
  fi
fi
if want corpus; then
  say "[4] corpus (examples + lessons)"
  : > "$R/co.lst"
  for f in "$ROOT"/examples/*.niv "$ROOT"/examples/lessons/*.niv; do [ -f "$f" ] && echo "corpus $f" >> "$R/co.lst"; done
  for d in "$ROOT"/examples/*/ "$ROOT"/examples/lessons/*/; do d=${d%/}; [ -f "$d/pack.kind" -o -f "$d/package.kind" ] && echo "corpus $d" >> "$R/co.lst"; done
  runlist "$R/co.lst"
fi
if want ab && [ -z "$SKIP_AB" ]; then
  say "[5] A==B (stage1 == stage2, a few minutes)"
  SRC=""; for m in ast lexer layout parser printer types codegen windowwords uiwords driver tools updater lsp release repl bench profile trace contwords; do SRC="$SRC $P/src/$m.niv"; done; SRC="$SRC $P/src/main.niv"
  W="$R/ab"; mkdir -p "$W"
  if "$N" pkg "$W/a.ll" "$P/runtime.ll" $SRC > "$W/1.log" 2>&1 && clang -O0 -w "$W/a.ll" "$RT" -o "$W/nivc_a" -lm >> "$W/1.log" 2>&1 \
     && "$W/nivc_a" pkg "$W/b.ll" "$P/runtime.ll" $SRC > "$W/2.log" 2>&1; then
    if cmp -s "$W/a.ll" "$W/b.ll"; then echo "PASS ab/stage1==stage2" >> "$R/all.txt"; else echo "FAIL ab/stage1==stage2 (a.ll and b.ll differ)" >> "$R/all.txt"; fi
  else echo "FAIL ab/stage1==stage2 (a stage could not build: $(tail -c 200 "$W/1.log" "$W/2.log" 2>/dev/null | tr '\n' ' '))" >> "$R/all.txt"; fi
fi

sort -k2 "$R/all.txt" > "$R/sorted.txt"
pass=$(grep -c '^PASS' "$R/sorted.txt"); fail=$(grep -c '^FAIL' "$R/sorted.txt"); skip=$(grep -c '^SKIP' "$R/sorted.txt"); noref=$(grep -c 'no-ref' "$R/sorted.txt")
grep '^SKIP' "$R/sorted.txt" | sed 's/^/skipped (not counted): /' | cut -c1-200
[ "$noref" -gt 0 ] && echo "note: $noref programs had no reference (only compile+run checked); WRITE=1 makes golden files"
grep '^FAIL' "$R/sorted.txt" | sed 's/^FAIL /FAIL: /'
total=$((pass + fail))
echo "$pass/$total | ${HOSTNAME:-this machine} | $(date '+%F %T') | SKIP $skip (window) | $(grep '^FAIL' "$R/sorted.txt" | sed 's/^FAIL //; s/ (.*//' | tr '\n' ' ' | sed 's/^/FAIL: /')" > "$P/../reports/last_tests_$(uname -s).txt" 2>/dev/null
echo "TESTS: $pass/$total"
[ "$fail" -eq 0 ] && [ "$total" -gt 0 ]
