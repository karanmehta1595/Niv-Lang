#!/bin/bash
# The Niv compiler upgrades ITSELF.  Run from anywhere:  bash selfhost/pkg/upgrade.sh
# It takes the nivc that is installed in ~/.niv, compiles the compiler source in this folder with it (A),
# compiles it again with A (B), checks that A and B are the very same program, and only then puts B into ~/.niv.
# The old one is kept as ~/.niv/nivc.old.  (The first nivc of your life comes from  bash selfhost/pkg/install.sh)
# A is made without tuning (-O0, quick) because only the text it writes is compared; B (the one you keep) is tuned (-O1).
# While it works it shows a bar 0-100% (an estimate from the times of the last run, kept in ~/.niv/upgrade_times).
# Before the 4 steps, the C part of the runtime (runtime/*.c) is built by the clang of THIS machine into nvrt.a (tools/build_rt.sh,
# one line per file with the seconds); every clang step links it, and it is installed in ~/.niv next to runtime.ll.
set -e
P="$(cd "$(dirname "$0")" && pwd)"
H="$HOME/.niv"
if [ ! -x "$H/nivc" ]; then echo "no nivc in $H yet - run once:  bash $P/install.sh"; exit 1; fi
# a nivc that knows `update` does the whole work itself (written in Niv: the steps, the times, the screen); the script below is only for the very first upgrade
# (and for the first one after nvrt.a came: an older nivc does not link it, so without ~/.niv/nvrt.a this script does the work)
if [ -z "$NIV_BASH_UPDATE" ] && [ -f "$H/nvrt.a" ] && [ "$("$H/nivc" updater-ok 2>/dev/null)" = "updater ok main" ]; then exec "$H/nivc" update "$@"; fi
W="${TMPDIR:-/tmp}/nivup"; rm -rf "$W"; mkdir -p "$W"
export NIV_HOME="$P"
echo "[0] the C part of the runtime (clang makes $P/nvrt.a)"
bash "$P/tools/build_rt.sh" "$P/nvrt.a" || { echo "STOPPED at: the C part of the runtime (see the lines above)"; exit 1; }
SRC="$P/src/ast.niv $P/src/lexer.niv $P/src/layout.niv $P/src/parser.niv $P/src/printer.niv $P/src/types.niv $P/src/codegen.niv $P/src/windowwords.niv $P/src/uiwords.niv $P/src/driver.niv $P/src/tools.niv $P/src/updater.niv $P/src/lsp.niv $P/src/release.niv $P/src/repl.niv $P/src/bench.niv $P/src/profile.niv $P/src/trace.niv $P/src/contwords.niv $P/src/main.niv"
TIMES="$H/upgrade_times"
# the expected seconds of the 4 steps (the last run's, or a first guess)
if [ -f "$TIMES" ] && [ "$(wc -w < "$TIMES")" -ge 4 ]; then read E1 E2 E3 E4 < "$TIMES" || true; else E1=35; E2=20; E3=80; E4=130; fi
TOTAL=$((E1 + E2 + E3 + E4)); [ "$TOTAL" -lt 1 ] && TOTAL=1
DONE_BEFORE=0; T1=0; T2=0; T3=0; T4=0
bar() { # percent label   -> a green bar with the percent in the middle (plain text when there are no colours)
  local pct=$1 label=$2 w=30 filled i ch txt pos line=""
  filled=$((pct * w / 100))
  txt=$(printf " %d%% " "$pct")
  pos=$(( (w - ${#txt}) / 2 ))
  if [ -n "$NO_COLOR" ] || [ ! -t 1 ]; then
    for ((i = 0; i < w; i++)); do if [ $i -lt $filled ]; then line="${line}#"; else line="${line}-"; fi; done
    printf "\r[%s] %3d%%  %s            " "$line" "$pct" "$label"
    return
  fi
  for ((i = 0; i < w; i++)); do
    ch=" "
    if [ $i -ge $pos ] && [ $i -lt $((pos + ${#txt})) ]; then ch="${txt:$((i - pos)):1}"; fi
    if [ $i -lt $filled ]; then line="${line}\033[1;97;42m${ch}"; else line="${line}\033[1;97;100m${ch}"; fi
  done
  printf "\r\033[32mCompiling\033[0m %b\033[0m  %s            " "$line" "$label"
}
# step N expected_seconds label command...   (runs the command, shows the bar while it works)
step() {
  local n=$1 exp=$2 label=$3; shift 3
  local start=$SECONDS pid pct el
  [ "$exp" -lt 1 ] && exp=1
  "$@" > "$W/step$n.log" 2>&1 &
  pid=$!
  while kill -0 $pid 2>/dev/null; do
    el=$((SECONDS - start))
    local part=$((el * 100 / exp)); [ $part -gt 99 ] && part=99
    pct=$(( (DONE_BEFORE * 100 + exp * part) / TOTAL ))
    [ $pct -gt 99 ] && pct=99
    bar $pct "$label  (${el}s)"
    sleep 1
  done
  if ! wait $pid; then printf "\n"; echo "STOPPED at: $label"; tail -20 "$W/step$n.log"; exit 1; fi
  local took=$((SECONDS - start))
  eval "T$n=$took"
  DONE_BEFORE=$((DONE_BEFORE + exp))
  bar $((DONE_BEFORE * 100 / TOTAL)) "$label  done (${took}s)"
}
step 1 $E1 "1/4 the installed nivc compiles the compiler" "$H/nivc" pkg "$W/a.ll" "$P/runtime.ll" $SRC
[ -f "$W/a.ll" ] || { printf "\n"; echo "STOPPED at: 1/4 the installed nivc could not compile the compiler:"; tail -20 "$W/step1.log"; exit 1; }
step 2 $E2 "2/4 clang makes program A (quick, no tuning)" clang -O0 -w "$W/a.ll" "$P/nvrt.a" -o "$W/nivc_a" -lm
step 3 $E3 "3/4 A compiles the compiler again" "$W/nivc_a" pkg "$W/b.ll" "$P/runtime.ll" $SRC
[ -f "$W/b.ll" ] || { printf "\n"; echo "STOPPED at: 3/4 A could not compile the compiler:"; tail -20 "$W/step3.log"; exit 1; }
step 4 $E4 "4/4 clang makes program B" clang -O1 -w "$W/b.ll" "$P/nvrt.a" -o "$W/nivc_b" -lm
printf "\n"
if ! cmp -s "$W/a.ll" "$W/b.ll"; then
  # A was made by the OLD installed nivc, B by A. They differ when the compiler's own way of writing code changed since the installed one.
  # The proof is then one round more: B compiles the compiler (C). If C is the same as B, the new compiler is a fixed point and B is good.
  printf "\n"; echo "A and B differ (the installed nivc is older than this source). One more round: B compiles the compiler (C), then B and C must be the same..."
  step 5 $E3 "5/5 B compiles the compiler (3rd round)" "$W/nivc_b" pkg "$W/c.ll" "$P/runtime.ll" $SRC
  printf "\n"
  [ -f "$W/c.ll" ] || { echo "STOPPED at: 5/5 B could not compile the compiler:"; tail -20 "$W/step5.log"; exit 1; }
  if ! cmp -s "$W/b.ll" "$W/c.ll"; then echo "DIFFERENT: the new compiler does not make itself the same (B and C differ too) - nothing was changed"; exit 1; fi
  echo "B == C: the new compiler makes itself the same. A differed only because the installed nivc is older. Going on."
fi
mkdir -p "$H"; echo "$T1 $T2 $T3 $T4" > "$TIMES"
cp "$H/nivc" "$H/nivc.old"
cp "$W/nivc_b" "$H/nivc.new" && mv "$H/nivc.new" "$H/nivc"
cp "$H/nivc" "$H/niv.new" && mv "$H/niv.new" "$H/niv"      # niv = a copy of nivc
cp "$P/runtime.ll" "$P/stdlib.niv" "$P/progress.sh" "$P/nvrt.a" "$H/"
echo "$P" > "$H/pkg_home"
# the SEED: the compiler as LLVM text, so the very first nivc can be made with clang alone (install.sh)
mkdir -p "$P/seed"; cp "$W/b.ll" "$P/seed/nivc.ll"
# the list of the standard library items (a program then reads only the items it writes by name)
"$H/nivc" stdindex "$P/stdlib.niv" > "$H/stdlib.idx.new" && mv "$H/stdlib.idx.new" "$H/stdlib.idx" && cp "$H/stdlib.idx" "$P/stdlib.idx"
# packages written in Niv (libs/<name>/*.niv) are read by name, no import; libs.idx lists their items
if [ -d "$P/libs" ]; then
  rm -rf "$H/libs"; cp -R "$P/libs" "$H/libs"
  "$H/nivc" libindex "$H/libs" > "$H/libs.idx.new" && mv "$H/libs.idx.new" "$H/libs.idx" && cp "$H/libs.idx" "$P/libs.idx"
fi
mkdir -p "$P/target/release"; rm -f "$P/target/release/nivc"; cp "$W/nivc_b" "$P/target/release/nivc"; codesign --force -s - "$P/target/release/nivc" >/dev/null 2>&1 || true
bar 100 "finished"; printf "\n"
echo "OK: nivc upgraded by itself.  Old one: $H/nivc.old"
