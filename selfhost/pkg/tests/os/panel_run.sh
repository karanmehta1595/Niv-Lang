#!/bin/bash
# B2a: nivui { Panel(..) } of main.niv.  usage: bash tests/os/panel_run.sh   (result: ALL OK or the diff;  WRITE=1 writes panel_expected.txt)
# Like run.sh: NV_WIN_DUMP=1 makes the OS layer print the window AND the panels with the place of each (nvpanel.c nvp_layout), so no window opens
# and the whole way main.niv -> nivc (uiwords.niv) -> ui package (panel.niv) -> C is checked.  NV_WIN_DARK=1 pretends the system is dark.
# The real drawing (Cocoa, nvpanel_mac.m) is looked at by a person on a Mac: tests/os/gui/panel_check.niv.
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
# live progress (Karan's rule): one line per case on stderr, "[n/total] title (Ns)"; stdout stays exactly what is compared
exec 3>&2
TOTAL=$(( $(grep -c '^  \(one\|dark\|drag\|say\) "' "$0") + 1 )); NOW=0; T0=$(date +%s)
prog() { NOW=$((NOW+1)); echo "[$NOW/$TOTAL] $1 ($(( $(date +%s) - T0 ))s)" >&3; }
D() { NV_WIN_DUMP=1 "$N" run "$@" 2>&1; echo "exit $?"; }
say() { prog "$1"; echo "== $1"; }
one() { # one <title> <program text>
  prog "$1"; echo "== $1"; printf '%s\n' "$2" > $T/one.niv; ( cd $T && D one.niv ); }
dark() { # dark <title> <program text>: the same, with the system in dark mode
  prog "$1 (system dark)"; echo "== $1 (system dark)"; printf '%s\n' "$2" > $T/one.niv; ( cd $T && NV_WIN_DARK=1 D one.niv ); }
drag() { # drag <title> <drags> <program text>: the same, after the person dragged edges (NV_PNL_DRAG="2:+50,0 1:0,-30" = panel number : dx,dy)
  prog "$1 (drag $2)"; echo "== $1 (drag $2)"; printf '%s\n' "$3" > $T/one.niv; ( cd $T && NV_PNL_DRAG="$2" D one.niv ); }
{
  echo "######## the four sides and the center"
  one "left panel: fixed size" 'window { }
nivui {
    Panel(left, fixed size 120)
}'
  one "every side, claim in the order written (the window is 800 x 600)" 'window { }
nivui {
    Panel(top, fixed size 40)
    Panel(left, fixed size 100)
    Panel(right, fixed size 60)
    Panel(bottom, fixed size 30)
    Panel(center)
}'
  one "a smaller window: size 400 300" 'window {
    size 400 300
}
nivui {
    Panel(left, fixed size 100)
    Panel(center)
}'
  one "a panel bigger than what is left is cut to it" 'window {
    size 200 100
}
nivui {
    Panel(left, fixed size 150)
    Panel(right, fixed size 150)
}'
  one "free: measured from the whole window, takes no room (claim written out is the default)" 'window { }
nivui {
    Panel(left, fixed size 100, claim)
    Panel(top, fixed size 50, free)
    Panel(center)
}'
  one "free right and bottom ignore the left / top panels" 'window { }
nivui {
    Panel(left, fixed size 100)
    Panel(top, fixed size 40)
    Panel(right, fixed size 70, free)
    Panel(bottom, fixed size 20, free)
    Panel(center, free)
}'
  echo "######## sizes"
  one "range clamps the fixed size" 'window { }
nivui {
    Panel(left, fixed size 300, range (120, 200))
    Panel(right, fixed size 10, range (50.5, 480))
}'
  one "range alone: the panel starts at its smallest size" 'window { }
nivui {
    Panel(left, range (120.0, 480))
}'
  one "numbers can be names and calculations" 'let w = 90
window { }
nivui {
    Panel(left, fixed size w)
    Panel(top, fixed size (w / 2 + 5))
}'
  echo "######## look"
  one "frame words: frame(true)  frame(false)" 'window { }
nivui {
    Panel(left, fixed size 10, frame(false))
    Panel(top, fixed size 10, frame(true))
    Panel(bottom, fixed size 10, frame(false))
}'
  one "color: light(..) dark(..), a text, rgb, rgba" 'window { }
