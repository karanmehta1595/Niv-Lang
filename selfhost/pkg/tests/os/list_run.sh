#!/bin/bash
# B12: List(..), Row(..), Section(..), Grid(..), Cell(..) in  nivui { Panel(..).show { } }  (BOARD dq: every word has a correct AND a wrong test).
# usage: bash tests/os/list_run.sh   (result: ALL OK or the diff;  WRITE=1 writes list_expected.txt;  NV_WIN_DARK=1 runs it in Dark: the words and numbers are the same)
# NV_WIN_DUMP=1 runs the show { } loop for NV_WIN_FRAMES frames and prints the last frame (nvbtn.c).  Mouse / keys of a frame: NV_WIN_MOUSE (frame 2), NV_WIN_MOUSE3 .. NV_WIN_KEYS4 ..
# (frame 1 is not used for a press: the buttons it hit-tests are those of the frame before.)  A Row's own events (clicked, index) are read by the program in the same frame.
# The drawing (Cocoa) is looked at by a person: tests/os/gui/list_check.niv.  Same output on Mac and Linux.
# One line per case goes to stderr while it runs:  [12/60] title  (38s)
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
TOTAL=$(grep -c '^  \(one\|ev\|fl\) "' "$0")
NUM=0; T0=$SECONDS
exec 3>&2
# ev <title> <program text> VAR=value ... : a program run with NV_WIN_DUMP=1 (and the environment); only the lines that matter are kept
ev() {
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  local title="$1" text="$2"; shift 2
  echo "== $title${*:+ [$*]}"; printf '%s\n' "$text" > $T/one.niv
  ( cd $T && env NV_WIN_DUMP=1 "$@" "$N" run one.niv 2>&1; echo "exit $?" ) | grep -E '^(error|warning|nivui:| *-->|widgets|button|textbox|Rect|text |exit)|^  (text( [0-9])?|opacity|dragged):|^[0-9 ]+\|'
}
one() { ev "$@"; }
fl() { ev "$@"; }
# LP <List words> <rows>  ->  a program: one List in a center panel, then a Text that tells what the program can ask
LP() {
cat <<EOF
window { }
nivui {
    Panel(center, color default).show {
        List($1).show {
$2
        }
    }
}
EOF
}
# LS = the same, with a left panel (the List) and a right panel (what the program reads)
LS() {
cat <<EOF
window { }
nivui {
    Panel(left, fixed size 300, color default).show {
        List($1).show {
$2
        }
    }
    Panel(right, fixed size 300, color default).show {
        Text($3)
    }
}
EOF
}
ABCD='            Row("A")
            Row("B")
            Row("C")
            Row("D")'
