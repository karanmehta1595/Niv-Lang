#!/bin/bash
# B6: Hold(..) and Scroll(..) in  nivui { Panel(..).show { } }  (BOARD cx, the nivui hold / release design).  usage: bash tests/os/scroll_run.sh   (result: ALL OK or the diff;  WRITE=1 writes scroll_expected.txt)
# NV_WIN_DUMP=1 runs the show { } loop for NV_WIN_FRAMES frames (default 2) and prints the panels, the buttons and the Scrolls of the last frame (nvbtn.c).
# NV_WIN_SCROLL=120 scrolls the 1st Scroll to 120 px in frame 2 (1:30,2:60 = the 1st to 30 and the 2nd to 60); the offset is clamped to 0 .. most with the content of that same frame.
# At the end a small C test (scroll_test.c): the mouse (nvb_hit), the wheel (nvb_scroll_by) and what is in view, with no window system.
# The drawing (Cocoa, nvbtn_mac.m) is looked at by a person: tests/os/gui/scroll_check.niv.  Same output on Mac and Linux.
# One line per case goes to stderr while it runs:  [12/60] title  (38s)
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
TOTAL=$(( $(grep -c '^  \(one\|ev\) "' "$0") + 1 ))
NUM=0; T0=$SECONDS
exec 3>&2
# ev  <title> <program text> VAR=value ... : a program run with NV_WIN_DUMP=1 (and the environment)
ev() {
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  local title="$1" text="$2"; shift 2
  echo "== $title${*:+ [$*]}"; printf '%s\n' "$text" > $T/one.niv
  ( cd $T && env NV_WIN_DUMP=1 "$@" "$N" run one.niv 2>&1; echo "exit $?" )
}
one() { ev "$@"; }
BT() { for i in $(seq 1 "$1"); do echo "            Button(size (200, 100))"; done; }      # BT 6 = six buttons of 200 x 100
TOP='        Hold("top", top 48).show {
            Button(size (100, 30))
        }'
STATUS='        Hold("status", bottom 28).show {
            Button(size (60, 20))
        }'