nivui {
    Panel(left, fixed size 10, color light("F2F2F7") dark("2C2C2E"))
    Panel(right, fixed size 10, color "#336699")
    Panel(top, fixed size 10, color rgb(10, 20, 30))
    Panel(bottom, fixed size 10, color rgba(10, 20, 30, 40))
    Panel(center, color dark(rgba(0, 0, 0, 40)) light("#fff"))
}'
  one "color from a variable (a colour text)" 'window { }
nivui {
    let bg = "1C1C1E"
    Panel(left, fixed size 10, color bg)
}'
  one "if is_dark / if is_light: the system is light" 'window { }
nivui {
    let bg = "FFFFFF"
    if is_dark { bg = "1C1C1E" }
    let edge = "000000"
    if is_light { edge = "999999" }
    Panel(left, fixed size 10, color bg, stroke 1, stroke color edge)
}'
  dark "if is_dark / if is_light" 'window { }
nivui {
    let bg = "FFFFFF"
    if is_dark { bg = "1C1C1E" }
    let edge = "000000"
    if is_light { edge = "999999" }
    Panel(left, fixed size 10, color bg, stroke 1, stroke color edge)
}'
  one "opacity (0 = nothing shows, over 100 counts as 100)" 'window { }
nivui {
    Panel(left, fixed size 10, color "336699", opacity 0)
    Panel(right, fixed size 10, color "336699", opacity 55.5)
    Panel(top, fixed size 10, color "336699", opacity 300)
}'
  one "stroke: one width, four widths, some sides" 'window { }
nivui {
    Panel(left, fixed size 10, stroke 1.5)
    Panel(right, fixed size 10, stroke (1, 2, 3, 4))
    Panel(top, fixed size 10, stroke top 1.2 bottom 1.1)
    Panel(bottom, fixed size 10, stroke right 3, stroke color rgba(255, 0, 0, 50))
}'
  one "stroke color: light(..) dark(..)" 'window { }
nivui {
    Panel(left, fixed size 10, stroke 1, stroke color light("000000") dark("FFFFFF"))
}'
  one "radius: one number, the corners by name (short and long names)" 'window { }
nivui {
    Panel(left, fixed size 10, radius 12)
    Panel(right, fixed size 10, radius tl 8 br 12)
    Panel(top, fixed size 10, radius topleft 1 topright 2 bottomleft 3 bottomright 4)
    Panel(bottom, fixed size 10, radius br 6.5)
}'
  one "padding: the sides you write (the content is inside)" 'window { }
nivui {
    Panel(left, fixed size 120, padding left 12 top 8)
    Panel(center, padding left 1 right 2 top 3 bottom 4)
}'
  one "everything in one line" 'window { }
nivui {
    Panel(left, fixed size 120, range (100, 300), frame(false), color light("F2F2F7") dark("2C2C2E"), opacity 80, stroke top 1.2 bottom 1.1, stroke color "#FF0000", radius 12, padding left 12 top 8, free)
}'
  one "one panel over several lines, with a comment between" 'window { }
nivui {
    Panel(left,
        fixed size 120,
        # the look
        color "336699",
        radius 6)
}'
  echo "######## where the blocks are"
  one "nivui before the window block" 'nivui {
    Panel(left, fixed size 77)
}
window {
    title "after"
}'
  one "nivui inside the window block, and two nivui blocks" 'print("before")
window {
    title "in"
    nivui {
        Panel(left, fixed size 11)
    }
}
nivui {
    Panel(right, fixed size 22)
}
print("after")'
  one "an empty nivui and no panels: nothing changes" 'window { title "x" }
nivui {
}'
  one "a window without nivui prints no panels" 'window { title "plain" }'
  one "panels in an if: the if becomes visible (BOARD co)" 'window { }