SEL='"sel " + text(list_selected("k")) + " n " + text(list_selected_count("k"))'
MENU='"menu " + text(list_menu_row("k")) + " [" + list_menu_choice("k") + "] ren " + text(list_renamed_row("k")) + " " + list_new_name("k") + " moved " + text(list_moved_from("k")) + "->" + text(list_moved_to("k"))'
{
  echo "######## List and Row: the shortcut and the longcut"
  one "SHORTCUT: List(id).show { Row(name) }" "$(LP '"k"' "$ABCD")"
  one "LONGCUT: row height, icon, extra, badge, Section with a badge" "$(LP '"k", row height 32, selection many' '            Section("Today", badge 2)
            Row("Alpha", icon "a.svg", extra "3 KB")
            Row("Beta", bold)
            Row("Gamma", badge 3)')"
  one "a program may use its own Row events (clicked, index) and for-loops" 'window { }
nivui {
    Panel(center, color default).show {
        List("k").show {
            for i in 0..3 {
                let r = Row("Item " + text(i))
                if r.clicked { print("clicked " + text(r.index)) }
            }
        }
    }
}'
  fl "a virtual list: 2000 rows make about 30 widgets, not 2000" 'window { }
nivui {
    Panel(center, color default).show {
        List("k", row height 28).show {
            for i in 0..2000 { Row("Item " + text(i), extra text(i * 3)) }
        }
    }
}'
  echo "######## selection: one, many, none; mouse and keys"
  one "selection none: a click selects nothing" "$(LS '"k", selection none' "$ABCD" "$SEL")" NV_WIN_FRAMES=4 NV_WIN_MOUSE="click 50,40"
  one "no selection word: the same as selection one" "$(LS '"k"' "$ABCD" "$SEL")" NV_WIN_FRAMES=4 NV_WIN_MOUSE="click 50,40"
  one "selection one: a click selects one row" "$(LS '"k", selection one' "$ABCD" "$SEL")" NV_WIN_FRAMES=4 NV_WIN_MOUSE="click 50,40"
  one "selection many: Cmd-click adds a row" "$(LS '"k", selection many' "$ABCD" "$SEL")" NV_WIN_FRAMES=5 NV_WIN_MOUSE="click 50,20" NV_WIN_KEYS3="down Cmd" NV_WIN_MOUSE4="click 50,70"
  one "selection many: Shift-click selects a range" "$(LS '"k", selection many' "$ABCD" "$SEL")" NV_WIN_FRAMES=5 NV_WIN_MOUSE="click 50,20" NV_WIN_KEYS3="down Shift" NV_WIN_MOUSE4="click 50,70"
  one "keys: Down moves the selection" "$(LS '"k", selection many' "$ABCD" "$SEL")" NV_WIN_FRAMES=5 NV_WIN_MOUSE="click 50,40" NV_WIN_KEYS4="tap Down"
  one "keys: Shift+Down extends it" "$(LS '"k", selection many' "$ABCD" "$SEL")" NV_WIN_FRAMES=5 NV_WIN_MOUSE="click 50,40" NV_WIN_KEYS4="tap Shift+Down"
  one "keys: Cmd+A selects all" "$(LS '"k", selection many' "$ABCD" "$SEL")" NV_WIN_FRAMES=5 NV_WIN_MOUSE="click 50,40" NV_WIN_KEYS4="tap Cmd+A"
  one "keys with selection one: Cmd+A selects nothing more than one" "$(LS '"k", selection one' "$ABCD" "$SEL")" NV_WIN_FRAMES=5 NV_WIN_MOUSE="click 50,40" NV_WIN_KEYS4="tap Cmd+A"
  echo "######## right-click menu, rename, reorder"
  one "a right click opens the menu at the pointer: Rename + the program's words" "$(LP '"k", rename, menu "Delete" "Copy"' "$ABCD")" NV_WIN_FRAMES=3 NV_WIN_MOUSE="rclick 50,40"
  one "menu: a pick is told to the program" "$(LS '"k", menu "Delete" "Copy"' "$ABCD" "$MENU")" NV_WIN_FRAMES=3 NV_WIN_MOUSE="rclick 50,40" NV_WIN_MOUSE3="click 100,50"
  one "menu: Esc closes it" "$(LP '"k", menu "Delete"' "$ABCD")" NV_WIN_FRAMES=4 NV_WIN_MOUSE="rclick 50,40" NV_WIN_KEYS3="tap Esc"
  one "rename: Rename opens a TextBox on the row" "$(LS '"k", rename' "$ABCD" "$MENU")" NV_WIN_FRAMES=5 NV_WIN_MOUSE="rclick 50,40" NV_WIN_MOUSE3="click 100,50"
  one "rename: Enter keeps the new name (the program stores it)" "$(LS '"k", rename' "$ABCD" "$MENU")" NV_WIN_FRAMES=6 NV_WIN_MOUSE="rclick 50,40" NV_WIN_MOUSE3="click 100,50" NV_WIN_KEYS5="type X" NV_WIN_KEYS6="tap Enter"
  one "rename: Esc cancels" "$(LS '"k", rename' "$ABCD" "$MENU")" NV_WIN_FRAMES=7 NV_WIN_MOUSE="rclick 50,40" NV_WIN_MOUSE3="click 100,50" NV_WIN_KEYS5="type X" NV_WIN_KEYS6="tap Esc"
  one "rename: F2 on the selected row" "$(LS '"k", selection one, rename' "$ABCD" "$MENU")" NV_WIN_FRAMES=6 NV_WIN_MOUSE="click 50,40" NV_WIN_KEYS4="tap F2"
  one "reorder: dragging row 0 down two rows tells moved 0->2" "$(LS '"k", reorder' "$ABCD" "$MENU")" NV_WIN_FRAMES=7 NV_WIN_MOUSE3="down 50,20" NV_WIN_MOUSE4="dragto 50,40" NV_WIN_MOUSE5="dragto 50,76" NV_WIN_MOUSE6="up 50,76"
  one "no reorder word: the same drag moves nothing" "$(LS '"k"' "$ABCD" "$MENU")" NV_WIN_FRAMES=7 NV_WIN_MOUSE3="down 50,20" NV_WIN_MOUSE4="dragto 50,40" NV_WIN_MOUSE5="dragto 50,76" NV_WIN_MOUSE6="up 50,76"
  echo "######## Grid and Cell"
  one "SHORTCUT: Grid(id).show { Cell(name) }" 'window { }
nivui {
    Panel(center, color default).show {
        Grid("g").show {
            Cell("a")
            Cell("b")
            Cell("c")
        }
    }
}'
  one "LONGCUT: cell size, columns, gap, selection many; a click selects" 'window { }
nivui {
    Panel(center, color default).show {
        Grid("g", cell size (100, 80), columns 3, gap 4, selection many).show {
            Cell("a")
            Cell("b")
            Cell("c")
            Cell("d")
            Cell("e")
        }
    }
}' NV_WIN_FRAMES=4 NV_WIN_CLICK=4
  echo "######## wrong words: every one has its clear error"
  one "wrong: List without an id" "$(LP '' "$ABCD")"
  one "wrong: an unknown List word" "$(LP '"k", colour red' "$ABCD")"
  one "wrong: selection with an unknown kind" "$(LP '"k", selection some' "$ABCD")"
  one "wrong: row height is not a number" "$(LP '"k", row height' "$ABCD")"
  one "wrong: menu without a word" "$(LP '"k", menu' "$ABCD")"
  one "wrong: Grid with an unknown word" 'window { }
nivui {
    Panel(center, color default).show {
        Grid("g", cell 100 by 80).show {
            Cell("a")
        }
    }
}'
  one "wrong: Row outside a List" 'window { }
nivui {
    Panel(center, color default).show {
        Row("a")
    }
}'
  one "Cell in a List is the same as a Row (no error)" 'window { }
nivui {
    Panel(center, color default).show {
        List("k").show {
            Cell("a")
        }
    }
}'
  one "wrong: an unknown Row word" "$(LP '"k"' '            Row("A", colour red)')"
  one "wrong: List inside a Scroll: Karan will say" 'window { }
nivui {
    Panel(center, color default).show {
        Scroll().show {
            List("k").show {
                Row("A")
            }
        }
    }
}'
  echo "######## a List and the words around it"
  one "a List with a Panel word color invert (a List is a Scroll: it can hold widgets of the panel before it)" "$(LP '"k"' "$ABCD")" NV_WIN_FRAMES=2
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/list_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/list_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
