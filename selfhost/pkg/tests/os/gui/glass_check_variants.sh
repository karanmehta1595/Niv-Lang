#!/bin/bash
# glass_check_variants: blur 40 + opacity 20, the 2 gaussian forms that are left, side by side (2 windows only: Mac has 8 GB, BOARD Rule 8).
#   bash glass_check_variants.sh              (NIV_DEBUG=1 is set; the log is also in glass_variants.log)
# Put a window with text behind (Safari / Notes / Terminal).  Look which one blurs the text behind it (not only the blue tint) and tell Karan.
#   V5 (default)  the content view IS a real NSVisualEffectView; its backdrop layers get filters = [gaussianBlur].  If its layer tree has no
#                 CABackdropLayer the app switches to V3 by itself (the log says "FALLBACK ... -> V3").
#   V3 (fallback) a plain content view + a holder view whose layer has our own CABackdropLayer as a sublayer (forced here by NIV_GAUSS_VARIANT=3)
# V1, V2, V4 are gone (Karan, 26 Nov).   One form alone:  NIV_GAUSS_VARIANT=3 NIV_DEBUG=1 nivc run glass_check_3_blur_10.niv   (no variable = V5)
cd "$(dirname "$0")" || exit 1
N=${NIVC:-nivc}
T=$(mktemp -d)
LOG="$PWD/glass_variants.log"
: > "$LOG"
export NIV_DEBUG=1
pids=""
trap 'kill $pids 2>/dev/null; rm -rf "$T"; exit 130' INT TERM
for i in 5 3; do
  cat > "$T/v$i.niv" <<NIV
# glass variant $i: blur 40 (gaussian, radius 16 pt) + opacity 20, theme #3060C0
window {
    title "V$i  blur 40 + opacity 20"
    size 420 300
    theme "#3060C0"
    opacity 20
    blur 40
}
NIV
  printf '[V%s] compile + window kholna (%ss)\n' "$i" "$SECONDS"
  ( cd "$T" && NIV_GAUSS_VARIANT=$i NIV_WIN_SLOT=$([ $i = 5 ] && echo 1 || echo 2) "$N" run "v$i.niv" 2>&1 | sed -u "s/^/[V$i] /" | tee -a "$LOG" ) &
  pids="$pids $!"
  sleep 4
done
printf '[2/2] dono khul gayi (%ss). Piche text rakho, dekho kaun si V blur karti hai. Log: %s\nSab window band karo ya Ctrl+C.\n' "$SECONDS" "$LOG"
wait
rm -rf "$T"