nivui {
    if is_dark {
        Panel(left, fixed size 10)
    } else {
        Panel(left, fixed size 20)
    }
}'
  echo "######## mistakes"
  one "nivui with panels, no window" 'nivui {
    Panel(left, fixed size 10)
}'
  rm -rf $T/pk; mkdir -p $T/pk/src
  printf 'name = "pk"\n' > $T/pk/pack.kind
  printf 'window { }\n' > $T/pk/src/main.niv
  printf 'nivui {\n    Panel(left, fixed size 10)\n}\nfn helper() -> Int {\n    1\n}\n' > $T/pk/src/other.niv
  say "nivui with panels in src/other.niv (not the main file): works since Karan (bd), 26 Nov"
  ( cd $T/pk && D . )
  # nivui in several files: the panels come in the order of the files (src/*.niv sorted), the blocks of main.niv last
  rm -rf $T/pk2; mkdir -p $T/pk2/src
  printf 'name = "pk2"\n' > $T/pk2/pack.kind
  printf 'window {\n    size 500 300\n}\nnivui {\n    Panel(center, color "00FF00")\n}\n' > $T/pk2/src/main.niv
  printf 'nivui {\n    Panel(left, fixed size 100, color "FF0000")\n}\n' > $T/pk2/src/ui.niv
  printf 'nivui { Panel(top, fixed size 30, color "0000FF") }\n' > $T/pk2/src/more.niv
  say "nivui in three files: more.niv, ui.niv, then main.niv last"
  ( cd $T/pk2 && D . )
  # nivui in another file but no window in main.niv: a clear error
  rm -rf $T/pk3; mkdir -p $T/pk3/src
  printf 'name = "pk3"\n' > $T/pk3/pack.kind
  printf 'print("hi")\n' > $T/pk3/src/main.niv
  printf 'nivui {\n    Panel(left, fixed size 10)\n}\n' > $T/pk3/src/ui.niv
  say "nivui in ui.niv, main.niv has no window"
  ( cd $T/pk3 && D . )
  # an empty nivui { } in another file is fine
  rm -rf $T/pk4; mkdir -p $T/pk4/src
  printf 'name = "pk4"\n' > $T/pk4/pack.kind
  printf 'window { }\nnivui {\n    Panel(center)\n}\n' > $T/pk4/src/main.niv
  printf 'nivui {\n}\n' > $T/pk4/src/ui.niv
  say "empty nivui in ui.niv"
  ( cd $T/pk4 && D . )
  one "no side" 'window { }
nivui {
    Panel()
}'
  one "bad side" 'window { }
nivui {
    Panel(middle, fixed size 10)
}'
  one "side first" 'window { }
nivui {
    Panel(fixed size 10, left)
}'
  one "left panel without a size" 'window { }
nivui {
    Panel(left)
}'
  one "center panel with a size" 'window { }
nivui {
    Panel(center, fixed size 10)
}'
  one "center panel with a range" 'window { }
nivui {
    Panel(center, range (1, 2))
}'
  one "fixed alone" 'window { }
nivui {
    Panel(left, fixed 10)
}'
  one "fixed size without a number" 'window { }
nivui {
    Panel(left, fixed size)
}'
  one "fixed size with text" 'window { }
nivui {
    Panel(left, fixed size "10")
}'
  one "fixed size with two numbers" 'window { }
nivui {
    Panel(left, fixed size 10 20)
}'
  one "range without brackets" 'window { }
nivui {
    Panel(left, range 10 20)
}'
  one "range with three numbers" 'window { }
nivui {
    Panel(left, range (10, 20, 30))
}'
  one "range with the big number first (message at run time)" 'window { }
nivui {
    Panel(left, range (300, 20))
}'
  one "word written twice" 'window { }
nivui {
    Panel(left, fixed size 10, fixed size 20)
}'
  one "frame without brackets" 'window { }
nivui {
    Panel(left, fixed size 10, frame)
}'
  one "frame(None)" 'window { }
nivui {
    Panel(left, fixed size 10, frame(None))
}'
  one "!color" 'window { }
nivui {
    Panel(left, fixed size 10, !color)
}'
  one "!frame is not written any more" 'window { }
nivui {
    Panel(left, fixed size 10, !frame)
}'
  one "color without a value" 'window { }
nivui {
    Panel(left, fixed size 10, color)
}'
  one "color: not a colour" 'window { }
nivui {
    Panel(left, fixed size 10, color "red")
}'
  one "color: only light" 'window { }
nivui {
    Panel(left, fixed size 10, color light("FFFFFF"))
}'
  one "color: default is not decided for panels" 'window { }
nivui {
    Panel(left, fixed size 10, color default)
}'
  one "color: rgb with 4 numbers" 'window { }
nivui {
    Panel(left, fixed size 10, color rgb(1, 2, 3, 4))
}'
  one "color: alpha over 100" 'window { }
nivui {
    Panel(left, fixed size 10, color rgba(1, 2, 3, 200))
}'
  one "opacity without a number" 'window { }
nivui {
    Panel(left, fixed size 10, opacity)
}'
  one "opacity with text" 'window { }
nivui {
    Panel(left, fixed size 10, opacity "50")
}'
  one "stroke without a value" 'window { }
nivui {
    Panel(left, fixed size 10, stroke)
}'
  one "stroke with three numbers" 'window { }
