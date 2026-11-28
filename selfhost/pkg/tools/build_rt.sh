#!/bin/bash
# Builds the C part of the Niv runtime with the clang of THIS machine:  runtime/nv*.c  ->  selfhost/pkg/nvrt.a
# Every program (and nivc itself) is linked with nvrt.a, so struct layouts (stat, dirent, termios, pthread ...) and
# constants (ioctl, sysconf, nftw ...) always come from the real system headers of the Mac / Linux that builds it.
# usage:  bash selfhost/pkg/tools/build_rt.sh [out.a]        (default out: selfhost/pkg/nvrt.a)
# env:    CC=clang  AR=ar  FORCE=1 (build again even if nothing changed)  NV_RUNTIME_DIR=<folder with the .c files>
# It shows one line per file with the seconds, and does nothing (1 line) when nvrt.a is newer than every source AND was made
# by the same kind of machine + compiler (nvrt.a.stamp): a nvrt.a made on Linux is never used on the Mac, even in a shared folder.
set -e
T0=$SECONDS
HERE="$(cd "$(dirname "$0")" && pwd)"
P="$(cd "$HERE/.." && pwd)"
SRC="${NV_RUNTIME_DIR:-$(cd "$P/../../runtime" && pwd)}"
OUT="${1:-$P/nvrt.a}"
CC="${CC:-clang}"; AR="${AR:-ar}"
FILES="nvgc nvthr nvnet nvproc nvfs nvcrypt nvprof nvpty"
if ! command -v ${CC%% *} >/dev/null 2>&1; then echo "nvrt: the C compiler (${CC}) was not found - Mac:  xcode-select --install   Linux:  sudo apt install clang"; exit 1; fi
for f in $FILES; do [ -f "$SRC/$f.c" ] || { echo "nvrt: missing $SRC/$f.c"; exit 1; }; done
STAMP="$(uname -sm) | $($CC --version 2>/dev/null | head -1) | $CC"
if [ -z "$FORCE" ] && [ -f "$OUT" ]; then
  stale=""
  [ "$(cat "$OUT.stamp" 2>/dev/null)" = "$STAMP" ] || stale="$stale (other machine or compiler)"
  for f in $FILES; do [ "$SRC/$f.c" -nt "$OUT" ] && stale="$stale $f.c"; done
  [ "$HERE/build_rt.sh" -nt "$OUT" ] && stale="$stale build_rt.sh"
  if [ -z "$stale" ]; then echo "nvrt: $OUT is up to date"; bash "$HERE/build_os.sh" "$(dirname "$OUT")/nvos.a" || echo "nvos: not made (programs with a window cannot be linked)"; exit 0; fi
  echo "nvrt: changed:$stale"
fi
W="$(mktemp -d "${TMPDIR:-/tmp}/nvrt.XXXXXX")"; trap 'rm -rf "$W"' EXIT
n=0; total=$(echo $FILES | wc -w | tr -d ' ')
for f in $FILES; do
  n=$((n + 1)); t=$SECONDS
  opt="-O1"; [ "$f" = nvproc ] && opt="-O2"
  printf '[%s/%s] %-8s clang %s ... ' "$n" "$((total + 1))" "$f.c" "$opt"
  if ! $CC $opt -fno-strict-aliasing -fno-unwind-tables -fno-asynchronous-unwind-tables -Wall -c "$SRC/$f.c" -o "$W/$f.o" 2> "$W/$f.err"; then
    echo "FAILED"; cat "$W/$f.err"; exit 1
  fi
  [ -s "$W/$f.err" ] && { echo "ok (warnings)"; cat "$W/$f.err"; } || echo "ok ($((SECONDS - t))s)"
done
printf '[%s/%s] %-8s ar ... ' "$((total + 1))" "$((total + 1))" "nvrt.a"
rm -f "$W/nvrt.a"
$AR rcs "$W/nvrt.a" $(for f in $FILES; do printf '%s ' "$W/$f.o"; done)
if command -v "${RANLIB:-ranlib}" >/dev/null 2>&1; then "${RANLIB:-ranlib}" "$W/nvrt.a" 2>/dev/null || true; fi
mkdir -p "$(dirname "$OUT")"; cp "$W/nvrt.a" "$OUT.new" && mv "$OUT.new" "$OUT"; printf '%s\n' "$STAMP" > "$OUT.stamp"
echo "ok"
echo "nvrt: $OUT ready ($total files, $((SECONDS - T0))s total)"
# the OS layer of the windows (only programs with  window { }  are linked with it)
bash "$HERE/build_os.sh" "$(dirname "$OUT")/nvos.a" || echo "nvos: not made (programs with a window cannot be linked)"
