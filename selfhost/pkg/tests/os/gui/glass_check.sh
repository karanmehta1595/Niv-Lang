#!/bin/bash
# glass_check: paanchon blur variant ek saath kholta hai (har ek alag window, ek hi jagah aati hain: title bar pakad ke alag kar do).
#   bash glass_check.sh            (NIV_DEBUG=1 bash glass_check.sh  -> terminal mein kaun sa blur laga)
# Band karne ke liye har window band karo ya Ctrl+C.
cd "$(dirname "$0")" || exit 1
N=${NIVC:-nivc}
files="glass_check_1_opacity_only glass_check_2_blur_material glass_check_3_blur_10 glass_check_4_blur_40 glass_check_5_blur_100"
i=0; pids=""
for f in $files; do
  i=$((i + 1))
  printf '[%s/5] %s: compile + window kholna (%ss)\n' "$i" "$f" "$SECONDS"
  "$N" run "$f.niv" &
  pids="$pids $!"
  sleep 3
done
printf '[5/5] paanchon khul gayi (%ss). Piche text wali window rakho aur har ek ko dekho; sab band hone par ye script khatam hoga.\n' "$SECONDS"
trap 'kill $pids 2>/dev/null; exit 130' INT TERM
wait