nivui {
    Panel(left, fixed size 10, stroke (1, 2, 3))
}'
  one "stroke top written twice" 'window { }
nivui {
    Panel(left, fixed size 10, stroke top 1 top 2)
}'
  one "stroke side without a number" 'window { }
nivui {
    Panel(left, fixed size 10, stroke top bottom 2)
}'
  one "stroke: a wrong side word" 'window { }
nivui {
    Panel(left, fixed size 10, stroke top 1 middle 2)
}'
  one "radius with four numbers in a row" 'window { }
nivui {
    Panel(left, fixed size 10, radius 1 2 3 4)
}'
  one "radius without a value" 'window { }
nivui {
    Panel(left, fixed size 10, radius)
}'
  one "radius: a wrong corner" 'window { }
nivui {
    Panel(left, fixed size 10, radius tl 1 middle 2)
}'
  one "radius corner written twice" 'window { }
nivui {
    Panel(left, fixed size 10, radius tl 1 topleft 2)
}'
  one "padding with four numbers in a row (not used)" 'window { }
nivui {
    Panel(left, fixed size 10, padding 1 2 3 4)
}'
  one "padding: one number and a side word" 'window { }
nivui {
    Panel(left, fixed size 10, padding 10 left 5)
}'
  one "padding: nothing after it" 'window { }
nivui {
    Panel(left, fixed size 10, padding)
}'
  one "padding: a negative number" 'window { }
nivui {
    Panel(left, fixed size 10, padding -3)
}'
  one "padding: a wrong side" 'window { }
nivui {
    Panel(left, fixed size 10, padding left 1 middle 2)
}'
  one "free with something after it" 'window { }
nivui {
    Panel(left, fixed size 10, free 3)
}'
  one "not decided: center_x" 'window { }
nivui {
    Panel(left, fixed size 10, center_x)
}'
  one "not decided: center x" 'window { }
nivui {
    Panel(left, fixed size 10, center x)
}'
  one "not decided: scroll" 'window { }
nivui {
    Panel(left, fixed size 10, scroll)
}'
  one "not decided: shadow" 'window { }
nivui {
    Panel(left, fixed size 10, shadow)
}'
  one "not decided: glass" 'window { }
nivui {
    Panel(left, fixed size 10, glass)
}'
  one "not a panel word: gap" 'window { }
nivui {
    Panel(left, fixed size 10, gap 4)
}'
  one "outpanel is read, but not decided" 'window { }
nivui {
    OutPanel(left, fixed size 10)
}'
  one "outpanel with a mistake shows the mistake first" 'window { }
nivui {
    OutPanel(left, fixed size)
}'
  one "unknown word with a did-you-mean" 'window { }
nivui {
    Panel(left, fixed size 10, colour "ff0000")
}'
  one "unknown word: opacitty" 'window { }
nivui {
    Panel(left, fixed size 10, opacitty 5)
}'
  one "a panel word that is not at the start of a line" 'window { }
nivui {
    let x = Panel(left, fixed size 10)
}'
  one "panel not closed" 'window { }
