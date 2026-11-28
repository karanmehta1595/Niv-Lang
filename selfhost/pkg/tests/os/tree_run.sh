#!/bin/bash
# B12: Tree(..), Fold(..) and Table(..) in  nivui { Panel(..).show { } }  (BOARD dq: every word has a correct AND a wrong test).
# usage: bash tests/os/tree_run.sh   (result: ALL OK or the diff;  WRITE=1 writes tree_expected.txt;  NV_WIN_DARK=1 runs it in Dark: the words and numbers are the same)
# NV_WIN_DUMP=1 runs the show { } loop for NV_WIN_FRAMES frames and prints the last frame (nvbtn.c).  Mouse / keys of a frame: NV_WIN_MOUSE (frame 2), NV_WIN_MOUSE3 .. NV_WIN_KEYS4 ..
# (frame 1 is not used for a press: the buttons it hit-tests are those of the frame before.)  A Row's own events (clicked, index) are read by the program in the same frame.
# The drawing (Cocoa) is looked at by a person: tests/os/gui/list_check.niv (Tree and Table too).  Same output on Mac and Linux.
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
# TP <Tree words> <what is inside> : a Tree in a left panel, in the right panel what the program reads (the selection and the open folders)
TP() {
cat <<EOF
window { }
nivui {
    Panel(left, fixed size 300, color default).show {
        Tree($1).show {
$2
        }
    }
    Panel(right, fixed size 300, color default).show {
        Text("sel " + text(list_selected("t")) + " n " + text(list_selected_count("t")) + " src " + text(fold_is_open(fold_path("src"))) + " util " + text(fold_is_open(fold_path("util"))))
    }
}
EOF
}
TREE='            Fold("src", icon "folder.svg", open).show {
                Row("main.niv", icon "f.svg")
                Fold("util").show {
                    Row("a.niv")
                }
            }
            Fold("docs", badge 2).show {
                Row("readme")
            }
            Row("LICENSE")'
SMALL='            Fold("src").show {
                Row("main.niv")
            }
            Row("LICENSE")'
# TB <Table words> <rows> : a Table in a left panel, the sort answers in the right panel
TB() {
cat <<EOF
window { }
nivui {
    Panel(left, fixed size 400, color default).show {
        Table($1).show {
$2
        }
    }
    Panel(right, fixed size 300, color default).show {
        Text("sort " + text(table_sort_column("inv")) + " down " + text(table_sort_down("inv")))
    }
}
EOF
}
ROWS='            Row("Milk", "2", "40")
            Row("Bread", "1", "35")
            Row("Eggs", "12", "90")'
COLS='"inv", column "Name" 200, column "Qty" 80 right, column "Price" 100 center'
{
  echo "######## Tree and Fold"
  one "SHORTCUT: Tree(id).show { Fold(name).show { Row(..) } }" "$(TP '"t"' "$SMALL")"
  one "a Fold with open: its rows are made (pushed right, one step per Fold)" "$(TP '"t", row height 24' "$TREE")"
  one "a closed Fold makes none of its rows (a closed folder of 100 000 files costs nothing)" "$(TP '"t"' '            Fold("big").show {
                for i in 0..100000 { Row("f" + text(i)) }
            }
            Row("LICENSE")')"
  one "a click on a Fold opens it" "$(TP '"t"' "$SMALL")" NV_WIN_FRAMES=4 NV_WIN_MOUSE="click 50,10"
  one "a second click closes it again" "$(TP '"t"' "$SMALL")" NV_WIN_FRAMES=6 NV_WIN_MOUSE="click 50,10" NV_WIN_MOUSE5="click 50,10"
  one "the program opens a Fold with fold_set_open(path, true)" 'window { }
nivui {
    Panel(center, color default).show {
        Tree("t").show {
            fold_set_open(fold_path("src"), true)
            Fold("src").show {
                Row("main.niv")
            }
        }
    }
}'
  one "a Fold straight in a panel (no List): one line with an arrow" 'window { }
