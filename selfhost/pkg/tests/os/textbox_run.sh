#!/bin/bash
# B7: nivui { Panel(..).show { TextBox(&text, ..) } }.  usage: bash tests/os/textbox_run.sh   (result: ALL OK or the diff;  WRITE=1 writes textbox_expected.txt)
# NV_WIN_DUMP=1 runs the show { } loop for NV_WIN_FRAMES frames (default 2) and prints the boxes of the last frame (nvbtn.c + nvtext.c nvt_dump).  The keys and the mouse of a
# person are told by the environment:  NV_WIN_TEXT="1: type hello | key shift+left | key cmd+c ; 2: click 20,5"  (applied at the start of frame 2; NV_WIN_TEXT3 at frame 3 ..;
# box numbers from 1, ';' between boxes, '|' between steps; steps: type, key, click, dblclick, tripleclick, shiftclick, drag, clip, focus, blur, scroll; x y from the box's top left;
# in a text \n = a new line, \p = |, \s = ;).  The drawing (Cocoa, nvtext_mac.m) is looked at by a person: tests/os/gui/textbox_check.niv.  Same output on Mac and Linux.
# One line per case goes to stderr while it runs:  [12/60] title  (38s)
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
TOTAL=$(( $(grep -c '^  \(one\|ev\) "' "$0") ))
NUM=0; T0=$SECONDS
exec 3>&2
# one <title> <program text>                      : a program, run with NV_WIN_DUMP=1
# ev  <title> <program text> VAR=value ...        : the same with an environment (NV_WIN_TEXT=.. NV_WIN_FRAMES=..)
ev() {
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  local title="$1" text="$2"; shift 2
  echo "== $title${*:+ [$*]}"; printf '%s\n' "$text" > $T/one.niv
  ( cd $T && env NV_WIN_DUMP=1 "$@" "$N" run one.niv 2>&1; echo "exit $?" )
}
one() { ev "$@"; }
# the usual program: one box in a left panel; what happened is printed.  BOX <words after &name>
BOX() {
  printf 'window { }\nnivui {\n    let name = ""\n    Panel(left, fixed size 320).show {\n        let t = TextBox(&name%s)\n        if t.changed { print("changed [{name}]") }\n        if t.entered { print("entered [{name}]") }\n        if t.focused { print("focused") }\n    }\n}' "$1"
}
{
  echo "######## basics: a one-line box"
  one "an empty one-line box with a hint (frame off by default)" "$(BOX ', hint "Your name"')"
  ev "typing: letters come in, .changed is true, the program's text follows" "$(BOX ', hint "Name"')" "NV_WIN_TEXT=1: type hello"
  ev "typing with the caret in the middle (left left, then XY)" "$(BOX '')" "NV_WIN_TEXT=1: type hello | key left | key left | type XY"
  ev "selection with shift+left (two letters)" "$(BOX '')" "NV_WIN_TEXT=1: type hello world | key shift+left | key shift+left"
  ev "a selection is replaced by typing" "$(BOX '')" "NV_WIN_TEXT=1: type hello world | key shift+left | key shift+left | type Z"
  ev "Cmd+A selects all" "$(BOX '')" "NV_WIN_TEXT=1: type hello | key cmd+a"
  ev "Cmd+C then Cmd+V pastes the copy at the caret" "$(BOX '')" "NV_WIN_TEXT=1: type abc | key cmd+a | key cmd+c | key right | key cmd+v"
  ev "Cmd+X cuts, Cmd+V puts it back at the start" "$(BOX '')" "NV_WIN_TEXT=1: type abc def | key shift+left | key shift+left | key shift+left | key cmd+x | key home | key cmd+v"
  ev "paste of a text from outside (clip step)" "$(BOX '')" "NV_WIN_TEXT=1: clip from outside | key cmd+v"
  ev "Home and End" "$(BOX '')" "NV_WIN_TEXT=1: type hello | key home | type > | key end | type <"
  ev "Cmd+left / Cmd+right = start / end of the line" "$(BOX '')" "NV_WIN_TEXT=1: type hello | key cmd+left | type [ | key cmd+right | type ]"
  ev "alt+left jumps a word" "$(BOX '')" "NV_WIN_TEXT=1: type one two three | key alt+left | key alt+left | type _"
  ev "backspace and delete" "$(BOX '')" "NV_WIN_TEXT=1: type abcdef | key left | key left | key backspace | key delete"
  ev "alt+backspace deletes a word" "$(BOX '')" "NV_WIN_TEXT=1: type one two three | key alt+backspace | key alt+backspace"
  ev "cmd+backspace deletes to the start of the line" "$(BOX '')" "NV_WIN_TEXT=1: type one two | key cmd+backspace"
  ev "left with a selection goes to its start (no move by one)" "$(BOX '')" "NV_WIN_TEXT=1: type hello | key shift+left | key shift+left | key left"
  ev "Enter in a one-line box: .entered, no new line" "$(BOX '')" "NV_WIN_TEXT=1: type go | key enter"
  ev "a new line typed into a one-line box becomes a space" "$(BOX '')" "NV_WIN_TEXT=1: type a\\nb"
  ev ".focused after a click" "$(BOX '')" "NV_WIN_TEXT=1: click 10,5"
  ev "Escape takes the keyboard away" "$(BOX '')" "NV_WIN_TEXT=1: focus | key escape"
  ev "undo: one typed text is one step (one typed text is one step; frame 2 types, frame 3 undoes)" "$(BOX '')" "NV_WIN_FRAMES=3" "NV_WIN_TEXT=1: type hello world" "NV_WIN_TEXT3=1: key cmd+z"
  ev "undo twice, then redo (Cmd+Shift+Z)" "$(BOX '')" "NV_WIN_FRAMES=4" "NV_WIN_TEXT=1: type hello world" "NV_WIN_TEXT3=1: key cmd+z | key cmd+z | key cmd+shift+z"
  ev "undo of a selection that was replaced" "$(BOX '')" "NV_WIN_FRAMES=3" "NV_WIN_TEXT=1: type abc def | key cmd+a | type Q" "NV_WIN_TEXT3=1: key cmd+z"
  ev "backspaces in a row are one undo step" "$(BOX '')" "NV_WIN_FRAMES=3" "NV_WIN_TEXT=1: type abcdef | key backspace | key backspace | key backspace" "NV_WIN_TEXT3=1: key cmd+z"
  ev "mouse: a click puts the caret between letters" "$(BOX '')" "NV_WIN_TEXT=1: type hello world | click 30,5"
  ev "mouse: drag selects" "$(BOX '')" "NV_WIN_TEXT=1: type hello world | drag 8,5,50,5"
  ev "mouse: double click selects a word" "$(BOX '')" "NV_WIN_TEXT=1: type hello world | dblclick 10,5"
  ev "mouse: triple click selects the line" "$(BOX '')" "NV_WIN_TEXT=1: type hello world | tripleclick 10,5"
  ev "mouse: shift+click extends the selection" "$(BOX '')" "NV_WIN_TEXT=1: type hello world | click 5,5 | shiftclick 40,5"
  ev "UTF-8: a letter outside ASCII is one letter" "$(BOX '')" "NV_WIN_TEXT=1: type é€x | key left | key left | key backspace"
  ev "password: dots in the dump, copy does nothing" "$(BOX ', password')" "NV_WIN_TEXT=1: type secret | key cmd+a | key cmd+c"
  ev "read only: typing and deleting do nothing, selecting works" 'window { }
nivui {
    let name = "fixed text"
    Panel(left, fixed size 320).show {
        let t = TextBox(&name, read only)
        if t.changed { print("changed") }
    }
}' "NV_WIN_TEXT=1: type x | key backspace | key cmd+a"
  ev "char limit 5 cuts what is typed" "$(BOX ', char limit 5')" "NV_WIN_TEXT=1: type abcdefgh"
  ev "char limit also cuts a paste" "$(BOX ', char limit 4')" "NV_WIN_TEXT=1: clip 1234567890 | key cmd+v"
  ev "typing in a box that does not have the keyboard does nothing" "$(BOX '')" "NV_WIN_TEXT=1: blur | type typed"
  ev "focus: the box has the keyboard from the first frame" "$(BOX ', focus')" "NV_WIN_TEXT=1: type typed"
  echo "######## many lines"
  ev "Enter makes a new line, up / down move by row" "$(BOX ', lines 6')" "NV_WIN_TEXT=1: type one | key enter | type two | key enter | type three | key up | key up | key end"
  ev "line numbers and mono" "$(BOX ', lines 8, line numbers, mono')" "NV_WIN_TEXT=1: type a\\nb\\nc"
  ev "the gutter grows with the digits (12 lines)" "$(BOX ', lines 20, line numbers, mono')" "NV_WIN_TEXT=1: type 1\\n2\\n3\\n4\\n5\\n6\\n7\\n8\\n9\\n10\\n11\\n12"
  ev "lines fill takes the rest of the panel height" "$(BOX ', lines fill')" "NV_WIN_TEXT=1: type x"
  ev "wrap: a long line breaks at the width (the default for many lines)" "$(BOX ', lines 6, width 120')" "NV_WIN_TEXT=1: type aaaa bbbb cccc dddd eeee ffff gggg hhhh iiii jjjj kkkk llll mmmm nnnn"
  ev "wrap(false): the line stays long and the box scrolls sideways" "$(BOX ', lines 3, width 120, wrap(false)')" "NV_WIN_TEXT=1: type aaaa bbbb cccc dddd eeee ffff gggg hhhh"
  ev "the caret at the end of many lines scrolls the box down" "$(BOX ', lines 3')" "NV_WIN_TEXT=1: type 1\\n2\\n3\\n4\\n5\\n6\\n7\\n8\\n9\\n10"
  ev "wheel scroll over the box" "$(BOX ', lines 3')" "NV_WIN_TEXT=1: type 1\\n2\\n3\\n4\\n5\\n6\\n7\\n8 | key cmd+up | scroll 0,-30"
  ev "Tab in many lines types spaces" "$(BOX ', lines 3')" "NV_WIN_TEXT=1: focus | key tab | type x"
  ev "page down and cmd+up" "$(BOX ', lines 4')" "NV_WIN_TEXT=1: type 1\\n2\\n3\\n4\\n5\\n6\\n7\\n8\\n9 | key cmd+up | key pagedown"
  ev "shift+down / shift+up extend by rows, a new line replaces the selection" "$(BOX ', lines 5')" "NV_WIN_TEXT=1: type line one\\nline two\\nline three | key cmd+up | key down | key end | key up | key shift+down | key enter"
  echo "######## size and looks"
  one "size words: width / height with numbers" "$(BOX ', width 200, height 60, lines 3')"
  one "size (w, h) like a Button" "$(BOX ', size (200, 50)')"
  one "width / height from variables and an expression (BOARD cy-b)" 'window { }
nivui {
    let name = ""
    Panel(left, fixed size 320).show {
        let limit = min(available_width - 40, 700)
        let h = 30
        let t = TextBox(&name, width limit, height h + 10)
    }
}'
  one "frame(true): a thin border and round corners" "$(BOX ', frame(true), hint "Name"')"
  one "frame(true) with the border written by the program" "$(BOX ', frame(true), stroke 2, radius 12, padding 10')"
  one "border, radius, colour, opacity like a Button / Panel (no frame word)" "$(BOX ', stroke 1, stroke color "336699", radius 8, color "FFFFFF", opacity 80, padding 6')"
  one "text color, hint color, font size, mono" "$(BOX ', hint "Search", hint color "888888", text color "CC0000", font size 16, mono')"
  one "colours for light and dark" "$(BOX ', hint "x", color light("FFFFFF") dark("222222"), text color light("111111") dark("EEEEEE"), frame(true)')"
  ev "light: the default colours (NV_WIN_DARK=0)" "$(BOX ', hint "x", frame(true)')" "NV_WIN_DARK=0"
  ev "dark: the default colours turn round (NV_WIN_DARK=1)" "$(BOX ', hint "x", frame(true)')" "NV_WIN_DARK=1"
  echo "######## in a program"
  ev "two boxes: a click chooses which one has the keyboard" 'window { }
nivui {
    let a = ""
    let b = ""
    Panel(left, fixed size 320).show {
        let t1 = TextBox(&a, hint "first")
        let t2 = TextBox(&b, hint "second")
        if t1.changed { print("a [{a}]") }
        if t2.changed { print("b [{b}]") }
    }
}' "NV_WIN_TEXT=1: type first ; 2: click 5,5 | type second"
  ev "the program changes the text itself and the box shows it" 'window { }
nivui {
    let name = "start"
    Panel(left, fixed size 320).show {
        let reset = Button(size (40, 20))
        let t = TextBox(&name)
        if reset.clicked { name = "set by the program" }
    }
}' "NV_WIN_CLICK=1" "NV_WIN_FRAMES=3"
  ev "a text from a struct field: &self.body" 'struct Note => self {
    body: String is "start "
}
window { }
nivui {
    Panel(left, fixed size 320).show {
        let t = TextBox(&self.body, lines 3)
        if t.changed { print("body [{self.body}]") }
    }
}' "NV_WIN_TEXT=1: type abc"
  ev "TextBox in a Layout and in a fn" 'fn field(&s: String, label: String) -> UiTextBox {
    TextBox(&s, hint label, width 200)
}
window { }
nivui {
    let a = ""
    Panel(left, fixed size 320).show {
        Layout(top to bottom, top 10, left 10, gap 8).show {
            let t = field(&a, "in a fn")
            let b = Button(size (60, 24))
            if t.changed { print("a [{a}]") }
        }
    }
}' "NV_WIN_TEXT=1: type hi"
  ev "a box in a hidden panel is not made, the text stays" 'window { }
