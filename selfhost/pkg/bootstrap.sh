#!/bin/bash
# Niv compiler builds itself.  Run from anywhere:  bash selfhost/pkg/bootstrap.sh
# stage 0 = the nivc installed in ~/.niv (made from seed/nivc.ll by install.sh; no Rust any more), stage 1 = built by stage 0, stage 2 = built by stage 1.
# stage 1 and stage 2 must give the very same file.
set -e
P="$(cd "$(dirname "$0")" && pwd)"
export NIV_HOME="$P"
W="${TMPDIR:-/tmp}/nivboot"; mkdir -p "$W"
SRC="$P/src/ast.niv $P/src/lexer.niv $P/src/layout.niv $P/src/parser.niv $P/src/printer.niv $P/src/types.niv $P/src/codegen.niv $P/src/windowwords.niv $P/src/uiwords.niv $P/src/driver.niv $P/src/tools.niv $P/src/updater.niv $P/src/lsp.niv $P/src/release.niv $P/src/repl.niv $P/src/bench.niv $P/src/profile.niv $P/src/trace.niv $P/src/contwords.niv $P/src/main.niv"
bash "$P/tools/build_rt.sh" "$P/nvrt.a"
S0="$HOME/.niv/nivc"; [ -x "$S0" ] || { echo "no nivc in ~/.niv yet - run once:  bash $P/install.sh"; exit 1; }
"$S0" pkg "$W/s1.ll" "$P/runtime.ll" $SRC
bash "$P/tools/timed.sh" "clang makes stage1" -- clang -O1 -w "$W/s1.ll" "$P/nvrt.a" -o "$W/stage1" -lm
"$W/stage1" pkg "$W/s2.ll" "$P/runtime.ll" $SRC
bash "$P/tools/timed.sh" "clang makes stage2" -- clang -O1 -w "$W/s2.ll" "$P/nvrt.a" -o "$W/stage2" -lm
if cmp -s "$W/s1.ll" "$W/s2.ll"; then echo "OK: stage 1 and stage 2 are the same ($W/stage2)"; else echo "DIFFERENT: stage 1 and stage 2 do not match"; exit 1; fi