nivui {
    Panel(center, color default).show {
        Fold("options").show {
            Button(size (80, 20))
        }
    }
}'
  echo "######## Table: columns, sort, resize"
  one "SHORTCUT: Table(id, column ..).show { Row(a, b, c) }" "$(TB '"inv", column "Name" 200, column "Qty" 80' "$ROWS")"
  one "LONGCUT: column width and align, sort, resize, row height" "$(TB "$COLS, sort, resize, row height 30" "$ROWS")"
  one "sort: a click on the header tells the column to the program" "$(TB "$COLS, sort" "$ROWS")" NV_WIN_FRAMES=4 NV_WIN_MOUSE="click 50,15"
  one "sort: a second click on the same header turns it down" "$(TB "$COLS, sort" "$ROWS")" NV_WIN_FRAMES=6 NV_WIN_MOUSE="click 50,15" NV_WIN_MOUSE5="click 50,15"
  one "sort: a third click turns it off" "$(TB "$COLS, sort" "$ROWS")" NV_WIN_FRAMES=8 NV_WIN_MOUSE="click 50,15" NV_WIN_MOUSE4="click 50,15" NV_WIN_MOUSE6="click 50,15"
  one "no sort word: a click on the header does nothing" "$(TB "$COLS" "$ROWS")" NV_WIN_FRAMES=4 NV_WIN_MOUSE="click 50,15"
  one "resize: dragging the handle at the end of the first column widens it" "$(TB "$COLS, resize" "$ROWS")" NV_WIN_FRAMES=7 NV_WIN_MOUSE3="down 202,15" NV_WIN_MOUSE4="dragto 232,15" NV_WIN_MOUSE5="dragto 262,15" NV_WIN_MOUSE6="up 262,15"
  one "a column cannot be made narrower than its minimum" "$(TB "$COLS, resize" "$ROWS")" NV_WIN_FRAMES=7 NV_WIN_MOUSE3="down 202,15" NV_WIN_MOUSE4="dragto 100,15" NV_WIN_MOUSE5="dragto -300,15" NV_WIN_MOUSE6="up -300,15"
  one "the program sorts its own data with table_order_texts / table_order_numbers" 'window { }
nivui {
    Panel(center, color default).show {
        let names = ["Milk", "Bread", "Eggs"]
        let qty = [2.0, 1.0, 12.0]
        Text(text(table_order_texts(names, false)) + " " + text(table_order_numbers(qty, true)))
    }
}'
  echo "######## wrong words"
  one "wrong: Table without a column" "$(TB '"inv"' "$ROWS")"
  one "wrong: Table without an id" "$(TB '' "$ROWS")"
  one "wrong: an unknown Table word" "$(TB "$COLS, colour red" "$ROWS")"
  one "wrong: column without a name" "$(TB '"inv", column' "$ROWS")"
  one "wrong: column align is left / center / right" "$(TB '"inv", column "Name" 200 middle' "$ROWS")"
  one "an extra cell with no column is not drawn (no error)" "$(TB '"inv", column "Name" 200' '            Row("Milk", "2", "40")')"
  one "wrong: an unknown Tree word" "$(TP '"t", colour red' "$TREE")"
  one "wrong: Fold without a title" "$(TP '"t"' '            Fold().show {
                Row("a")
            }')"
  one "wrong: an unknown Fold word" "$(TP '"t"' '            Fold("src", colour red).show {
                Row("a")
            }')"
  one "wrong: Fold in a Table (their rows are the same width everywhere)" "$(TB "$COLS" '            Fold("src").show {
                Row("a", "b", "c")
            }')"
  one "wrong: Fold in a Grid" 'window { }
nivui {
    Panel(center, color default).show {
        Grid("g").show {
            Fold("src").show {
                Cell("a")
            }
        }
    }
}'
  one "wrong: Tree inside a List: Karan will say" 'window { }
nivui {
    Panel(center, color default).show {
        List("k").show {
            Tree("t").show {
                Row("a")
            }
        }
    }
}'
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/tree_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/tree_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
