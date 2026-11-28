#!/bin/bash
# B16: Key(..) words, the mouse events of every widget, Tab focus, TextBox id, clicked(..) look.   usage: bash tests/os/key_run.sh   (ALL OK or the diff;  WRITE=1 writes key_expected.txt;  NIVC=path of nivc)
# No window opens: NV_WIN_DUMP=1 runs the frame loop and the fake keyboard / mouse of nvinput.c is used:
#   NV_WIN_KEYS="down Cmd+Shift+F | up F | tap Num5 | repeat Space | mods Shift | type hello"   (done at frame 2;  NV_WIN_KEYS3 at frame 3 ..)
#   NV_WIN_MOUSE="move 10,10 | down 10,10 | up 10,10 | click 5,5 | rclick 5,5 | dclick 5,5 | drag 5,5,50,5 | scroll 0,-3"   (x, y from the window's top left)
# The programs print what fired (the handler results show in the output after "frame").  Same output on Mac and Linux; the real NSEvent layer (nvinput_mac.m) is by hand: tests/os/gui/key_check.niv
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
TOTAL=$(grep -c '^  K "' "$0"); NUM=0; T0=$SECONDS
exec 3>&2
# K <title> <program lines inside Panel> [VAR=value ..]
K() {
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  local title="$1" body="$2"; shift 2
  echo "== $title${*:+ [$*]}"
  printf 'window { }\nnivui {\n    let _n1 = ""\n    let _n2 = ""\n    Panel(left, fixed size 400).show {\n%s\n    }\n}\n' "$body" > $T/one.niv
  ( cd $T && env NV_WIN_DUMP=1 NV_WIN_FRAMES=3 "$@" "$N" run one.niv 2>&1 | grep -v '^$' | awk '/^(error|key |  focused|typed|mouse|panel [0-9]+ events|FIRED|[A-Z][A-Za-z]+ [0-9]+ in panel|TextBox|  (clicked|pressed|id|hover):)/{print} /^ *\|/{print} /^ *= /{print}'; echo "exit ${PIPESTATUS[0]}" )
}
{
  echo "######## Key(..) : right words"
  K "Cmd and Shift and F pressed" '        Key(Cmd and Shift and F).pressed { print("FIRED cmd-shift-f") }' NV_WIN_KEYS="down Cmd+Shift+F"
  K "same keys but Shift missing: must NOT fire (exact modifiers)" '        Key(Cmd and Shift and F).pressed { print("FIRED cmd-shift-f") }' NV_WIN_KEYS="down Cmd+F"
  K "Num5 pressed, no modifier" '        Key(Num5).pressed { print("FIRED five") }' NV_WIN_KEYS="down Num5"
  K "Shift and Num5 is another key chord than Num5" '        Key(Num5).pressed { print("FIRED plain five") }
        Key(Shift and Num5).pressed { print("FIRED shift five") }' NV_WIN_KEYS="down Shift+Num5"
  K "released" '        Key(A).released { print("FIRED a up") }' NV_WIN_KEYS="down A" NV_WIN_KEYS3="up A"
  K "held while the key stays down" '        Key(Space).held { print("FIRED space held") }' NV_WIN_KEYS="down Space"
  K "pressed is not held after release" '        Key(Space).held { print("FIRED space held") }' NV_WIN_KEYS="tap Space"
  K "Alt and Ctrl" '        Key(Alt and Ctrl and K).pressed { print("FIRED alt-ctrl-k") }' NV_WIN_KEYS="down Ctrl+Alt+K"
  K "arrows, F-keys, Escape, Enter names" '        Key(Left).pressed { print("FIRED left") }
        Key(F5).pressed { print("FIRED f5") }
        Key(Escape).pressed { print("FIRED esc") }
        Key(Enter).pressed { print("FIRED enter") }' NV_WIN_KEYS="down Left | down F5 | down Escape | down Enter"
  K "old form key(0) = pressed still works" '        key(0) = pressed { print("FIRED old zero") }' NV_WIN_KEYS="down Num0"
  K "Key(..) with no block: a Bool in if" '        if Key(Num5).pressed { print("FIRED if five") }' NV_WIN_KEYS="down Num5"
  echo "######## Key(..) : wrong words"
  K "unknown key name" '        Key(Banana).pressed { print("x") }'
  K "unknown event" '        Key(A).pushed { print("x") }'
  K "two keys held together (A and B)" '        Key(A and B).pressed { print("FIRED a and b") }' NV_WIN_KEYS="down A | down B"
  K "four keys: too many" '        Key(A and B and C and D).pressed { print("x") }'
  K "empty Key()" '        Key().pressed { print("x") }'
  K "modifier written twice" '        Key(Cmd and Cmd and A).pressed { print("x") }'
  echo "######## typed text is separate from keys"
  K "typed text" '        if typed_text() != "" { print("FIRED typed " + typed_text()) }' NV_WIN_KEYS="type hello"
  K "Cmd+letter types nothing" '        if typed_text() != "" { print("FIRED typed " + typed_text()) }' NV_WIN_KEYS="down Cmd+C"
  K "letter key types its letter and is also a Key" '        Key(Q).pressed { print("FIRED key q") }
        if typed_text() != "" { print("FIRED typed " + typed_text()) }' NV_WIN_KEYS="down Q"
  echo "######## mouse on every widget"
  K "Rect clicked" '        let r = Rect(size (100, 40), color default)
        if r.clicked { print("FIRED rect clicked") }' NV_WIN_MOUSE="click 20,20"
  K "click outside the Rect" '        let r = Rect(size (100, 40), color default)
        if r.clicked { print("FIRED rect clicked") }' NV_WIN_MOUSE="click 300,300"
  K "right_clicked" '        let r = Rect(size (100, 40))
        if r.right_clicked { print("FIRED rect right") }
        if r.clicked { print("FIRED rect left") }' NV_WIN_MOUSE="rclick 20,20"
  K "double_clicked" '        let r = Rect(size (100, 40))
        if r.double_clicked { print("FIRED rect double") }' NV_WIN_MOUSE="dclick 20,20"
  K "pressed and released" '        let r = Rect(size (100, 40))
        if r.pressed { print("FIRED rect pressed") }
        if r.released { print("FIRED rect released") }' NV_WIN_MOUSE="down 20,20" NV_WIN_MOUSE3="up 20,20"
  K "dragged" '        let r = Rect(size (100, 40))
        if r.dragged { print("FIRED rect dragged") }' NV_WIN_MOUSE="drag 20,20,60,20"
  K "hovered" '        let r = Rect(size (100, 40))
        if r.hovered { print("FIRED rect hovered") }' NV_WIN_MOUSE="move 20,20"
  K "Button clicked" '        let b = Button(size (100, 40), color default)
        if b.clicked { print("FIRED button clicked") }' NV_WIN_MOUSE="click 20,20"
  K "Text widget clicked" '        let t = Text("hi", size 20)
        if t.clicked { print("FIRED text clicked") }' NV_WIN_MOUSE="click 5,5"
  K "Circle: the whole box is clickable (corner too)" '        let c = Circle(size 100, color default)
        if c.clicked { print("FIRED circle clicked") }' NV_WIN_MOUSE="click 2,2"
  K "block form: Rect(..).clicked { }" '        Rect(size (100, 40)).clicked { print("FIRED block clicked") }' NV_WIN_MOUSE="click 20,20"
  K "rotated Rect: hit test follows the turn (inside the turned box)" '        let r = Rect(size (200, 20), angle 90)
        if r.clicked { print("FIRED rotated clicked") }' NV_WIN_MOUSE="click 100,100"
  K "rotated Rect: the old unturned place is empty now" '        let r = Rect(size (200, 20), angle 90)
        if r.clicked { print("FIRED rotated clicked") }' NV_WIN_MOUSE="click 190,10"
  K "wrong event word" '        let r = Rect(size (100, 40))
        if r.tapped { print("x") }' NV_WIN_MOUSE="click 20,20"
  K "panel events" '        if panel_clicked() { print("FIRED panel clicked") }
        if panel_hovered() { print("FIRED panel hovered") }' NV_WIN_MOUSE="click 20,20"
  K "mouse position and scroll" '        print("FIRED pos {mouse_x()},{mouse_y()}")' NV_WIN_MOUSE="move 33,44"
  echo "######## clicked(..) look"
  K "clicked(push, color, opacity) is kept by the widget" '        Rect(size 40, color "FF0000", clicked(push 1.8 px, color "0000FF", opacity 60))'
  K "clicked(..) on a Button" '        Button(size 40, color default, clicked(push 2 px))'
  K "clicked word that does not exist" '        Rect(size 40, clicked(shove 2 px))'
  K "clicked written twice" '        Rect(size 40, clicked(push 2 px, push 3 px))'
  K "clicked without ( )" '        Rect(size 40, clicked)'
  echo "######## TextBox id and Tab focus"
  K "TextBox id word" '        TextBox(&_n1, id "name", width 100)
        TextBox(&_n2, id "mail", width 100)'
  K "Tab moves focus to the next TextBox (first Tab: a, second Tab: b)" '        let t1 = TextBox(&_n1, id "a", width 100)
        let t2 = TextBox(&_n2, id "b", width 100)
        if t1.focused { print("FIRED a focused") }
        if t2.focused { print("FIRED b focused") }' NV_WIN_FRAMES=4 NV_WIN_KEYS="tap Tab" NV_WIN_KEYS3="tap Tab"
  K "TextBox takes the keys first (Key(A) does not fire while a box has focus)" '        let _t1 = TextBox(&_n1, id "a", width 100)
        let _t2 = TextBox(&_n2, id "b", width 100)
        Key(A).pressed { print("FIRED key a") }' NV_WIN_FRAMES=4 NV_WIN_KEYS="tap Tab" NV_WIN_KEYS3="down A"
  K "no box has focus: Key(A) fires" '        let _t1 = TextBox(&_n1, id "a", width 100)
        Key(A).pressed { print("FIRED key a") }' NV_WIN_KEYS="down A"
  K "TextBox id without a name" '        TextBox(&_n1, id, width 100)'
} > $T/out.txt 2>&1
HERE=$(cd "$(dirname "$0")" && pwd)
if [ -n "$WRITE" ]; then cp $T/out.txt $HERE/key_expected.txt; echo "written key_expected.txt"; exit 0; fi
if diff -u $HERE/key_expected.txt $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt; echo "DIFFERENT (see above)"; exit 1; fi
