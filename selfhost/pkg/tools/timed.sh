#!/bin/bash
# Live timer for a long step.   Usage:  bash tools/timed.sh "label" -- command args...
# Shows  "label  mm:ss  (last time mm:ss)"  every second while the command runs, then ok/FAILED and the exit code.
# The time of each run is remembered in ~/.niv/times so the next run can show "last time".
label="$1"; shift; [ "$1" = "--" ] && shift
[ $# -gt 0 ] || { echo "usage: timed.sh \"label\" -- command ..."; exit 2; }
key=$(printf '%s' "$label" | tr -c 'A-Za-z0-9' '_' | cut -c1-60); db="$HOME/.niv/times"; mkdir -p "$db"
last=""; [ -f "$db/$key" ] && last=$(cat "$db/$key")
fmt() { printf '%d:%02d' $(($1/60)) $(($1%60)); }
t0=$(date +%s); "$@" & pid=$!
trap 'kill $pid 2>/dev/null; exit 130' INT TERM
while kill -0 $pid 2>/dev/null; do
  n=$(( $(date +%s) - t0 )); hint=""; [ -n "$last" ] && hint="  (last time $(fmt "$last"))"
  printf '\r  %s   %s%s   ' "$label" "$(fmt $n)" "$hint"; sleep 1
done
wait $pid; rc=$?; n=$(( $(date +%s) - t0 ))
if [ $rc -eq 0 ]; then echo "$n" > "$db/$key"; printf '\r  %s   %s   ok                                   \n' "$label" "$(fmt $n)"
else printf '\r  %s   %s   FAILED (exit %s)                    \n' "$label" "$(fmt $n)" "$rc"; fi
exit $rc