# SP <the Holds> <the words of Scroll(..)> <what is inside the Scroll>  ->  a program: a center panel with the holds, then the Scroll
SP() {
cat <<EOF
window { }
nivui {
    Panel(center, color default).show {
$1
        Scroll($2).show {
$3
        }
    }
}
EOF
}
{
  echo "######## Hold on its own: a Panel inside the panel, its id is only a name"
  one "a Hold alone: a top Panel inside the center panel, its Button sits in it" "window { }
nivui {
    Panel(center, color default).show {
$TOP
    }
}"
  one "a bottom Hold with Panel words (color, opacity, stroke, radius)" "window { }
nivui {
    Panel(center, color default).show {
        Hold(\"status\", bottom 28, color invert, opacity 85, stroke top 1, radius 6).show {
            Button(size (60, 20))
        }
    }
}"
  one "a Hold and a Scroll written on one line each, a Hold with an empty body" 'window { }
nivui {
    Panel(center, color default).show {
        Hold("top", top 48).show { }
        Scroll(hold "top").show { Button(size (50, 50)) }
    }
}'
  echo "######## Scroll: area, room under the holds, content, offset"
  one "Scroll(hold top, release up): the area is the whole panel, the content starts under the Hold" "$(SP "$TOP" 'hold "top", release up' "$(BT 6)")"
  ev "scrolled to 30: every button of the Scroll is 30 higher" "$(SP "$TOP" 'hold "top", release up' "$(BT 6)")" NV_WIN_SCROLL=30
  ev "scrolled too far: clamped to the most (content - area)" "$(SP "$TOP" 'hold "top", release up' "$(BT 6)")" NV_WIN_SCROLL=5000
  ev "a negative offset is clamped to 0" "$(SP "$TOP" 'hold "top", release up' "$(BT 6)")" NV_WIN_SCROLL=-20
  ev "the offset stays in the next frame (3 frames, scrolled in frame 2)" "$(SP "$TOP" 'hold "top", release up' "$(BT 6)")" NV_WIN_FRAMES=3 NV_WIN_SCROLL=40
  one "no release word: the holds take no room, the content starts at the edge" "$(SP "$TOP" 'hold "top"' "$(BT 6)")"
  one "no hold at all: Scroll() with nothing, only the area" "$(SP "$TOP" '' "$(BT 6)")"
  one "release up only: a bottom hold takes no room" "$(SP "$TOP
$STATUS" 'hold "top", "status", release up' "$(BT 6)")"
  ev "release up + release down: room above and below, scrolled to the end" "$(SP "$TOP
$STATUS" 'hold "top", "status", release up, release down' "$(BT 6)")" NV_WIN_SCROLL=5000
  one "hold \"top\", \"status\" = two ids, one hold word" "$(SP "$TOP
$STATUS" 'hold "top", "status", release up, release down' "$(BT 2)")"
  one "two hold words (hold a, hold b) are the same as one" "$(SP "$TOP
$STATUS" 'hold "top", hold "status", release down' "$(BT 2)")"
  one "a hold id nobody wrote: no error, room 0, found: 0 in the dump" "$(SP "$TOP" 'hold "top", "nothing", release up' "$(BT 2)")"
  one "coverage \"main\": the name is kept and shown" "$(SP "$TOP" 'hold "top", release up, coverage "main"' "$(BT 2)")"
  one "content shorter than the area: most 0" "$(SP "$TOP" 'hold "top", release up' "$(BT 1)")"
  ev "content shorter than the area: an offset of 50 is clamped to 0" "$(SP "$TOP" 'hold "top", release up' "$(BT 1)")" NV_WIN_SCROLL=50
  one "an empty Scroll: content 0" "$(SP "$TOP" 'hold "top", release up' "")"
  echo "######## what is inside a Scroll"
  ev "Layout (top to bottom, center x, gap 6) inside a Scroll scrolls with it" "$(SP "$TOP" 'hold "top", release up' "            Layout(top to bottom, center x, gap 6).show {
$(BT 6)
            }")" NV_WIN_SCROLL=60
  ev "GroupButtons inside a Scroll" "$(SP "$TOP" 'hold "top", release up' "            GroupButtons(left to right).show {
                Button(size (40, 40))
                Button(size (40, 40))
            }
$(BT 5)")" NV_WIN_SCROLL=20
  ev "Text and Rect inside a Scroll" "$(SP "$TOP" 'hold "top", release up' '            Text("hello", size 20)
            Rect(size (100, 300), color "FF0000")
            Rect(size (100, 300), color "00FF00")')" NV_WIN_SCROLL=100
  ev "a fn that writes Buttons, called inside a Scroll" 'window { }
nivui {
    fn row(n: Int) {
        Button(size (200, 90))
    }
    Panel(center, color default).show {
        Hold("top", top 48).show { }
        Scroll(hold "top", release up).show {
            for i in 0..8 { row(i) }
        }
    }
}' NV_WIN_SCROLL=100
  one "an if inside a Scroll (the Button of a false if is not made)" 'window { }
nivui {
    let more = false
    Panel(center, color default).show {
        Scroll().show {
            Button(size (200, 100))
            if more { Button(size (200, 100)) }
            Button(size (200, 100))
        }
    }
}'
  one "a plain Button beside a Scroll in the same panel: a separate flow (it lies over the Scroll)" 'window { }
nivui {
    Panel(center, color default).show {
        Button(size (30, 30))
        Scroll().show {
            Button(size (200, 100))
        }
    }
}'
  echo "######## panels: more than one Scroll, hidden panels"
  ev "two Scrolls in two panels, each with its own offset (1:30,2:60)" 'window { }
nivui {
    Panel(left, fixed size 250, color default).show {
        Scroll().show {
            Button(size (200, 100))
            Button(size (200, 100))
            Button(size (200, 100))
            Button(size (200, 100))
            Button(size (200, 100))
            Button(size (200, 100))
            Button(size (200, 100))
        }
    }
    Panel(center, color invert).show {
        Scroll().show {
            Button(size (200, 100))
            Button(size (200, 100))
            Button(size (200, 100))
            Button(size (200, 100))
            Button(size (200, 100))
            Button(size (200, 100))
            Button(size (200, 100))
        }
    }
}' NV_WIN_SCROLL=1:30,2:60
  one "a Scroll in a hidden panel (visible false): nothing is made" 'window { }
nivui {
    Panel(left, fixed size 250, visible false).show {
        Scroll().show {
            Button(size (200, 100))
        }
    }
    Panel(center).show { Button(size (20, 20)) }
}'
  one "a Hold in a Panel that is inside the show of a left panel (a Hold inside a Hold's room is a Panel too)" 'window { }
nivui {
    Panel(left, fixed size 250, color default).show {
        Hold("bar", top 30, color invert).show {
            Button(size (40, 20))
        }
        Scroll(hold "bar", release up).show {
            Button(size (200, 100))
            Button(size (200, 100))
        }
    }
}'
  echo "######## the mistakes (plain English, one message each)"
  one "Hold without an id" 'window { }
nivui {
    Panel(center).show {
        Hold(top 48).show { }
    }
}'
  one "Hold with a number as id" 'window { }
nivui {
    Panel(center).show {
        Hold(5, top 48).show { }
    }
}'
  one "Hold without top N or bottom N" 'window { }
nivui {
    Panel(center).show {
        Hold("a", color default).show { }
    }
}'
  one "Hold with top and bottom" 'window { }
nivui {
    Panel(center).show {
        Hold("a", top 40, bottom 40).show { }
    }
}'
  one "top without a height" 'window { }
nivui {
    Panel(center).show {
        Hold("a", top).show { }
    }
}'
  one "a left Hold: Karan will say" 'window { }
nivui {
    Panel(center).show {
        Hold("a", left 40).show { }
    }
}'
  one "a right Hold: Karan will say" 'window { }
nivui {
    Panel(center).show {
        Hold("a", right 40).show { }
    }
}'
  one "a center Hold: Karan will say" 'window { }
nivui {
    Panel(center).show {
        Hold("a", center).show { }
    }
}'
  one "Hold without .show" 'window { }
nivui {
    Panel(center).show {
        Hold("a", top 40)
    }
}'
  one "Hold in nivui outside a panel's show" 'window { }
nivui {
    Hold("a", top 40).show { }
    Panel(center).show { }
}'
  one "Hold inside a Layout" 'window { }
nivui {
    Panel(center).show {
        Layout(top to bottom).show {
            Hold("a", top 40).show { }
        }
    }
}'
  one "Hold inside a Scroll" 'window { }
nivui {
    Panel(center).show {
        Scroll().show {
            Hold("a", top 40).show { }
        }
    }
}'
  one "Hold inside an if" 'window { }
nivui {
    let on = true
    Panel(center).show {
        if on {
            Hold("a", top 40).show { }
        }
    }
}'
  one "Hold in a fn" 'window { }
fn bar() {
    Hold("a", top 40).show { }
}
nivui {
    Panel(center).show { bar() }
}'
  one "two Holds with the same id (a run time stop)" 'window { }
nivui {
    Panel(center).show {
        Hold("a", top 40).show { }
        Hold("a", bottom 40).show { }
    }
}'
  one "Scroll outside a panel's show" 'window { }
nivui {
    Scroll().show { }
    Panel(center).show { }
}'
  one "Scroll in a fn" 'window { }
fn list() {
    Scroll().show { Button(size (20, 20)) }
}
nivui {
    Panel(center).show { list() }
}'
  one "Scroll without .show" 'window { }
nivui {
    Panel(center).show {
        Scroll(hold "a")
    }
}'
  one "Scroll with a word it does not know" 'window { }
nivui {
    Panel(center).show {
        Scroll(speed 3).show { }
    }
}'
  one "release alone" 'window { }
nivui {
    Panel(center).show {
        Scroll(release).show { }
    }
}'
  one "release left" 'window { }
nivui {
    Panel(center).show {
        Scroll(release left).show { }
    }
}'
  one "release up twice" 'window { }
nivui {
    Panel(center).show {
        Scroll(release up, release up).show { }
    }
}'
  one "release down twice" 'window { }
nivui {
    Panel(center).show {
        Scroll(release down, release down).show { }
    }
}'
  one "coverage twice" 'window { }
nivui {
    Panel(center).show {
        Scroll(coverage "a", coverage "b").show { }
    }
}'
  one "coverage without a name" 'window { }
nivui {
    Panel(center).show {
        Scroll(coverage).show { }
    }
}'
  one "hold without an id" 'window { }
nivui {
    Panel(center).show {
        Scroll(hold).show { }
    }
}'
  one "a text in quotes that is not after hold" 'window { }
nivui {
    Panel(center).show {
        Scroll(release up, "top").show { }
    }
}'
  one "the same hold named twice (a run time stop)" 'window { }
nivui {
    Panel(center).show {
        Hold("a", top 40).show { }
        Scroll(hold "a", "a").show { }
    }
}'
  one "a Scroll inside a Scroll: Karan will say" 'window { }
nivui {
    Panel(center).show {
        Scroll().show {
            Scroll().show { }
        }
    }
}'
  one "a Scroll inside a Layout: Karan will say" 'window { }
nivui {
    Panel(center).show {
        Layout(top to bottom).show {
            Scroll().show { }
        }
    }
}'
  echo "######## C unit: the mouse, the wheel and what is in view (no window system)"
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] C unit scroll_test  ($((SECONDS-T0))s)" >&3
  ( cd $T && ${CC:-cc} -I$P/runtime_os $HERE/scroll_test.c $P/nvos.a $(cat $P/nvos.a.link 2>/dev/null) -lm -o scroll_test 2>&1 && ./scroll_test; echo "exit $?" )
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/scroll_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/scroll_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
