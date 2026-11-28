#!/bin/bash
# B13: the container words  Space Layer Card Toolbar SToolbar Split Tabs Alert SAlert Sheet Popover Settings  and  Scroll(.., to ..)  (BOARD B13).
# usage: bash tests/os/container_run.sh   (result: ALL OK or the diff;  WRITE=1 writes container_expected.txt)
# Every word: a right program and the wrong ones (the message is what a person reads).  NV_WIN_DUMP=1 prints the panels and widgets; NV_WIN_CLICK=<widget numbers> clicks them in frame 2;
# NV_MAC_ALERT=<n> is the button the (headless) system alert "presses".  NV_WIN_DARK=0/1 = light / dark.  Same output on Mac and Linux (the drawing is looked at by a person: tests/os/gui/container_check.niv).
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
TOTAL=$(( $(grep -c '^  ev "' "$0") + 1 ))
NUM=0; T0=$SECONDS
exec 3>&2
ev() {
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  local title="$1" text="$2"; shift 2
  echo "== $title${*:+ [$*]}"; printf '%s\n' "$text" > $T/one.niv
  ( cd $T && env NV_WIN_DUMP=1 "$@" "$N" run one.niv 2>&1 | grep -v '^warning\|^ *|\|^ *-->\|= help\|^[0-9 ]*|\|^$\|^niv: [0-9]* warning' ; echo "exit ${PIPESTATUS[0]}" )
}
W() { printf 'window { }\nnivui {\n%s\n}\n' "$1"; }
{
  ev "Space fill: the gap takes the rest of the row" "$(W '    Panel(top, fixed size 40, color default).show {
        Layout(left to right, left 12, center y).show {
            Rect(size (20, 20), color default)
            Space
            Rect(size (20, 20), color default)
        }
    }')" 
  ev "Space(width 30) and Space(height 10) are fixed gaps" "$(W '    Panel(top, fixed size 40, color default).show {
        Layout(left to right, left 12, center y).show {
            Rect(size (20, 20), color default)
            Space(width 30)
            Rect(size (20, 20), color default)
        }
    }')" 
  ev "Space wrong: unknown word" "$(W '    Panel(center, color default).show {
        Space(wide 3)
    }')" 
  ev "Space wrong: two words" "$(W '    Panel(center, color default).show {
        Space(width 3, height 4)
    }')" 
  ev "Layer: two widgets lie over each other, each by its place words" "$(W '    Panel(center, color default).show {
        Layer(size (300, 100)).show {
            Rect(size (50, 50), color default, left 10, top 10)
            Rect(size (50, 50), color default, right 10, bottom 10)
            Rect(size (20, 20), color default, center)
        }
    }')" 
  ev "Layer: no size = the biggest member" "$(W '    Panel(center, color default).show {
        Layer().show {
            Rect(size (80, 40), color default)
            Rect(size (30, 90), color default)
        }
        Rect(size (10, 10), color default)
    }')" 
  ev "Layer wrong: unknown word" "$(W '    Panel(center, color default).show {
        Layer(color default).show {
            Rect(size (50, 50), color default)
        }
    }')" 
  ev "Layer wrong: no show" "$(W '    Panel(center, color default).show {
        Layer(size (30, 30))
    }')" 
  ev "Layer wrong: outside a panel" "$(W '    Layer(size (30, 30)).show {
        Rect(size (50, 50), color default)
    }')" 
  ev "Card with a title and words" "$(W '    Panel(center, color default).show {
        Card("Info", width 200, padding 20).show {
            Text("hello")
            Text("world")
        }
    }')" 
  ev "Card without a title, dark" "$(W '    Panel(center, color default).show {
        Card(width 200).show {
            Text("hello")
        }
    }')" "NV_WIN_DARK=1"
  ev "Card wrong: no show" "$(W '    Panel(center, color default).show {
        Card("Info")
    }')" 
  ev "Toolbar top" "$(W '    Toolbar(top, height 40).show {
        ToolbarLeft(gap 6).show {
            Rect(size (20, 20), color default)
            Rect(size (20, 20), color default)
        }
        ToolbarCenter().show {
            Rect(size (20, 20), color default)
        }
        ToolbarRight().show {
            Rect(size (20, 20), color default)
        }
    }
    Panel(center, color default).show {
        Text("page")
    }')" 
  ev "Toolbar bottom" "$(W '    Toolbar(bottom, height 40).show {
        ToolbarLeft(gap 6).show {
            Rect(size (20, 20), color default)
            Rect(size (20, 20), color default)
        }
        ToolbarCenter().show {
            Rect(size (20, 20), color default)
        }
        ToolbarRight().show {
            Rect(size (20, 20), color default)
        }
    }
    Panel(center, color default).show {
        Text("page")
    }')" 
  ev "Toolbar left" "$(W '    Toolbar(left, width 60).show {
        ToolbarLeft(gap 6).show {
            Rect(size (20, 20), color default)
            Rect(size (20, 20), color default)
        }
        ToolbarCenter().show {
            Rect(size (20, 20), color default)
        }
        ToolbarRight().show {
            Rect(size (20, 20), color default)
        }
    }
    Panel(center, color default).show {
        Text("page")
    }')" 
  ev "Toolbar right" "$(W '    Toolbar(right, width 60).show {
        ToolbarLeft(gap 6).show {
            Rect(size (20, 20), color default)
            Rect(size (20, 20), color default)
        }
        ToolbarCenter().show {
            Rect(size (20, 20), color default)
        }
        ToolbarRight().show {
            Rect(size (20, 20), color default)
        }
    }
    Panel(center, color default).show {
        Text("page")
    }')" 
  ev "SToolbar: the system look has no fill and no line" "$(W '    SToolbar(top, height 40).show {
        ToolbarLeft().show {
            Rect(size (20, 20), color default)
        }
    }')" 
  ev "Toolbar wrong: height on a left toolbar" "$(W '    Toolbar(left, height 40).show {
        ToolbarLeft().show {
            Rect(size (20, 20), color default)
        }
    }')" 
  ev "Toolbar wrong: no show" "$(W '    Toolbar(top, height 40)')" 
  ev "ToolbarLeft wrong: no show" "$(W '    Toolbar(top, height 40).show {
        ToolbarLeft(gap 6)
    }')" 
  ev "Split left: a pane with a draggable edge" "$(W '    Split(left, size 220, min 120, max 400).show {
        Text("pane one")
    }
    Panel(center, color default).show {
        Text("pane two")
    }')" 
  ev "Split bottom and dark" "$(W '    Split(bottom, size 120).show {
        Text("log")
    }
    Panel(center, color default).show {
        Text("editor")
    }')" "NV_WIN_DARK=1"
  ev "Split wrong: no side" "$(W '    Split(size 220).show {
        Text("pane")
    }')" 
  ev "Split wrong: no show" "$(W '    Split(left, size 220)')" 
  ev "Tabs: the row (frame 1)" "$(W '    let titles = ["A", "B", "C"]
    let active = 0
    Panel(top, fixed size 40, color default).show {
        Tabs(&active, &titles, closable, plus, reorder, height 34, new "Untitled")
    }
    Panel(center, color default).show {
        Text(titles[active])
        print(active, len(titles), tab_closed(), tab_added(), tab_moved_from(), tab_moved_to())
    }')" "NV_WIN_FRAMES=1"
  ev "Tabs: click the 2nd tab (widget 3) -> active 1" "$(W '    let titles = ["A", "B", "C"]
    let active = 0
    Panel(top, fixed size 40, color default).show {
        Tabs(&active, &titles, closable, plus, reorder, height 34, new "Untitled")
    }
    Panel(center, color default).show {
        Text(titles[active])
        print(active, len(titles), tab_closed(), tab_added(), tab_moved_from(), tab_moved_to())
    }')" "NV_WIN_FRAMES=3" "NV_WIN_CLICK=3"
  ev "Tabs: click the x of the 1st tab (widget 2) -> tab A gone" "$(W '    let titles = ["A", "B", "C"]
    let active = 0
    Panel(top, fixed size 40, color default).show {
        Tabs(&active, &titles, closable, plus, reorder, height 34, new "Untitled")
    }
    Panel(center, color default).show {
        Text(titles[active])
        print(active, len(titles), tab_closed(), tab_added(), tab_moved_from(), tab_moved_to())
    }')" "NV_WIN_FRAMES=3" "NV_WIN_CLICK=2"
  ev "Tabs: click the + (widget 7) -> a new tab, active" "$(W '    let titles = ["A", "B", "C"]
    let active = 0
    Panel(top, fixed size 40, color default).show {
        Tabs(&active, &titles, closable, plus, reorder, height 34, new "Untitled")
    }
    Panel(center, color default).show {
        Text(titles[active])
        print(active, len(titles), tab_closed(), tab_added(), tab_moved_from(), tab_moved_to())
    }')" "NV_WIN_FRAMES=3" "NV_WIN_CLICK=7"
  ev "Tabs: no plus, no close" "$(W '    let titles = ["A", "B"]
    let active = 1
    Panel(top, fixed size 40, color default).show {
        Tabs(&active, &titles)
    }')" 
  ev "Tabs wrong: one name only" "$(W '    let active = 0
    Panel(top, fixed size 40, color default).show {
        Tabs(&active)
    }')" 
  ev "Tabs wrong: unknown word" "$(W '    let titles = ["A"]
    let active = 0
    Panel(top, fixed size 40, color default).show {
        Tabs(&active, &titles, wide)
    }')" 
  ev "Alert: shown (the dim layer, the card, 2 buttons)" "$(W '    let ask = true
    let gone = 0
    Alert(&ask, "Delete note?", "It cannot be undone.", "Cancel", "Delete").chose("Delete") { print("DELETE chosen") }.chose("Cancel") { print("CANCEL chosen") }
    Panel(center, color default).show {
        Text("page")
    }')" "NV_WIN_FRAMES=1"
  ev "Alert: the 2nd button (Delete) is clicked" "$(W '    let ask = true
    let gone = 0
    Alert(&ask, "Delete note?", "It cannot be undone.", "Cancel", "Delete").chose("Delete") { print("DELETE chosen") }.chose("Cancel") { print("CANCEL chosen") }
    Panel(center, color default).show {
        Text("page")
    }')" "NV_WIN_FRAMES=3" "NV_WIN_CLICK=5"
  ev "Alert: the 1st button (Cancel) is clicked" "$(W '    let ask = true
    let gone = 0
    Alert(&ask, "Delete note?", "It cannot be undone.", "Cancel", "Delete").chose("Delete") { print("DELETE chosen") }.chose("Cancel") { print("CANCEL chosen") }
    Panel(center, color default).show {
        Text("page")
    }')" "NV_WIN_FRAMES=3" "NV_WIN_CLICK=4"
  ev "Alert not shown (ask = false): nothing" "$(W '    let ask = false
    let gone = 0
    Alert(&ask, "Delete note?", "It cannot be undone.", "Cancel", "Delete").chose("Delete") { print("DELETE chosen") }.chose("Cancel") { print("CANCEL chosen") }
    Panel(center, color default).show {
        Text("page")
    }')" "NV_WIN_FRAMES=2"
  ev "Alert dark" "$(W '    let ask = true
    let gone = 0
    Alert(&ask, "Delete note?", "It cannot be undone.", "Cancel", "Delete").chose("Delete") { print("DELETE chosen") }.chose("Cancel") { print("CANCEL chosen") }
    Panel(center, color default).show {
        Text("page")
    }')" "NV_WIN_FRAMES=1" "NV_WIN_DARK=1"
  ev "Alert wrong: chose with a name that is no button" "$(W '    let ask = true
    let gone = 0
    Alert(&ask, "Delete note?", "It cannot be undone.", "Cancel", "Delete").chose("Delete") { print("DELETE chosen") }.chose("Nope") { print("CANCEL chosen") }
    Panel(center, color default).show {
        Text("page")
    }')" 
  ev "Alert wrong: no message" "$(W '    let ask = true
    Alert(&ask, "Title").chose("x") { }')" 
  ev "Alert wrong: a button that is not a text" "$(W '    let ask = true
    Alert(&ask, "T", "M", 5)')" 
  ev "Alert wrong: unknown style" "$(W '    let ask = true
    Alert(&ask, fancy, "T", "M", "OK")')" 
  ev "SAlert: the system alert, the last label (Delete) pressed (button 1)" "$(W '    let ask = true
    SAlert(&ask, warning, "Delete note?", "It cannot be undone.", "Cancel", "Delete").chose("Delete") { print("DELETE chosen") }.chose("Cancel") { print("CANCEL chosen") }
    Panel(center, color default).show {
        Text("page")
    }')" "NV_MAC_ALERT=1" "NV_WIN_FRAMES=2"
  ev "SAlert: the first label (Cancel) pressed (button 0)" "$(W '    let ask = true
    SAlert(&ask, warning, "Delete note?", "It cannot be undone.", "Cancel", "Delete").chose("Delete") { print("DELETE chosen") }.chose("Cancel") { print("CANCEL chosen") }
    Panel(center, color default).show {
        Text("page")
    }')" "NV_MAC_ALERT=0" "NV_WIN_FRAMES=2"
  ev "SAlert: closed with no button (-1): no chose block runs" "$(W '    let ask = true
    SAlert(&ask, warning, "Delete note?", "It cannot be undone.", "Cancel", "Delete").chose("Delete") { print("DELETE chosen") }.chose("Cancel") { print("CANCEL chosen") }
    Panel(center, color default).show {
        Text("page")
    }')" "NV_WIN_FRAMES=2"
  ev "SAlert wrong: chose with a name that is no button" "$(W '    let ask = true
    SAlert(&ask, warning, "Delete note?", "It cannot be undone.", "Cancel", "Delete").chose("Delete") { print("DELETE chosen") }.chose("Nope") { print("CANCEL chosen") }
    Panel(center, color default).show {
        Text("page")
    }')" 
  ev "Sheet: a card in the middle over a dim layer" "$(W '    let open = true
    Panel(center, color default).show {
        Text("page")
    }
    Sheet(&open, "Rename", width 260).show {
        Text("name")
    }')" 
  ev "Sheet closed (open = false): nothing" "$(W '    let open = false
    Panel(center, color default).show {
        Text("page")
    }
    Sheet(&open, "Rename", width 260).show {
        Text("name")
    }')" 
  ev "Sheet wrong: below is for a Popover" "$(W '    let open = true
    Sheet(&open, "T", below x).show {
        Text("a")
    }')" 
  ev "Sheet wrong: no variable" "$(W '    Sheet("T").show {
        Text("a")
    }')" 
  ev "Popover below a widget" "$(W '    let open = true
    Panel(center, color default).show {
        let b = Rect(size (80, 30), color default, left 40, top 40)
        Popover(&open, below b, width 160).show {
            Text("menu")
        }
        print(open)
    }')" "NV_WIN_FRAMES=2"
  ev "Popover right of a widget" "$(W '    let open = true
    Panel(center, color default).show {
        let b = Rect(size (80, 30), color default, left 40, top 40)
        Popover(&open, right of b, width 160).show {
            Text("menu")
        }
        print(open)
    }')" "NV_WIN_FRAMES=2"
  ev "Popover at (x, y)" "$(W '    let open = true
    Panel(center, color default).show {
        let b = Rect(size (80, 30), color default, left 40, top 40)
        Popover(&open, at (300, 200), width 160).show {
            Text("menu")
        }
        print(open)
    }')" "NV_WIN_FRAMES=2"
  ev "Popover: a click outside (the blocker, widget 2) closes it" "$(W '    let open = true
    Panel(center, color default).show {
        let b = Rect(size (80, 30), color default, left 40, top 40)
        Popover(&open, below b, width 160).show {
            Text("menu")
        }
        print(open)
    }
