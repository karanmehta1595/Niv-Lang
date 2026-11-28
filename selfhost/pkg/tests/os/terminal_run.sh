#!/bin/bash
# B39: Terminal(..) words, the pty calls, the engine.   usage: bash tests/os/terminal_run.sh   (ALL OK or the diff;  WRITE=1 writes terminal_expected.txt;  NIVC=path of nivc)
# No window opens: NV_WIN_DUMP=1 runs the frame loop; a REAL shell / program runs in a pty (sh, echo, ls, printf, sleep: any Linux or Mac has them).  The dump waits until the output
# of the programs has settled (NV_WIN_TERM_WAIT = most ms, default 4000), then prints every terminal: its grid, cursor, state and styles.  Keys: the fake keyboard of nvinput.c
#   NV_WIN_KEYS="type echo hi\n | down Ctrl+C | tap Up" (frame 2),  NV_WIN_KEYS3 (frame 3)  ..   Mouse: NV_WIN_MOUSE="down 5,5 | drag 5,5,60,5 | scroll 0,48".
# Also: the engine alone (tests/os/term_test.c, 127 checks: parser, scroll back, selection, alt screen ..) and the raw pty_* functions of the standard library.
# Same output on Mac and Linux for these programs (the real drawing of nvterm_mac.m is by hand: reports/B39.md).
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
HERE=$(cd "$(dirname "$0")" && pwd)
N=${NIVC:-$P/target/release/nivc}
[ -x "$N" ] || N=$(command -v nivc || echo "$HOME/.niv/nivc")
export NIV_HOME=$P NO_COLOR=1 NV_WIN_TERM_WAIT=${NV_WIN_TERM_WAIT:-6000}
T=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/dir/sub" && : > "$T/dir/alpha.txt" && : > "$T/dir/beta.txt"
TOTAL=$(grep -Ec '^  (KEEP=[^ ]+ )?[KRI] "' "$0"); NUM=0; T0=$SECONDS
exec 3>&2
# K <title> <program lines inside Panel> [VAR=value ..]   -> the programs prints and the dump of the widgets
K() {
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  local title="$1" body="$2"; shift 2
  echo "== $title${*:+ [$*]}"
  printf 'window { }\nnivui {\n    Panel(left, fixed size 500).show {\n%s\n    }\n}\n' "$body" | sed "s#@DIR@#$T/dir#g" > $T/one.niv
  ( cd $T && env PS1='$ ' ENV= NV_WIN_DUMP=1 NV_WIN_FRAMES=${FR:-3} "$@" "$N" run one.niv 2>&1 | grep -v '^$' | awk '/^OUT/ { last = $0; next } /^(nivui:|error|  *\^|  *[0-9]+ \|)/ { print; next } /^widgets:/ { on = 1 } on { print } END { if (last != "") print last }' | sed "s#$T#TMP#g" | head -${LINES_MAX:-60} | grep -E "${KEEP:-.}" )
}
# I = K for a case that needs a plain line shell (dash): it is left out of the compare when /bin/sh has line editing (bash, the Mac)
I() { echo '@@I'; K "$@"; echo '@@E'; }
# R <title> <program>   -> a program with no window: the pty_* functions
R() {
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  echo "== $1"
  printf '%s\n' "$2" | sed "s#@DIR@#$T/dir#g" > $T/raw.niv
  ( cd $T && env PS1='$ ' "$N" run raw.niv 2>&1 | grep -v '^$' | tr -d '\r' | sed "s#$T#TMP#g" | head -40 )
}
{
  echo "######## the engine alone (term_test.c)"
  clang -O1 -w -fno-strict-aliasing -I "$P/../../runtime" -I "$P/runtime_os" "$HERE/term_test.c" "$P/runtime_os/nvterm.c" -lm -o "$T/tt" 2>&1 | head -5
  "$T/tt" | tail -1
  echo "######## Terminal(..) : right words"
  K "echo in a shell program" '        let t = Terminal(run "echo hi there", id "a", shell "/bin/sh")
        print("OUT exited {t.exited} code {t.exit_code}")'
  K "ls of a folder (folder word)" '        Terminal(run "ls", folder "@DIR@", id "ls")'
  K "ANSI colours, bold, underline, reverse, 256 and true colour" "        Terminal(run \"printf '\\\\033[31mred\\\\033[1;32m bold green\\\\033[0m \\\\033[4munder\\\\033[0m \\\\033[7minv\\\\033[0m \\\\033[38;5;200mpal\\\\033[0m \\\\033[38;2;1;2;3mrgb\\\\033[0m\\\\n'\", id \"c\")"
  K "exit code 3 shows, keep open (default) prints the end note" '        let t = Terminal(run "exit 3", id "x")
        print("OUT code {t.exit_code}")'
  K "keep open(false): no end note" '        Terminal(run "echo bye", id "k", keep open(false))'
  I "the program is a login-less sh and gets the typed line + Enter" '        Terminal(shell "/bin/sh", login(false), id "sh", focus)' NV_WIN_KEYS='type echo typed ok\n'
  K "Ctrl+C stops sleep (exit 130)" '        let t = Terminal(run "sleep 30", id "slp", focus)
        print("OUT exited {t.exited}")' NV_WIN_KEYS="down Ctrl+C"
  I "arrow Up is sent as the bytes ESC [ A (sh has no line editing, so it shows ^[[A)" '        Terminal(shell "/bin/sh", login(false), id "ar", focus)' NV_WIN_KEYS='type echo again\n' NV_WIN_KEYS3='tap Up'
  K "Tab is sent to the program (cat shows it as a tab)" '        Terminal(run "cat -A", id "tab", focus)' NV_WIN_KEYS='tap Tab | type x\n'
  K "read only: the keys are not sent" '        Terminal(run "cat", id "ro", read only, focus)' NV_WIN_KEYS='type secret\n'
  K "two terminals, each its own program and id" '        Terminal(run "echo first", id "one", height 100)
        Terminal(run "echo second", id "two", height 100)'
  KEEP='^(terminal|  (id|shell|grid|state))' K "Terminal() with nothing: your shell fills the panel (prompt not compared: every shell has its own)" '        Terminal()' SHELL=/bin/sh
  K "size words: width, height, rows, columns, font size, padding" '        Terminal(run "echo sz", id "s", width 300, height 120, font size 16, padding 4)'
  K "fixed rows and columns" '        Terminal(run "echo fixed", id "f", rows 5, columns 20)'
  K "cursor bar and blink(false)" '        Terminal(run "echo cur", id "cu", cursor bar, blink(false), keep open(false))'
  K "scrollback + wheel scroll back" '        let t = Terminal(run "seq 1 100", id "sb", rows 10, columns 20, scrollback 500, keep open(false))
        print("OUT scrolled {t.scrolled}")' NV_WIN_FRAMES=5 NV_WIN_MOUSE4="move 5,5 | scroll 0,48"
  K "mouse selection: a drag over the first row" '        Terminal(run "echo select me", id "sel", rows 3, columns 30, keep open(false))' NV_WIN_MOUSE="down 3,3 | drag 3,3,100,3 | up 100,3"
  K "alternate screen (like vim / less): the main screen comes back" "        Terminal(run \"printf 'main\\\\n\\\\033[?1049halt screen'; sleep 0.3; printf '\\\\033[?1049l'\", id \"alt\", keep open(false))"
  K "look words: color, text color, opacity, radius, stroke" '        Terminal(run "echo look", id "lk", color "101820", text color "E0E0E0", opacity 80, radius 8, stroke 1, stroke color "444444")'
  K "a variable as number" '        let n = 7
        Terminal(run "echo var", id "v", rows n, columns n + 13)'
  K "the UiTerminal answers after the program ended" '        let t = Terminal(run "echo fin", id "fin")
        print("OUT running {t.running} exited {t.exited} cols {t.columns} rows {t.rows} bell {t.bell} title [{t.title}]")'
  K "terminal_text reads the screen by id" '        Terminal(run "echo readme", id "rd")
        let screen = terminal_text("rd")
        print("OUT [{screen}]")'
  I "terminal_send writes to the program" '        Terminal(shell "/bin/sh", login(false), id "snd")
        terminal_send("snd", "echo sent by niv\n")'
  K "terminal_clear" '        Terminal(run "echo gone", id "clr")
        terminal_clear("clr")'
  echo "######## Terminal(..) : wrong words"
  K "unknown word, with the guess" '        Terminal(runn "echo hi")'
  K "run without a text" '        Terminal(run)'
  K "id written twice" '        Terminal(id "a", id "b")'
  K "cursor needs its look" '        Terminal(cursor)'
  K "cursor with a wrong look" '        Terminal(cursor round)'
  K "word of another widget (hint)" '        Terminal(hint "x")'
  K "missing comma" '        Terminal(run "a" id "b")'
  K "not closed" '        Terminal(run "a"'
  K "a folder that does not exist: a red message in the terminal, no crash" '        let t = Terminal(run "echo hi", folder "/no/such/folder/b39", id "nf")
        print("OUT exited {t.exited}")'
  KEEP='^(OUT|  state)' K "a command that does not exist: exit 127 (the shell's own words are not compared)" '        let t = Terminal(run "no_such_command_b39", id "nc")
        print("OUT code {t.exit_code}")'
  K "a shell that does not exist: a red message" '        Terminal(shell "/no/such/shell", id "ns")'
  K "the same id in two terminals is an error (an id names one terminal)" '        Terminal(run "echo one", id "dup", height 100)
        Terminal(run "echo two", id "dup", height 100)'
  K "terminal_text of an id that does not exist is empty" '        let screen = terminal_text("nobody")
        print("OUT [{screen}]")'
  echo "######## the pty_* functions of the standard library"
  R "pty_run echo, pty_collect, exit code" 'let h = pty_run("echo raw hello")
let out = pty_collect(h, 3000)
print("OUT [{out}]")
print("OUT alive {pty_alive(h)} code {pty_exit_code(h)}")
pty_close(h)'
  R "pty_write and pty_read with cat" 'let h = pty_run("cat")
pty_write(h, "ping\n")
let out = pty_collect(h, 800)
print("OUT [{out}]")
pty_stop(h)
let _rest = pty_collect(h, 2000)
print("OUT alive {pty_alive(h)}")
pty_close(h)'
  R "pty_open of a folder that does not exist gives -1 and says why" 'let h = pty_open("ls", "/no/such/b39", 80, 24, 2)
print("OUT h {h} why [{pty_why(-1)}]")'
  R "pty_resize and stty size" 'let h = pty_run("sleep 0.3; stty size")
pty_resize(h, 100, 30)
print("OUT [{pty_collect(h, 3000)}]")
pty_close(h)'
  R "wrong handle: every call is safe" 'let a = pty_alive(99)
let w = pty_write(99, "x")
let r = pty_read(99)
let e = pty_exit_code(99)
let c = pty_close(99)
print("OUT alive {a} write {w} read [{r}] code {e} close {c}")'
} > $T/out.txt 2>&1

DASH=1; /bin/sh -c 'echo $BASH_VERSION$ZSH_VERSION' 2>/dev/null | grep -q . && DASH=0
cut_I() { awk '/^@@I/ { skip = 1 } !skip { print } /^@@E/ { skip = 0 }' "$1"; }
if [ $DASH = 0 ]; then
  [ -n "$WRITE" ] && { echo "WRITE=1 needs a plain /bin/sh (dash, Linux): the cases marked I would be lost"; exit 1; }
  echo "(this /bin/sh has line editing: the cases marked I are left out of the compare)" >&2
  cut_I $T/out.txt > $T/out.cut; cut_I $HERE/terminal_expected.txt > $T/exp.cut
  mv $T/out.cut $T/out.txt; EXP=$T/exp.cut
fi
if [ -n "$WRITE" ]; then cp $T/out.txt $HERE/terminal_expected.txt; echo "written terminal_expected.txt"; exit 0; fi
if diff -u ${EXP:-$HERE/terminal_expected.txt} $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt; echo "DIFFERENT (see above)"; exit 1; fi
