#!/bin/bash
# nivc uses this while clang works:  bash progress.sh BYTES clang args...
# It runs the command and draws the moving bar (55% -> 99%) on the terminal; the command's own messages and
# exit code stay as they are.  How long clang takes is learned from the last run (~/.niv/clang_rate).
bytes=$1; shift 1
RATE="$HOME/.niv/clang_rate"
rate=20000; [ -f "$RATE" ] && rate=$(cat "$RATE" 2>/dev/null)
case "$rate" in ''|*[!0-9]*) rate=20000;; esac
[ "$rate" -lt 1000 ] && rate=1000
exp=$((bytes / rate)); [ "$exp" -lt 1 ] && exp=1
show=0
( : > /dev/tty ) 2>/dev/null && show=1
draw() { # percent seconds
  local pct=$1 el=$2 w=30 filled i ch txt pos line=""
  filled=$((pct * w / 100))
  txt=$(printf " %d%% " "$pct")
  pos=$(( (w - ${#txt}) / 2 ))
  for ((i = 0; i < w; i++)); do
    ch=" "
    if [ $i -ge $pos ] && [ $i -lt $((pos + ${#txt})) ]; then ch="${txt:$((i - pos)):1}"; fi
    if [ $i -lt $filled ]; then line="${line}\033[1;97;42m${ch}"; else line="${line}\033[1;97;100m${ch}"; fi
  done
  printf "\r\033[1;33mCompiling\033[0m %b\033[0m  clang makes the program (the slow part)  %ss     " "$line" "$el" > /dev/tty
}
start=$(date +%s)
"$@" &
pid=$!
if [ $show = 1 ]; then
  sleep 0.3          # a very quick clang is over before this: no bar at all, no waiting
  last=-1
  while kill -0 $pid 2>/dev/null; do
    el=$(( $(date +%s) - start ))
    if [ "$el" != "$last" ]; then
      part=$((el * 100 / exp)); [ $part -gt 99 ] && part=99
      draw $((55 + 44 * part / 100)) $el
      last=$el
    fi
    sleep 0.2
  done
fi
wait $pid
status=$?
took=$(( $(date +%s) - start ))
if [ $status -eq 0 ] && [ "$took" -ge 2 ]; then mkdir -p "$HOME/.niv" 2>/dev/null; echo $((bytes / took)) > "$RATE" 2>/dev/null; fi
exit $status