')" "NV_WIN_FRAMES=3" "NV_WIN_CLICK=2"
  ev "Popover wrong: no place" "$(W '    let open = true
    Panel(center, color default).show {
        let b = Rect(size (80, 30), color default, left 40, top 40)
        Popover(&open, width 100, width 160).show {
            Text("menu")
        }
        print(open)
    }')" 
  ev "Popover wrong: above is not built" "$(W '    let open = true
    Panel(center, color default).show {
        let b = Rect(size (80, 30), color default, left 40, top 40)
        Popover(&open, above b, width 160).show {
            Text("menu")
        }
        print(open)
    }')" 
  ev "Settings: a window of its own, closed until Cmd+," "$(W '    Panel(center, color default).show {
        Text("main")
    }
    Settings(title "Prefs", size (420, 300)).show {
        Text("settings body")
    }')" 
  ev "Settings: Cmd+, opens it" "$(W '    Panel(center, color default).show {
        Text("main")
    }
    Settings(title "Prefs", size (420, 300)).show {
        Text("settings body")
    }')" "NV_WIN_FRAMES=3" "NV_WIN_KEYS=down Cmd+Comma"
  ev "Settings wrong: no show" "$(W '    Settings(title "Prefs")')" 
  ev "Scroll to end: the content is at its end" "$(W '    Panel(center, color default).show {
        Scroll(to end).show {
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
        }
    }')" 
  ev "Scroll to top: stays at the top" "$(W '    Panel(center, color default).show {
        Scroll(to top).show {
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
        }
    }')" 
  ev "Scroll to 150: 150 px down" "$(W '    Panel(center, color default).show {
        Scroll(to 150).show {
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
        }
    }')" 
  ev "Scroll wrong: to with no value" "$(W '    Panel(center, color default).show {
        Scroll(to).show {
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
        }
    }')" 
  ev "Scroll wrong: to twice" "$(W '    Panel(center, color default).show {
        Scroll(to end, to top).show {
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
            Rect(size (200, 100), color default)
        }
    }')" 
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/container_expected.txt"; echo "written"; exit 0; fi
if diff -u "$HERE/container_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -80; echo "DIFFERENT (see above)"; exit 1; fi
rm -rf "$T"
