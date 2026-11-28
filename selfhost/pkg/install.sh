#!/bin/bash
# Puts the Niv-written compiler in ~/.niv:  nivc, niv (a copy of nivc: niv run / build / check / test / fmt / clean / new / add / remove / doc / release / lsp),
# runtime.ll, nvrt.a, stdlib.niv.  No Rust and no cargo anywhere: only clang is needed.
# usage:  bash selfhost/pkg/install.sh        (the first nivc is made from seed/nivc.ll)
# Then put ~/.niv in front of PATH (and remove the old Rust one: rm -f ~/.cargo/bin/niv ~/.cargo/bin/nivc):  export PATH="$HOME/.niv:$PATH"
set -e
P="$(cd "$(dirname "$0")" && pwd)"
if [ ! -f "$P/seed/nivc.ll" ]; then echo "no seed/nivc.ll in $P - it is made by upgrade.sh"; exit 1; fi
mkdir -p "$HOME/.niv"
echo "[0] the C part of the runtime (clang makes $P/nvrt.a)"
bash "$P/tools/build_rt.sh" "$P/nvrt.a"
echo "[1] clang makes the first nivc from the seed"
bash "$P/tools/timed.sh" "clang compiles seed/nivc.ll (a few minutes)" -- clang -O1 -w "$P/seed/nivc.ll" "$P/nvrt.a" -o "$HOME/.niv/nivc.new" -lm && mv "$HOME/.niv/nivc.new" "$HOME/.niv/nivc"
cp "$HOME/.niv/nivc" "$HOME/.niv/niv.new" && mv "$HOME/.niv/niv.new" "$HOME/.niv/niv"
cp "$P/runtime.ll" "$P/stdlib.niv" "$P/progress.sh" "$P/nvrt.a" "$HOME/.niv/"
echo "$P" > "$HOME/.niv/pkg_home"
"$HOME/.niv/nivc" stdindex "$P/stdlib.niv" > "$HOME/.niv/stdlib.idx" && cp "$HOME/.niv/stdlib.idx" "$P/stdlib.idx"
# packages written in Niv (libs/<name>/*.niv) are read by name, no import; libs.idx lists their items
if [ -d "$P/libs" ]; then
  rm -rf "$HOME/.niv/libs"; cp -R "$P/libs" "$HOME/.niv/libs"
  "$HOME/.niv/nivc" libindex "$HOME/.niv/libs" > "$HOME/.niv/libs.idx.new" && mv "$HOME/.niv/libs.idx.new" "$HOME/.niv/libs.idx" && cp "$HOME/.niv/libs.idx" "$P/libs.idx"
fi
echo "installed in $HOME/.niv  (niv, nivc, runtime.ll, nvrt.a, stdlib.niv, stdlib.idx)"
case ":$PATH:" in
  "$HOME/.niv:"*|*":$HOME/.niv:"*) ;;
  *) echo "next: put ~/.niv in front of PATH:   echo 'export PATH=\"\$HOME/.niv:\$PATH\"' >> ~/.zshrc  and open a new Terminal" ;;
esac
if [ -e "$HOME/.cargo/bin/niv" ]; then echo "the OLD Rust niv is still in ~/.cargo/bin/niv - remove it:  rm -f ~/.cargo/bin/niv ~/.cargo/bin/nivc"; fi