nivui {
    Panel(left, fixed size 10
}'
  one "a comma too many" 'window { }
nivui {
    Panel(left, , fixed size 10)
}'
  one "Ui { } still gets the old message" 'window { }
Ui {
}'
  echo "######## padding with one number (Karan bw): all four sides"
  one "padding 10 = 10 px on every side" 'window { }
nivui {
    Panel(left, fixed size 120, padding 10)
    Panel(center, padding 10)
}'
  one "padding 10.5 and a variable" 'window { }
nivui {
    let gap = 6
    Panel(left, fixed size 120, padding 10.5)
    Panel(center, padding gap)
}'
  one "padding words still work, and give the same as one number" 'window { }
nivui {
    Panel(left, fixed size 120, padding left 10 right 10 top 10 bottom 10)
    Panel(center, padding 10)
}'
  one "padding bigger than the panel: the panel is 0 wide, nothing breaks" 'window { }
nivui {
    Panel(left, fixed size 30, padding 20)
}'
  echo "######## range panel: drag the inner edge (Karan bv, bi, bm) - no window, the drag is pretended with NV_PNL_DRAG"
  one "range panel, not dragged: starts at the smallest size, and says which edge is the handle" 'window { }
nivui {
    Panel(left, range (120, 480))
    Panel(right, range (100, 300))
    Panel(top, range (40, 90))
    Panel(bottom, range (30, 60))
    Panel(center)
}'
  drag "left panel (empty): its RIGHT edge, to the right = wider" "1:+80,0" 'window { }
nivui {
    Panel(left, range (120, 480))
    Panel(center)
}'
  drag "left panel: moving the edge to the left = narrower, never under the smallest" "1:-500,0" 'window { }
nivui {
    Panel(left, range (120, 480))
    Panel(center)
}'
  drag "left panel: never over the biggest" "1:+9999,0" 'window { }
nivui {
    Panel(left, range (120, 480))
    Panel(center)
}'
  drag "right panel (empty): its LEFT edge, to the left = wider" "1:-70,0" 'window { }
nivui {
    Panel(right, range (100, 300))
    Panel(center)
}'
  drag "right panel: to the right = narrower, clamped" "1:+999,0" 'window { }
nivui {
    Panel(right, range (100, 300))
    Panel(center)
}'
  drag "top panel (empty): its BOTTOM edge, down = taller" "1:0,+25" 'window { }
nivui {
    Panel(top, range (40, 90))
    Panel(center)
}'
  drag "top panel: up = shorter, clamped" "1:0,-500" 'window { }
nivui {
    Panel(top, range (40, 90))
    Panel(center)
}'
  drag "bottom panel (empty): its TOP edge, up = taller" "1:0,-20" 'window { }
nivui {
    Panel(bottom, range (30, 60))
    Panel(center)
}'
  drag "bottom panel: down = shorter, clamped" "1:0,+500" 'window { }
nivui {
    Panel(bottom, range (30, 60))
    Panel(center)
}'
  drag "a drag along the wrong axis changes nothing" "1:0,+300 2:+300,0" 'window { }
nivui {
    Panel(left, range (120, 480))
    Panel(top, range (40, 90))
    Panel(center)
}'
  drag "two drags in a row add up (then clamp)" "1:+100,0 1:+100,0 1:-50,0" 'window { }
nivui {
    Panel(left, range (120, 480))
    Panel(center)
}'
  drag "four range panels dragged at once, with padding and color" "1:+30,0 2:-30,0 3:0,+10 4:0,-10" 'window { }
nivui {
    Panel(left, range (100, 200), color "336699", padding 5)
    Panel(right, range (100, 200), color "993366", padding 5)
    Panel(top, range (40, 80))
    Panel(bottom, range (40, 80))
    Panel(center)
}'
  drag "the dragged size stays when the window is small: it is cut to what is left" "1:+300,0" 'window {
    size 300 200
}
nivui {
    Panel(left, range (50, 400))
    Panel(center)
}'
  drag "a fixed size panel with a range: the drag starts at the fixed size" "1:+10,0" 'window { }
nivui {
    Panel(left, fixed size 200, range (150, 250))
    Panel(center)
}'
  drag "no range = no handle, a drag changes nothing" "1:+80,0" 'window { }
nivui {
    Panel(left, fixed size 120)
    Panel(center)
}'
  drag "range with the same two numbers = nothing to drag" "1:+80,0" 'window { }
nivui {
    Panel(left, range (120, 120))
    Panel(center)
}'
  drag "a drag of a panel that does not exist is ignored" "7:+80,0" 'window { }
nivui {
    Panel(left, range (120, 480))
}'
  one "range on a center panel: not decided (Karan will say)" 'window { }
nivui {
    Panel(center, range (100, 200))
}'
  one "fixed size on a center panel" 'window { }
nivui {
    Panel(center, fixed size 100)
}'
  one "range on a free panel is a handle too" 'window { }
nivui {
    Panel(left, range (100, 200), free)
}'
  echo "######## shadow: a panel has none (Karan bs)"
  one "no shadow word: a panel draws no shadow, the word gives its plain message" 'window { }
nivui {
    Panel(left, fixed size 10, shadow)
}'
  echo "######## build, then run"
  prog "build, then run"
  rm -rf $T/bp; mkdir -p $T/bp/src
  printf 'name = "bp"\n' > $T/bp/pack.kind
  printf 'window {\n    size 500 400\n}\nnivui {\n    Panel(left, fixed size 100, color "336699")\n    Panel(center)\n}\n' > $T/bp/src/main.niv
  ( cd $T/bp && "$N" build . -o $T/bprog 2>&1 | sed 's/in [0-9.]*s//' ; NV_WIN_DUMP=1 $T/bprog 2>&1; echo "exit $?" )
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/panel_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/panel_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