nivui {
    let name = "kept"
    Panel(left, fixed size 320, visible false).show {
        let t = TextBox(&name)
    }
    print("name [{name}]")
}'
  echo "######## mistakes"
  one "TextEdit is not a name (TextBox is)" 'window { }
nivui {
    let name = ""
    Panel(left, fixed size 320).show {
        let t = TextEdit(&name)
    }
}'
  one "TextBox( without the text" 'window { }
nivui {
    Panel(left, fixed size 320).show {
        let t = TextBox(hint "x")
    }
}'
  one "TextBox() empty" 'window { }
nivui {
    Panel(left, fixed size 320).show {
        let t = TextBox()
    }
}'
  one "the text without &" 'window { }
nivui {
    let name = ""
    Panel(left, fixed size 320).show {
        let t = TextBox(name)
    }
}'
  one "a word that is not a TextBox word, with a guess" "$(BOX ', hnt "x"')"
  one "min width / max width are not words (BOARD cy-b)" "$(BOX ', max width 300')"
  one "a word twice" "$(BOX ', mono, mono')"
  one "lines without a number" "$(BOX ', lines')"
  one "frame without brackets" "$(BOX ', frame true')"
  one "password with something after it" "$(BOX ', password 1')"
  one "hint without the text" "$(BOX ', hint')"
  one "width without a number" "$(BOX ', width')"
  one "a Button word (hover) is not a TextBox word" "$(BOX ', hover(pop 1.4 px)')"
  one "place words are not TextBox words (use a Layout)" "$(BOX ', left 10')"
  one "a comma too many" "$(BOX ',, mono')"
  one "TextBox( not closed" 'window { }
nivui {
    let name = ""
    Panel(left, fixed size 320).show {
        let t = TextBox(&name, hint "x"
    }
}'
  one "a TextBox outside Panel(..).show { }" 'fn make(&s: String) -> UiTextBox {
    TextBox(&s)
}
window { }
nivui {
    let name = ""
    let t = make(&name)
}'
  ev "the test script: an unknown step and an unknown box (stderr says it, the run goes on)" "$(BOX '')" "NV_WIN_TEXT=1: jump 3 ; 9: type x"
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/textbox_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/textbox_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
