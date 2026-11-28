#!/bin/bash
# S38: "Undefined symbols" check of the window programs (the Mac link error of rect_check / shapes_check / multiwin_check).
# usage:  bash tests/os/link_check.sh            (result: ALL OK, or the lines that went wrong;  NIVC=path of nivc;  CC=clang;  CHECKS="a.niv b.niv" to try other programs)
# Works on the Mac and on Linux with the same words.  It does 4 things, one line each goes to stderr while it runs:
#   1  the scanner: the C / Objective-C function definitions are found by plain text (the Mac files .m cannot be compiled on Linux). To trust it, it is first
#      compared with the real symbols (nm) of the .c files of THIS machine: the scanner must find every nv* function that nm sees.
#   2  the contract: every function that the shared C files (nvwin_core.c nvpanel.c nvbtn.c nvtext.c nvmac.c) need from the system part (the ones the *_none.c
#      files give on Linux: nvw_backend_* ...) must be defined in a *_mac.m file; every nv*_mac_* function named in a header must be defined in a *_mac.m file.
#   3  the programs: tests/os/gui/rect_check.niv shapes_check.niv multiwin_check.niv textbox_check.niv are made into program text (nivc build --keep-ll), clang
#      makes one object of each, and every nv_* symbol that the object asks for must be defined in the OS files (Mac set: the shared .c files + the *_mac.m files,
#      WITHOUT the *_none.c) or in runtime/nv*.c.
#   4  the real link (the same clang words as nivc: object + nvrt.a + nvos.a + nvos.a.link): the names of undefined symbols are printed (the first 12).
#      Also: a copy of nvrt.a / nvos.a / runtime.ll / libs.idx in ~/.niv or in the old pkg folder that is OLDER than its source is told as  WARN stale  (nivc takes the
#      first copy it finds: NIV_HOME, ".", ~/Desktop/Codes/Calculator_Practice/Niv/selfhost/pkg, ~/.niv).
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
[ -x "$N" ] || N=$(command -v nivc || echo "$HOME/.niv/nivc")
CC=${CC:-clang}
SRC=$P/runtime_os
RTD=$(cd "$P/../../runtime" 2>/dev/null && pwd)
G=$P/tests/os/gui
CFILES="nvwin_core nvpanel nvbtn nvtext nvterm nvmac nvinput nvlist"              # the shared C files (every system)
MFILES=$(cd "$SRC" && ls *_mac.m)                          # the Mac part
NFILES=$(cd "$SRC" && ls *_none.c)                         # what the other systems get instead of the Mac part
CHECKS=${CHECKS:-"rect_check.niv shapes_check.niv multiwin_check.niv textbox_check.niv"}
T=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$T"' EXIT
export NIV_HOME=$P NO_COLOR=1
BAD=0
bad() { echo "$*"; BAD=1; }
note() { echo "[link_check] $*" >&2; }
# nm helpers: the names that an object / archive defines or asks for (the Mac puts _ in front of every name)
unu() { if [ "$(uname -s)" = "Darwin" ]; then sed 's/^_//'; else cat; fi; }
nm_def() { nm -g "$@" 2>/dev/null | awk 'NF == 3 && $2 != "U" && $2 != "u" && $2 != "w" { print $3 }' | unu | sort -u; }
nm_fun() { nm -g "$@" 2>/dev/null | awk 'NF == 3 && ($2 == "T" || $2 == "W") { print $3 }' | unu | sort -u; }
nm_und() { nm -g "$@" 2>/dev/null | awk 'NF == 2 && ($1 == "U" || $1 == "w") { print $2 } NF == 2 && $1 != "U" && $1 != "w" && $1 !~ /^[0-9a-fA-F]+$/ { print $2 }' | unu | sort -u; }
# the scanner: names of nv*_* functions that are DEFINED (not only declared) in .c / .m files (the line has the name and ( , does not end with ; and does not start with static)
scan() {
  cat "$@" | awk '
    /^(static|typedef|extern|#|return|[ \t])/ { next }
    /;[ \t]*$/ { next }
    { if (match($0, /[ \t*]nv[a-z]*_[A-Za-z0-9_]+[ \t]*\(/)) { s = substr($0, RSTART + 1, RLENGTH - 1); sub(/[ \t]*\($/, "", s); sub(/^\*/, "", s); print s } }' | sort -u
}

# ---- 1 the scanner against nm
note "1/4 the scanner against the real symbols of the .c files"
for c in $CFILES; do
  $CC -O0 -w -I"$SRC" -I"$SRC/../../../runtime" -c "$SRC/$c.c" -o "$T/$c.o" 2>"$T/$c.err" || { bad "FAIL: $c.c does not compile here:"; head -3 "$T/$c.err"; continue; }
  nm_fun "$T/$c.o" | grep -E '^nv' > "$T/$c.nm"
  scan "$SRC/$c.c" > "$T/$c.scan"
  miss=$(comm -23 "$T/$c.nm" "$T/$c.scan" | tr '\n' ' ')
  [ -z "$miss" ] || bad "FAIL: the scanner does not see these functions of $c.c (the check cannot be trusted): $miss"
done
for c in $NFILES; do $CC -O0 -w -I"$SRC" -c "$SRC/$c" -o "$T/${c%.c}.o" 2>"$T/${c%.c}.err" || bad "FAIL: $c does not compile here"; done

# ---- 2 the contract of the system part
note "2/4 what the shared C files need from the system part"
( cd "$SRC" && scan $MFILES ) > "$T/mac.scan"
for c in $CFILES; do nm_und "$T/$c.o"; done | sort -u > "$T/core.und"
for c in $CFILES; do nm_def "$T/$c.o"; done | sort -u > "$T/core.def"
: > "$T/none.def"
for c in $NFILES; do [ -f "$T/${c%.c}.o" ] && nm_def "$T/${c%.c}.o" >> "$T/none.def"; done
sort -u "$T/none.def" -o "$T/none.def"
comm -12 "$T/core.und" "$T/none.def" > "$T/hooks"
for h in $(cat "$T/hooks"); do grep -qx "$h" "$T/mac.scan" || bad "FAIL: $h is needed by the shared C files (a *_none.c has it) but no *_mac.m defines it"; done
note "    system hooks checked: $(wc -l < "$T/hooks" | tr -d ' ')"
grep -hoE 'nv[a-z]*_mac_[a-z_0-9]+' "$SRC"/*.h | sort -u > "$T/machooks"
for h in $(cat "$T/machooks"); do grep -qx "$h" "$T/mac.scan" || bad "FAIL: $h is named in a header (the Mac part) but no *_mac.m defines it"; done
# the functions the Mac files themselves call: nvX_* names that are defined nowhere in the Mac set
( cd "$SRC" && scan $(for c in $CFILES; do echo $c.c; done) $MFILES ) > "$T/macset.def"
cat "$SRC"/*_mac.m | awk '{ while (match($0, /[^A-Za-z0-9_\[.>]nv[a-z]*_[A-Za-z0-9_]+[ \t]*\(/)) { s = substr($0, RSTART + 1, RLENGTH - 1); sub(/[ \t]*\($/, "", s); print s; $0 = substr($0, RSTART + RLENGTH) } }' | sort -u > "$T/mac.calls"
for f in $(cat "$T/mac.calls"); do
  grep -qx "$f" "$T/macset.def" || grep -qx "$f" "$T/core.def" || { grep -qE "\(\*[ \t]*$f[ \t]*\)" "$SRC"/*.h "$SRC"/*.c "$SRC"/*.m && continue; bad "FAIL: a Mac file calls $f( but nothing defines it"; }
done

# ---- 3 the programs
note "3/4 the symbols of the window programs against the Mac set"
cp "$T/macset.def" "$T/oset"
[ -n "$RTD" ] && scan "$RTD"/*.c > "$T/rtset" || : > "$T/rtset"
sort -u "$T/oset" "$T/rtset" > "$T/need.def"
n=0
for f in $CHECKS; do
  n=$((n + 1)); b=${f%.niv}
  [ -f "$G/$f" ] || { bad "FAIL: $G/$f is not there"; continue; }
  note "    $f"
  ( cd "$G" && "$N" build "$f" --keep-ll -o "$T/p$n" > "$T/p$n.build" 2>&1 )
  [ -f "$T/p$n.ll" ] || { bad "FAIL: $f: no program text made:"; head -4 "$T/p$n.build"; continue; }
  $CC -O0 -w -c "$T/p$n.ll" -o "$T/p$n.o" 2>"$T/p$n.err" || { bad "FAIL: $f: clang cannot make an object:"; head -3 "$T/p$n.err"; continue; }
  nm_und "$T/p$n.o" | grep -E '^nv' > "$T/p$n.und"
  miss=$(comm -23 "$T/p$n.und" "$T/need.def" | tr '\n' ' ')
  [ -z "$miss" ] || bad "FAIL: $f asks for symbols that no OS / runtime file defines: $miss"
  # ---- 4 the real link
  if [ -f "$P/nvrt.a" ] && [ -f "$P/nvos.a" ]; then
    lk=$(cat "$P/nvos.a.link" 2>/dev/null)
    if ! $CC -O0 -w "$T/p$n.o" "$P/nvrt.a" "$P/nvos.a" $lk -o "$T/p$n.bin" -lm > "$T/p$n.link" 2>&1; then
      names=$(grep -E '^[ \t]*"[^"]+", referenced from|undefined reference to|undefined symbol' "$T/p$n.link" | sed -E 's/^[ \t]*"([^"]+)".*/\1/; s/.*undefined (reference to|symbol:?) *[`]?//; s/'"'"'.*//' | sort -u | head -12 | tr '\n' ' ')
      bad "FAIL: $f: the link stops: ${names:-$(head -2 "$T/p$n.link" | tr '\n' ' ')}"
    fi
  else
    note "    (no nvrt.a / nvos.a in $P: bash tools/build_rt.sh  makes both; the real link is not tried)"
  fi
done

# ---- the nvos.a / nvrt.a of this folder against the sources (this is what went wrong on the Mac: runtime.ll and the libs were new, nvos.a was made before)
for f in nvos.a nvrt.a; do
  [ -f "$P/$f" ] || continue
  old=""
  if [ "$f" = nvos.a ]; then srcs="$SRC/*.c $SRC/*.m $SRC/*.h $P/tools/build_os.sh"; else srcs="$RTD/*.c $P/tools/build_rt.sh"; fi
  for s in $srcs; do
    [ -f "$s" ] && [ "$s" -nt "$P/$f" ] && old="$old $(basename "$s")"
  done
  [ -z "$old" ] || bad "FAIL stale: $P/$f is OLDER than:$old  -  make it again:  bash $P/tools/build_os.sh   (nvrt.a: bash $P/tools/build_rt.sh)"
  [ "$P/runtime.ll" -nt "$P/$f" ] && note "WARN: runtime.ll is newer than $f (fine when only text of runtime.ll changed; if the link fails, make $f again)"
done

# ---- stale copies that nivc could take instead of the files of this folder
for d in "$HOME/Desktop/Codes/Calculator_Practice/Niv/selfhost/pkg" "$HOME/.niv"; do
  [ "$d" = "$P" ] && continue
  for f in nvrt.a nvos.a runtime.ll libs.idx; do
    [ -f "$d/$f" ] || continue
    [ -f "$P/$f" ] && [ "$P/$f" -nt "$d/$f" ] && note "WARN stale: $d/$f is older than $P/$f (nivc may take the old one: run  bash selfhost/pkg/upgrade.sh)"
  done
done
[ "$BAD" = 0 ] && echo "ALL OK"
exit 0
