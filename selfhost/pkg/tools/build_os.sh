#!/bin/bash
# Builds the OS layer of the windows with the clang of THIS machine:  runtime_os/nvwin*.c|.m  ->  selfhost/pkg/nvos.a  (+ nvos.a.link)
# Only programs that have a  window { }  are linked with it (nivc reads nvos.a.link for the extra clang words), so nothing else changes.
#   Mac:   nvwin_core.c + nvwin_mac.m (Cocoa)       nvos.a.link = -framework Cocoa -framework QuartzCore -framework Quartz -framework UserNotifications  (B14: Quick Look, notifications)
#   other: nvwin_core.c + nvwin_none.c  (says "needs a Mac"; NV_WIN_DUMP=1 still prints the window)   nvos.a.link = (empty)
# usage:  bash selfhost/pkg/tools/build_os.sh [out.a]          env: CC=clang AR=ar FORCE=1
set -e
T0=$SECONDS
HERE="$(cd "$(dirname "$0")" && pwd)"
P="$(cd "$HERE/.." && pwd)"
SRC="$P/runtime_os"
OUT="${1:-$P/nvos.a}"
CC="${CC:-clang}"; AR="${AR:-ar}"
if ! command -v ${CC%% *} >/dev/null 2>&1; then echo "nvos: the C compiler (${CC}) was not found - Mac:  xcode-select --install"; exit 1; fi
if [ "$(uname -s)" = "Darwin" ]; then FILES="nvwin_core.c nvpanel.c nvbtn.c nvlist.c nvtext.c nvterm.c nvinput.c nvmac.c nvwin_mac.m nvpanel_mac.m nvbtn_mac.m nvtext_mac.m nvterm_mac.m nvinput_mac.m nvmac_mac.m"; LINK="-framework Cocoa -framework QuartzCore -framework Quartz -framework UserNotifications"; else FILES="nvwin_core.c nvpanel.c nvbtn.c nvlist.c nvtext.c nvterm.c nvinput.c nvmac.c nvwin_none.c nvmac_none.c"; LINK=""; fi
for f in $FILES nvwin.h nvpanel.h nvbtn.h nvtext.h nvterm.h nvinput.h nvkeys.h nvmac.h; do [ -f "$SRC/$f" ] || { echo "nvos: missing $SRC/$f"; exit 1; }; done
STAMP="$(uname -sm) | $($CC --version 2>/dev/null | head -1) | $CC | $FILES"
if [ -z "$FORCE" ] && [ -f "$OUT" ] && [ "$(cat "$OUT.stamp" 2>/dev/null)" = "$STAMP" ]; then
  stale=""
  for f in $FILES nvwin.h nvpanel.h nvbtn.h nvtext.h nvterm.h nvinput.h nvkeys.h nvmac.h; do [ "$SRC/$f" -nt "$OUT" ] && stale="$stale $f"; done
  [ "${NV_RUNTIME_DIR:-$P/../../runtime}/nvpty.h" -nt "$OUT" ] && stale="$stale nvpty.h"
  [ "$HERE/build_os.sh" -nt "$OUT" ] && stale="$stale build_os.sh"
  if [ -z "$stale" ]; then echo "nvos: $OUT is up to date"; exit 0; fi
  echo "nvos: changed:$stale"
fi
W="$(mktemp -d "${TMPDIR:-/tmp}/nvos.XXXXXX")"; trap 'rm -rf "$W"' EXIT
n=0; total=$(echo $FILES | wc -w | tr -d ' ')
for f in $FILES; do
  n=$((n + 1)); t=$SECONDS
  extra=""; case "$f" in *.m) extra="-fobjc-arc";; esac
  printf '[%s/%s] %-14s clang -O1 ... ' "$n" "$((total + 1))" "$f"
  if ! $CC -O1 $extra -fno-strict-aliasing -Wall -I"$SRC" -I"${NV_RUNTIME_DIR:-$P/../../runtime}" -c "$SRC/$f" -o "$W/$f.o" 2> "$W/$f.err"; then
    echo "FAILED"; cat "$W/$f.err"; exit 1
  fi
  [ -s "$W/$f.err" ] && { echo "ok (warnings)"; cat "$W/$f.err"; } || echo "ok ($((SECONDS - t))s)"
done
printf '[%s/%s] %-14s ar ... ' "$((total + 1))" "$((total + 1))" "nvos.a"
rm -f "$W/nvos.a"
$AR rcs "$W/nvos.a" "$W"/*.o
mv "$W/nvos.a" "$OUT"
echo "$LINK" > "$OUT.link"
echo "$STAMP" > "$OUT.stamp"
echo "ok"
echo "nvos: $OUT ready ($total files, $((SECONDS - T0))s total)"
