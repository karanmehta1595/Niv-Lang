#!/bin/bash
# B3: nivui { Panel(..).show { Button(..) } }.  usage: bash tests/os/show_run.sh   (result: ALL OK or the diff;  WRITE=1 writes show_expected.txt)
# NV_WIN_DUMP=1 makes the OS layer run the show { } loop for NV_WIN_FRAMES frames (default 2) and then print the window, the panels and the buttons of the
# last frame (nvwin_core.c nv_win_frame, nvbtn.c).  NV_WIN_CLICK=1,2 / NV_WIN_HOVER=1 say "the user clicked / hovered button 1 and 2 of the frame before"
# (frame 2 sees it), so  if b.clicked { }  can be tested without a screen.  The drawing (Cocoa, nvbtn_mac.m) is looked at by a person: tests/os/gui/button_check.niv.
# One line per case goes to stderr while it runs:  [12/40] title  (38s)
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
TOTAL=$(( $(grep -c '^  \(one\|ev\|mf\) "' "$0") + 5 ))
NUM=0; T0=$SECONDS
exec 3>&2
D() { NV_WIN_DUMP=1 "$N" run "$@" 2>&1; echo "exit $?"; }
prog() { echo "== $1"; printf '%s\n' "$2" > $T/one.niv; }
one() { # one <title> <program text>
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  prog "$1" "$2"; ( cd $T && D one.niv ); }
ev() { # ev <title> <env> <program text>: the same, with an environment (NV_WIN_CLICK=.. NV_WIN_FRAMES=..)
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  prog "$1 [$2]" "$3"; ( cd $T && env $2 bash -c "NV_WIN_DUMP=1 '$N' run one.niv 2>&1; echo \"exit \$?\"" ); }
mkmf() { rm -rf $T/mf; mkdir -p $T/mf/src; printf 'name = "mf"\n' > $T/mf/pack.kind; printf 'window { }\n' > $T/mf/src/main.niv; }
mf() { # mf <title> <env>: run the project in $T/mf (files written before the call)
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  echo "== $1 [$2]"; ( cd $T/mf && env $2 bash -c "NV_WIN_DUMP=1 '$N' run . 2>&1; echo \"exit \$?\"" ); }
{
  echo "######## the frame loop: show { } runs on every redraw, state outside it stays"
  one "an empty Button in a left panel (2 frames, no click)" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let b = Button()
    }
}'
  ev "state outside show stays, show runs every frame (4 frames)" "NV_WIN_FRAMES=4" 'window { }
nivui {
    let frames = 0
    Panel(left, fixed size 120).show {
        frames += 1
        print("frame {frames}")
        let b = Button(size (30))
    }
}'
  ev "clicked: button 1 is clicked in frame 2" "NV_WIN_CLICK=1" 'window { }
nivui {
    let clicks = 0
    Panel(left, fixed size 120).show {
        let sidebar button = Button(size (40))
        if sidebar button.clicked {
            clicks += 1
            print("clicked {clicks}")
        }
    }
}'
  ev "clicked: not clicked prints nothing" "NV_WIN_FRAMES=2" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let sidebar button = Button(size (40))
        if sidebar button.clicked { print("clicked") }
    }
}'
  ev "if Button(..).clicked in one line" "NV_WIN_CLICK=1" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        if Button(size (40)).clicked { print("clicked") }
    }
}'
  ev "if Button(..).clicked on several lines" "NV_WIN_CLICK=1" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        if Button(
            size (40),
            color default
        ).clicked { print("clicked") }
    }
}'
  ev "hovered" "NV_WIN_HOVER=2" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(size (40))
        let b = Button(size (40))
        if b.hovered { print("b hovered") }
        if a.hovered { print("a hovered") }
    }
}'
  ev "a space in the button name" "NV_WIN_CLICK=1" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        let catg btn = Button(size (20, 10))
        if catg btn.clicked { print("catg btn clicked") }
    }
}'
  echo "######## the fields of a Button"
  one "every field of the example (Karan, BOARD bj)" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let sidebar button = Button(color invert, opacity 20, size vec2(40, 20),
            hover(pop 1.4 px, color invert, opacity 40),
            image(Image(light("a.svg") dark("b.svg"), size vec2(20, 24), color invert)),
            text(Text("ABC"), color invert, size 12, bold extra),
            hover_text("sidebar"))
    }
}'
  one "size: (40) = 40 x 40" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let b = Button(size (40))
    }
}'
  one "size: (40, 20) = width, height" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let b = Button(size (40, 20))
    }
}'
  one "size: vec2(40, 20)" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let b = Button(size vec2(40, 20))
    }
}'
  one "size: a vec2 variable" 'window { }
nivui {
    let sz = vec2(30, 50)
    Panel(left, fixed size 120).show {
        let b = Button(size sz)
    }
}'
  one "size: 40 20 (two numbers)" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let b = Button(size 40 20)
    }
}'
  one "size: one number 40" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let b = Button(size 40)
    }
}'
  one "no size: 40 x 40 and the buttons go one under the other" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(color "336699")
        let b = Button(size (50, 20))
        let c = Button()
    }
}'
  one "stroke: one number, and stroke color default" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let b = Button(stroke 1.2, stroke color default)
    }
}'
  one "stroke: (top, left, bottom, right) and stroke color light/dark" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let b = Button(stroke (1, 2, 3, 4), stroke color light("FF0000") dark("00FF00"))
    }
}'
  one "stroke: some sides, stroke color invert" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let b = Button(stroke left 1.2 right 1.0 top 12 bottom 1.2, stroke color invert)
    }
}'
  one "stroke color as a hex text and as rgba" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(stroke 1, stroke color "336699")
        let b = Button(stroke 1, stroke color rgba(10, 20, 30, 50))
    }
}'
  one "radius: one number, and corners" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(radius 8)
        let b = Button(radius tl 8 tr 4 bl 0 br 12)
    }
}'
  one "color: default, invert, text, light/dark, rgb, and opacity" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(color default)
        let b = Button(color invert, opacity 0)
        let c = Button(color "1C1C1E", opacity 100)
        let d = Button(color light("FFFFFF") dark("1C1C1E"), opacity 55.5)
        let e = Button(color rgb(1, 2, 3))
    }
}'
  one "hover: pop in pixels, pop as a scale, only color, empty" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(hover(pop 2.1 px))
        let b = Button(hover(pop 1.2))
        let c = Button(hover(color default))
        let d = Button(hover())
    }
}'
  one "image: light + dark, only light, only dark, one path for both" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(image(Image(light("a.svg") dark("b.svg"), size (20))))
        let b = Button(image(Image(light("a.svg"))))
        let c = Button(image(Image(dark("b.svg"), size (20, 24), color default)))
        let d = Button(image(Image("one.svg", color invert)))
    }
}'
  one "image: the path is a const / variable" 'const ICON = "icons/home.svg"
window { }
nivui {
    let dark path = "icons/home dark.svg"
    Panel(left, fixed size 120).show {
        let a = Button(image(Image(light(ICON) dark(dark path))))
    }
}'
  one "text: bold low / medium / high / extra, color, size" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(text(Text("A"), bold low))
        let b = Button(text(Text("B"), bold medium, size 14.5))
        let c = Button(text(Text("C"), bold high, color default))
        let d = Button(text(Text("D"), bold extra, color "336699"))
        let e = Button(text(Text("no extras")))
    }
}'
  one "hover_text" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(hover_text("sidebar"))
    }
}'
  echo "######## panels and shows together"
  one "two panels with buttons, one panel without show" 'window { }
nivui {
    Panel(top, fixed size 50, color default).show {
        let a = Button(size (30))
        let b = Button(size (30))
    }
    Panel(left, fixed size 100)
    Panel(center).show {
        let c = Button(size (60, 20))
    }
}'
  ev "two shows run in the order written, every frame" "NV_WIN_FRAMES=2" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        print("left show")
        let a = Button()
    }
    Panel(right, fixed size 100).show {
        print("right show")
        let b = Button()
    }
}'
  one "two nivui blocks, state of the first used in the show of the second" 'window { }
nivui {
    let label = "ABC"
}
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(text(Text(label)))
    }
}'
  one "a fn of the nivui block that makes a Button" 'window { }
nivui {
    fn make button(name: String) -> UiBtn {
        Button(text(Text(name)), size (30))
    }
    Panel(left, fixed size 100).show {
        let a = make button("one")
        let b = make button("two")
    }
}'
  one "if is_dark inside show" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let c = "FFFFFF"
        if is_dark { c = "000000" }
        let a = Button(color c)
    }
}'
  one "Button outside a show: a message once, no button" 'window { }
nivui {
    let a = Button(size (30))
    Panel(left, fixed size 100)
}'
  echo "######## Button blur N / blur (B3, BOARD ch)"
  one "blur 40 with color, opacity and radius" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(size (60, 30), color "#336699", opacity 30, radius 12, blur 40)
    }
}'
  one "blur without a number = the material blur of the system" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(size (60, 30), blur)
    }
}'
  one "blur 0, blur 100, blur 150 (counts as 100)" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(size (20), blur 0)
        let b = Button(size (20), blur 100)
        let c = Button(size (20), blur 150)
    }
}'
  one "blur from a name and a calculation" 'window { }
nivui {
    let level = 25
    Panel(left, fixed size 120).show {
        let a = Button(size (20), blur level)
        let b = Button(size (20), blur (level * 2))
    }
}'
  one "hover(blur 40) alone, and with pop and color" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(size (30), hover(blur 40))
        let b = Button(size (30), blur 10, hover(pop 2 px, color invert, opacity 50, blur 60))
    }
}'
  one "hover(blur) = the material blur on hover" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(size (30), blur 10, hover(blur))
    }
}'
  ev "blur is kept when the button is hovered" "NV_WIN_HOVER=1" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(size (30), blur 20, hover(blur 70))
    }
}'
  one "blur with text and image" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(size (60, 30), blur 30, text(Text("Hi"), bold high))
    }
}'
  one "blur written as text = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(blur "40")
    }
}'
  one "blur with two numbers = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(blur 10 20)
    }
}'
  one "blur twice = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(blur 10, blur 20)
    }
}'
  one "hover blur twice = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(hover(blur 10, blur 20))
    }
}'
  one "hover blur with text = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(hover(blur "x"))
    }
}'
  echo "######## SButton(..) = the system's glass button (B3, BOARD ch 2)"
  one "SButton with size and radius" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(size (60, 30), radius 15)
    }
}'
  one "SButton with every word it knows" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(size (60, 30), radius tl 10 br 10, hover(pop 2 px), image(Image("a.svg", size (16))), text(Text("Go"), bold high, size 12), hover_text("go"))
    }
}'
  one "SButton empty, next to a Button" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton()
        let b = Button(size (30), color "#336699")
    }
}'
  ev "SButton is clicked" "NV_WIN_CLICK=1" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(size (40))
        if a.clicked { print("glass clicked") }
    }
}'
  one "SButton in a Layout" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        Layout(left to right, left 10, center y, gap 6).show {
            let a = SButton(size (40, 24))
            let b = SButton(size (40, 24), radius 12)
        }
    }
}'
  one "SButton outside a show = message" 'window { }
nivui {
    let a = SButton(size (30))
    Panel(left, fixed size 100)
}'
  one "SButton with color = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(color "#336699")
    }
}'
  one "SButton with opacity = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(opacity 50)
    }
}'
  one "SButton with blur = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(blur 20)
    }
}'
  one "SButton with stroke = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(stroke 1)
    }
}'
  one "SButton hover color = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(hover(color invert))
    }
}'
  one "SButton hover blur = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(hover(blur 20))
    }
}'
  one "unknown SButton word with a did-you-mean" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(radious 4)
    }
}'
  one "SButton written inside a Button = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = Button(SButton)
    }
}'
  one "SButton word twice = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(size (3), size (4))
    }
}'
  one "SButton not closed = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = SButton(size (3)
    }
}'
  echo "######## messages"
  one "unknown Button word with a did-you-mean" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(colour "ff0000")
    }
}'
  one "a Button word that comes later (glass)" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(glass)
    }
}'
  one "a ! word in a Button" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(!color)
    }
}'
  one "a word twice" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(size (3), size (4))
    }
}'
  one "size with three numbers" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(size (1, 2, 3))
    }
}'
  one "size with nothing" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(size)
    }
}'
  one "hover: an unknown word" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(hover(grow 2))
    }
}'
  one "hover: pop needs a number" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(hover(pop px))
    }
}'
  one "text: must start with Text(..)" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(text("ABC", bold low))
    }
}'
  one "text: bold with a wrong level" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(text(Text("A"), bold heavy))
    }
}'
  one "image: must hold Image(..)" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(image("a.svg"))
    }
}'
  one "image: dark( ) without a picture" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(image(Image(dark(), size (20))))
    }
}'
  one "image: an unknown Image word" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(image(Image("a.svg", tint red)))
    }
}'
  one "Text(..) outside text(..)" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(Text("A"))
    }
}'
  one "Button( not closed" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(size (3)
    }
}'
  one "a comma too many in a Button" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(size (3), , color default)
    }
}'
  one "a panel inside a show" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        Panel(top, fixed size 10)
    }
}'
  one "show not closed" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button()
}'
  one "panel without a window block" 'nivui {
    Panel(left, fixed size 100).show {
        let a = Button()
    }
}'
  echo "######## Button(..) in a fn of any file (BOARD cf)"
  mkmf
  printf 'fn nav(label: String, big: Bool) -> UiBtn {\n    Button(size (40, 20),\n        text(Text(label), size 12, bold high),\n        hover(pop 1.2 px, color invert))\n}\nfn twice(label: String) -> Bool {\n    let a = nav(label, true)\n    a.clicked\n}\n' > $T/mf/src/widgets.niv
  printf 'nivui {\n    let clicks = 0\n    Panel(left, fixed size 120).show {\n        let b = nav("A", false)\n        if b.clicked { clicks += 1 }\n        if twice("B") { print("B clicked") }\n        print("clicks {clicks}")\n    }\n}\n' > $T/mf/src/ui.niv
  mf "Button in widgets.niv fn, used by show of ui.niv (click 1)" "NV_WIN_CLICK=1"
  mf "same, click on the 2nd button (nested fn)" "NV_WIN_CLICK=2"
  printf 'fn solo() -> Bool {\n    Button(size (30)).clicked\n}\n' > $T/mf/src/widgets.niv
  printf 'nivui {\n    Panel(top, fixed size 50).show {\n        if solo() { print("yes") }\n    }\n}\n' > $T/mf/src/ui.niv
  mf "Button(..).clicked in a fn of another file" "NV_WIN_CLICK=1"
  printf 'fn make() -> UiBtn {\n    Button(size (30))\n}\nnivui {\n    Panel(top, fixed size 50).show {\n        let a = make()\n    }\n}\n' > $T/mf/src/ui.niv
  rm -f $T/mf/src/widgets.niv
  mf "fn above nivui in the same file" "NV_WIN_FRAMES=2"
  printf 'fn make() -> UiBtn {\n    Button(size (30))\n}\nnivui {\n    let a = make()\n    Panel(top, fixed size 50).show {\n        let b = make()\n    }\n}\n' > $T/mf/src/ui.niv
  mf "fn called outside the show = stop" "NV_WIN_FRAMES=2"
  printf 'fn make() -> UiBtn {\n    Button(colour "ff0000")\n}\n' > $T/mf/src/widgets.niv
  printf 'nivui {\n    Panel(top, fixed size 50).show {\n        let b = make()\n    }\n}\n' > $T/mf/src/ui.niv
  mf "wrong Button word in a fn of another file" "NV_WIN_FRAMES=2"
  echo "######## Layout(..).show { } and the room words (BOARD bm bn)"
  one "Layout right to left, top 10, right 10, gap 4" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        Layout(right to left, top 10, right 10, gap 4).show {
            let a = Button(size (30))
            let b = Button(size (40, 20))
        }
    }
}'
  one "Layout left to right, left 10, center y" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        Layout(left to right, left 10, center y).show {
            let a = Button(size (30))
            let b = Button(size (30))
        }
    }
}'
  one "Layout bottom to top, bottom 10, left 5 (a column from below)" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        Layout(bottom to top, bottom 10, left 5, gap 2).show {
            let a = Button(size (30))
            let b = Button(size (30, 20))
        }
    }
}'
  one "Layout vertical, center (both ways) and horizontal center x" 'window { }
nivui {
    Panel(center).show {
        Layout(vertical, center).show {
            let a = Button(size (40))
            let b = Button(size (40))
        }
        Layout(horizontal, center x, bottom 10).show {
            let c = Button(size (20))
            let d = Button(size (20))
        }
    }
}'
  one "Layout with no words = a column from the top left; written on one line" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        Layout().show { let a = Button(size (30)) }
        let b = Button(size (30))
    }
}'
  one "two Layouts in one panel, then the rest of the room (toolbar)" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        Layout(left to right, left 10).show {
            let a = Button(size (30))
            let b = Button(size (30))
        }
        Layout(right to left, right 10).show {
            let c = Button(size (30))
        }
        let gapw = available_width
        print("frame {frame_width} x {frame_height}, available {available_width} x {available_height}, gap {gapw}")
        Layout(left to right, left 100).show {
            let m = Button(size (40))
        }
    }
}'
  one "a Layout in a Layout (BOARD cr: it was "comes later" before)" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        Layout(left to right).show {
            Layout(top to bottom).show {
                let a = Button()
            }
        }
    }
}'
  one "Layout word with a did-you-mean" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        Layout(lefft 10).show { let a = Button() }
    }
}'
  one "Layout: a wrong direction" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        Layout(left to up).show { let a = Button() }
    }
}'
  one "Layout: direction written twice" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        Layout(left to right, horizontal).show { let a = Button() }
    }
}'
  one "Layout: left and right together" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        Layout(left 10, right 10).show { let a = Button() }
    }
}'
  one "Layout: center and left together" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        Layout(center, left 10).show { let a = Button() }
    }
}'
  one "Layout: gap without a number" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        Layout(gap).show { let a = Button() }
    }
}'
  one "Layout without .show" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        Layout(left 10)
    }
}'
  one "Layout( not closed" 'window { }
nivui {
    Panel(top, fixed size 50).show {
        Layout(left 10.show { let a = Button() }
    }
}'
  one "Layout outside a show" 'window { }
nivui {
    Layout(left 10).show { let a = Button() }
}'
  one "available_width outside a show = stop" 'window { }
nivui {
    let w = available_width
    Panel(top, fixed size 50).show {
        let a = Button()
    }
}'
  printf 'fn toolbar(n: Int) -> Bool {\n    let hit = false\n    Layout(right to left, right 10, top 5, gap 2).show {\n        let a = Button(size (30))\n        let b = Button(size (30))\n        hit = a.clicked or b.clicked\n    }\n    hit\n}\n' > $T/mf/src/widgets.niv
  printf 'nivui {\n    Panel(top, fixed size 50).show {\n        if toolbar(1) { print("toolbar clicked") }\n        print("room {available_width}")\n    }\n}\n' > $T/mf/src/ui.niv
  mf "Layout in a fn of another file (click 2)" "NV_WIN_CLICK=2"
  printf 'fn toolbar() -> Int {\n    Layout(left 10).show {\n        let a = Button(size (30))\n    }\n    1\n}\nnivui {\n    let t = toolbar()\n    Panel(top, fixed size 50).show {\n        let b = Button()\n    }\n}\n' > $T/mf/src/ui.niv
  rm -f $T/mf/src/widgets.niv
  mf "fn with a Layout called outside the show = stop" "NV_WIN_FRAMES=2"
  echo "######## Image: svg (vector) and raster files, light / dark pair, color (BOARD bb)"
  printf '<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20"/>\n' > $T/ok.svg; printf 'x' > $T/ok.png; printf 'x' > $T/Photo.JPG; printf 'x' > $T/ok.webp
  one "image files that exist: svg, png, JPG (capitals), webp; light + dark pair" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(image(Image(light("ok.svg") dark("ok.png"), size (20))))
        let b = Button(image(Image("Photo.JPG", size (30, 20))))
        let c = Button(image(Image(light("ok.webp"), color default)))
    }
}'
  one "image color: invert, a hex text, rgba, light/dark pair" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(image(Image("ok.svg", color invert)))
        let b = Button(image(Image("ok.svg", color "336699")))
        let c = Button(image(Image("ok.svg", color rgba(255, 0, 0, 50))))
        let d = Button(image(Image("ok.svg", color light("111111") dark("eeeeee"))))
    }
}'
  one "image: a file name that is not a picture = stop" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(image(Image("notes.txt")))
    }
}'
  one "image: a picture file that is not there (a message, the button stays)" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        let a = Button(image(Image("missing.png")), size (30))
    }
}'
  echo "######## Text(..) widget (BOARD bz): default light 121213 / dark FFFFFF, invert the other way"
  one "Text: plain, color default / invert / hex / light-dark, size, bold levels" 'window { }
nivui {
    Panel(left, fixed size 200).show {
        Text("plain")
        Text("default", color default)
        Text("invert", color invert, size 20)
        Text("hex", color "336699", bold low)
        Text("pair", color light("111111") dark("eeeeee"), bold extra, size 10)
        let t = Text("kept", bold medium)
        let u = Text("héllo", bold high)
    }
}'
  ev "Text: dark theme (NV_WIN_DARK) changes nothing in the record, the colours are light / dark pairs" "NV_WIN_DARK=1" 'window { }
nivui {
    Panel(top, fixed size 40).show {
        Layout(left to right, left 10, gap 6).show {
            Text("A", color invert)
            let b = Button(size (30), text(Text("B"), color default))
            Text("C")
        }
    }
}'
  one "Text in a Layout with the room words" 'window { }
nivui {
    Panel(top, fixed size 40).show {
        Layout(right to left, right 10).show {
            Text("right", size 14)
            Text("end")
        }
        print("room {available_width}")
    }
}'
  one "Text: first the text, then words" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        Text(color default)
    }
}'
  one "Text: an unknown word with a did-you-mean" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        Text("a", colour default)
    }
}'
  one "Text: bold with a wrong level, size twice, size without number" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        Text("a", bold heavy)
    }
}'
  one "Text: size twice" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        Text("a", size 12, size 14)
    }
}'
  one "Text outside a show = stop" 'window { }
nivui {
    let t = Text("x")
    Panel(left, fixed size 100).show {
        let a = Button()
    }
}'
  printf 'fn label(s: String) -> UiBtn {\n    Text(s, color invert, bold high)\n}\n' > $T/mf/src/widgets.niv
  printf 'nivui {\n    Panel(left, fixed size 120).show {\n        let a = label("one")\n        let b = label("two")\n        let c = Button(size (30))\n    }\n}\n' > $T/mf/src/ui.niv
  mf "Text in a fn of another file" "NV_WIN_FRAMES=2"
  echo "######## B3 pass 3: room words without brackets, the place of image / text in a Button (ci), GroupButtons / SGroup (cj, ck)"
  one "frame_width / available_width in a sum, no brackets (let, Button size, Layout place, print)" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        let half = available_width / 2 - 4
        print("half {half}")
        let a = Button(size (available_width / 2 - 4, 30))
        Layout(left to right, left (frame_width / 4 - 10), top 10).show {
            let b = Button(size (30))
        }
        print("rest {available_width}")
    }
}'
  printf 'fn wide() -> UiBtn {\n    Button(size (frame_width / 2 - 4, 20))\n}\nfn fill() -> Float {\n    available_width / 2 - 4\n}\n' > $T/mf/src/widgets.niv
  printf 'nivui {\n    Panel(top, fixed size 60).show {\n        let a = wide()\n        print("fill {fill()}")\n    }\n}\n' > $T/mf/src/ui.niv
  mf "room words without brackets in the fns of another file" "NV_WIN_FRAMES=2"
  one "image place: left 10, top 5 / right, bottom / center x / center y / center" 'window { }
nivui {
    Panel(left, fixed size 200).show {
        let a = Button(size (80, 40), image(Image("a.svg", size (16)), left 10, top 5))
        let b = Button(size (80, 40), image(Image("a.svg", size (16)), right 6, bottom 4))
        let c = Button(size (80, 40), image(Image("a.svg", size (16)), center x))
        let d = Button(size (80, 40), image(Image("a.svg", size (16)), center y, left 3))
        let e = Button(size (80, 40), image(Image("a.svg", size (16)), center))
        let f = Button(size (80, 40), image(Image("a.svg", size (16))))
    }
}'
  one "text place: left 8 / right 8, top 2 / center, with color size bold" 'window { }
nivui {
    Panel(left, fixed size 200).show {
        let a = Button(size (80, 40), text(Text("Go"), left 8, size 12, bold high))
        let b = Button(size (80, 40), text(Text("Go"), right 8, top 2, color invert))
        let c = Button(size (80, 40), text(Text("Go"), center x, bottom 3))
        let d = Button(size (80, 40), text(Text("Go"), center))
    }
}'
  one "image and text both placed in one SButton" 'window { }
nivui {
    Panel(left, fixed size 200).show {
        let a = SButton(size (90, 40), image(Image("a.svg", size (16)), left 10), text(Text("Go"), right 10))
    }
}'
  one "place: a way written twice = message" 'window { }
nivui {
    Panel(left, fixed size 200).show {
        let a = Button(image(Image("a.svg"), left 10, right 4))
    }
}'
  one "place: center and left together = message" 'window { }
nivui {
    Panel(left, fixed size 200).show {
        let a = Button(text(Text("x"), center, left 4))
    }
}'
  one "place: left without a number = message" 'window { }
nivui {
    Panel(left, fixed size 200).show {
        let a = Button(text(Text("x"), left))
    }
}'
  one "place: a wrong word after Image(..) = message" 'window { }
nivui {
    Panel(left, fixed size 200).show {
        let a = Button(image(Image("a.svg"), middle 4))
    }
}'
  one "GroupButtons: three buttons in one capsule (defaults)" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        GroupButtons(left to right, left 10, top 10).show {
            let a = Button(size (36))
            let b = Button(size (36))
            let c = Button(size (36))
        }
    }
}'
  one "GroupButtons: every word (padding radius gap color opacity blur stroke selected)" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        GroupButtons(left to right, center x, top 8, gap 2, padding 6, radius 14, color invert, opacity 50, blur 60, stroke 1, stroke color "336699", selected 2).show {
            let a = Button(size (36, 30))
            let b = Button(size (36, 30))
        }
    }
}'
  ev "GroupButtons: selected + the hover pill (button 2 is hovered)" "NV_WIN_HOVER=2" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        GroupButtons(left 10, top 10, selected 1).show {
            let a = Button(size (36))
            let b = Button(size (36))
        }
    }
}'
  ev "GroupButtons: a click on a button of the group" "NV_WIN_CLICK=2" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        GroupButtons(left 10, top 10).show {
            let a = Button(size (36))
            let b = SButton(size (36))
            if b.clicked { print("b clicked") }
        }
    }
}'
  one "GroupButtons: blur without a number = the system blur, blur 0 = none" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        GroupButtons(left 10, top 10, blur).show {
            let a = Button(size (36))
        }
        GroupButtons(left 100, top 10, blur 0, color "336699").show {
            let a = Button(size (36))
        }
    }
}'
  one "GroupButtons column (top to bottom) with padding" 'window { }
nivui {
    Panel(left, fixed size 80).show {
        GroupButtons(top to bottom, left 8, top 8, padding 5, gap 3).show {
            let a = Button(size (30))
            let b = Button(size (30))
        }
    }
}'
  one "GroupButtons and a Layout in one panel, the room words" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        GroupButtons(left to right, left 10, top 10).show {
            let a = Button(size (36))
            let b = Button(size (36))
        }
        print("rest {available_width}")
    }
}'
  one "SGroup: two SButtons in the system's glass capsule" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        SGroup(left to right, right 10, top 10, gap 2, padding 4, selected 1).show {
            let a = SButton(size (36))
            let b = SButton(size (36), image(Image("a.svg", size (16))))
        }
    }
}'
  one "SGroup with color = message" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        SGroup(color invert).show {
            let a = SButton(size (36))
        }
    }
}'
  one "SGroup with blur = message" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        SGroup(blur 20).show {
            let a = SButton(size (36))
        }
    }
}'
  one "GroupButtons: a word it does not know (did-you-mean)" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        GroupButtons(paddin 4).show {
            let a = Button()
        }
    }
}'
  one "GroupButtons: a word twice = message" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        GroupButtons(padding 4, padding 6).show {
            let a = Button()
        }
    }
}'
  one "GroupButtons: selected without a number = message" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        GroupButtons(selected).show {
            let a = Button()
        }
    }
}'
  one "GroupButtons without .show = message" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        GroupButtons(left 10)
    }
}'
  one "GroupButtons outside a show = message" 'window { }
nivui {
    GroupButtons(left 10).show { let a = Button() }
    Panel(left, fixed size 100)
}'
  one "a group inside a Layout is not made yet" 'window { }
nivui {
    Panel(top, fixed size 70).show {
        Layout(left to right).show {
            GroupButtons(left 10).show {
                let a = Button()
            }
        }
    }
}'
  one "the old lowercase sbutton = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        let a = sbutton(size (30))
    }
}'
  one "the old lowercase group_buttons = message" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        group_buttons(left 10).show { let a = Button() }
    }
}'
  rm -f $T/mf/src/widgets.niv
  printf 'fn bar() -> Bool {\n    let hit = false\n    GroupButtons(left to right, left 10, top 5, selected 1).show {\n        let a = Button(size (30))\n        let b = Button(size (30))\n        hit = a.clicked or b.clicked\n    }\n    hit\n}\n' > $T/mf/src/widgets.niv
  printf 'nivui {\n    Panel(top, fixed size 60).show {\n        if bar() { print("bar clicked") }\n    }\n}\n' > $T/mf/src/ui.niv
  mf "GroupButtons in a fn of another file (click 2)" "NV_WIN_CLICK=2"
  echo "######## another file, then build + run"
  rm -rf $T/pk; mkdir -p $T/pk/src
  printf 'name = "pk"\n' > $T/pk/pack.kind
  printf 'window {\n    size 500 400\n}\n' > $T/pk/src/main.niv
  printf 'nivui {\n    Panel(left, fixed size 100).show {\n        let a = Button()\n    }\n}\n' > $T/pk/src/ui.niv
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] show in another file ($((SECONDS-T0))s)" >&3
  echo "== show in src/ui.niv (not main.niv)"; ( cd $T/pk && D . )
  # Karan (BOARD (ca)): main.niv holds only the window; the nivui + show { } live in ui.niv (the state is ui.niv's own)
  rm -rf $T/pk2; mkdir -p $T/pk2/src
  printf 'name = "pk2"\n' > $T/pk2/pack.kind
  printf 'window {\n    size 500 400\n}\n' > $T/pk2/src/main.niv
  printf 'nivui {\n    let frames = 0\n    Panel(left, fixed size 100).show {\n        frames += 1\n        print("frame {frames}")\n        let a = Button()\n    }\n}\n' > $T/pk2/src/ui.niv
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] show in ui.niv keeps its own state ($((SECONDS-T0))s)" >&3
  echo "== show in src/ui.niv, state in ui.niv, 3 frames"; ( cd $T/pk2 && NV_WIN_FRAMES=3 D . )
  printf 'nivui {\n    Panel(right, fixed size 90).show {\n        let b = Button()\n    }\n}\n' > $T/pk2/src/more.niv
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] show in two files = stop ($((SECONDS-T0))s)" >&3
  echo "== show in more.niv AND ui.niv"; ( cd $T/pk2 && D . )
  rm -f $T/pk2/src/more.niv
  printf 'window {\n    size 500 400\n}\nnivui {\n    Panel(top, fixed size 40)\n}\n' > $T/pk2/src/main.niv
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] main.niv panels after a show in ui.niv = stop ($((SECONDS-T0))s)" >&3
  echo "== nivui in main.niv after the show of ui.niv"; ( cd $T/pk2 && D . )
  rm -rf $T/bp; mkdir -p $T/bp/src
  printf 'name = "bp"\n' > $T/bp/pack.kind
  printf 'window {\n    size 500 400\n}\nnivui {\n    let n = 0\n    Panel(left, fixed size 100, color "336699").show {\n        n += 1\n        let a = Button(size (40, 20), text(Text("go"), bold high))\n        if a.clicked { print("clicked") }\n    }\n    Panel(center)\n}\n' > $T/bp/src/main.niv
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] build and run ($((SECONDS-T0))s)" >&3
  echo "== build, then run (click button 1)"
  ( cd $T/bp && "$N" build . -o $T/bprog 2>&1 | sed 's/in [0-9.]*s//' ; NV_WIN_DUMP=1 NV_WIN_CLICK=1 $T/bprog 2>&1; echo "exit $?" )
  echo "######## Panel / OutPanel (CamelCase) and  hover(stroke color ..)"
  one "the old lowercase panel is an error" 'window { }
nivui {
    panel(left, fixed size 100)
}'
  one "the old lowercase outpanel is an error" 'window { }
nivui {
    outpanel(left, fixed size 100)
}'
  one "OutPanel is read but not decided" 'window { }
nivui {
    OutPanel(left, fixed size 100)
}'
  one "hover(stroke color ..) in a Button" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        Button(size (40), stroke 2, stroke color invert, hover(stroke color default, opacity 40))
        Button(size (40), stroke 1, hover(stroke color light("FF0000") dark("00FF00")))
    }
}'
  one "hover(stroke) alone is an error" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        Button(size (40), hover(stroke 2))
    }
}'
  one "SButton has no hover stroke color" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        SButton(size (40), hover(stroke color invert))
    }
}'
  echo "######## OutPanel(.., open ..): a panel outside the content - open: the window is that much bigger"
  one "OutPanel left, open (the window gets 200 wider, the content keeps 800)" 'window { }
nivui {
    let menu = true
    OutPanel(left, fixed size 200, open menu).show {
        let _a = Button(size (40, 20))
    }
    Panel(center).show {
        let _b = Button(size (30, 30))
    }
}'
  one "OutPanel left, closed (no room taken)" 'window { }
nivui {
    let menu = false
    OutPanel(left, fixed size 200, open menu).show {
        let _a = Button(size (40, 20))
    }
    Panel(center).show {
        let _b = Button(size (30, 30))
    }
}'
  one "OutPanel without open is always open (right)" 'window { }
nivui {
    OutPanel(right, fixed size 150).show {
        let _a = Button(size (40, 20))
    }
    Panel(center).show {
        let _b = Button(size (30, 30))
    }
}'
  one "OutPanel top and bottom, both open" 'window { }
nivui {
    OutPanel(top, fixed size 50).show { let _a = Button(size (40, 20)) }
    OutPanel(bottom, fixed size 30).show { let _c = Button(size (40, 20)) }
    Panel(center).show { let _b = Button(size (30, 30)) }
}'
  ev "a button opens the OutPanel (click on frame 1, frame 2 sees it)" "NV_WIN_CLICK=1 NV_WIN_FRAMES=3" 'window { }
nivui {
    let menu = false
    Panel(center).show {
        let t = Button(size (30, 30))
        if t.clicked { menu = not menu }
    }
    OutPanel(left, fixed size 200, open menu).show {
        let _a = Button(size (40, 20))
    }
}'
  one "open on a Panel is an error" 'window { }
nivui {
    Panel(left, fixed size 100, open true).show { let _a = Button() }
}'
  one "OutPanel open without .show is an error" 'window { }
nivui {
    OutPanel(left, fixed size 100, open true)
}'
  one "OutPanel open without a value is an error" 'window { }
nivui {
    OutPanel(left, fixed size 100, open).show { let _a = Button() }
}'
  one "OutPanel open written twice is an error" 'window { }
nivui {
    OutPanel(left, fixed size 100, open true, open false).show { let _a = Button() }
}'
  one "OutPanel center is an error" 'window { }
nivui {
    OutPanel(center).show { let _a = Button() }
}'
  echo "######## Panel(.., visible x): true = shown, false = gone (BOARD cn); read again on every frame"
  one "visible true: the panel is there" 'window { }
nivui {
    Panel(left, fixed size 120, visible true).show { let _a = Button(size (30)) }
    Panel(center).show { let _b = Button(size (30)) }
}'
  one "visible false: no room, nothing drawn, no buttons, center takes all" 'window { }
nivui {
    Panel(left, fixed size 120, color "336699", visible false).show { let _a = Button(size (30)) }
    Panel(center).show { let _b = Button(size (30)) }
}'
  ev "visible: a click changes it (click in frame 2, panel gone in frame 3)" "NV_WIN_CLICK=1 NV_WIN_FRAMES=3" 'window { }
nivui {
    let open sidebar = true
    Panel(left, fixed size 120, visible open sidebar).show { }
    Panel(center).show {
        let toggle = Button(size (30))
        if toggle.clicked { open sidebar = not open sidebar }
    }
}'
  ev "visible: the same click, only 2 frames (the panel is still there)" "NV_WIN_CLICK=1 NV_WIN_FRAMES=2" 'window { }
nivui {
    let open sidebar = true
    Panel(left, fixed size 120, visible open sidebar).show { }
    Panel(center).show {
        let toggle = Button(size (30))
        if toggle.clicked { open sidebar = not open sidebar }
    }
}'
  ev "visible: gone and back (4 frames, clicked in frame 2 only: stays gone)" "NV_WIN_CLICK=1 NV_WIN_FRAMES=4" 'window { }
nivui {
    let shown = true
    Panel(left, fixed size 120, visible shown).show { }
    Panel(center).show {
        let toggle = Button(size (30))
        if toggle.clicked { shown = not shown }
    }
}'
  ev "visible: a range panel keeps its dragged size when it is gone and back (drag +50 in frame 1, hidden in frame 2, shown in 3)" "NV_WIN_FRAMES=3 NV_PNL_DRAG_F1=1:+50,0" 'window { }
nivui {
    let n = 1
    Panel(left, range (100, 300), visible n != 2).show { n += 1 }
    Panel(center).show { }
}'
  ev "visible: the same, looked at while it is gone (size kept)" "NV_WIN_FRAMES=2 NV_PNL_DRAG_F1=1:+50,0" 'window { }
nivui {
    let n = 1
    Panel(left, range (100, 300), visible n != 2).show { n += 1 }
    Panel(center).show { }
}'
  one "visible: a calculation" 'window { }
nivui {
    let wide = 3
    let ok = true
    Panel(left, fixed size 100, visible ok and wide > 2).show { let _a = Button(size (20)) }
    Panel(right, fixed size 60, visible not ok).show { let _b = Button(size (20)) }
}'
  one "visible: on one line, and with other words after it" 'window { }
nivui {
    let a = false
    Panel(left, visible a, fixed size 100, color "FF0000", frame(true)).show { let _a = Button(size (20)) }
}'
  one "visible: a hidden panel before a claim panel takes no room" 'window { }
nivui {
    Panel(left, fixed size 100, visible false).show { }
    Panel(left, fixed size 50).show { let _a = Button(size (20)) }
    Panel(center).show { }
}'
  one "visible: Layout inside a hidden panel makes nothing" 'window { }
nivui {
    Panel(left, fixed size 100, visible false).show {
        Layout(left to right, gap 4).show {
            let _a = Button(size (20))
            let _b = Button(size (20))
        }
    }
}'
  one "visible: OutPanel hidden does not make the window bigger" 'window { }
nivui {
    Panel(center).show { }
    OutPanel(left, fixed size 200, open true, visible false).show { let _a = Button(size (40, 20)) }
}'
  one "visible: OutPanel shown makes it bigger (the same with true)" 'window { }
nivui {
    Panel(center).show { }
    OutPanel(left, fixed size 200, open true, visible true).show { let _a = Button(size (40, 20)) }
}'
  one "visible without .show is an error" 'window { }
nivui {
    let a = true
    Panel(left, fixed size 100, visible a)
}'
  one "visible without a value is an error" 'window { }
nivui {
    Panel(left, fixed size 100, visible).show { }
}'
  one "visible written twice is an error" 'window { }
nivui {
    let a = true
    Panel(left, fixed size 100, visible a, visible a).show { }
}'
  echo "######## if x { Panel(..) } = Panel(.., visible x)  (BOARD cn / co): Karan's own code"
  ev "co: Karan's test: struct NivStudio => self, if self.open_sidebar { Panel }, a click flips it (3 frames: gone)" "NV_WIN_CLICK=1 NV_WIN_FRAMES=3" 'struct NivStudio => self {
    open_sidebar: Bool is true
}
window { }
nivui {
    fn sbtn(name: String) -> UiBtn {
        SButton(size (30, 30), radius 15)
    }
    Panel(top, fixed size 40).show {
        if sbtn("Sidebar").clicked { self.open_sidebar = !self.open_sidebar }
    }
    if self.open_sidebar {
        Panel(left, color default, opacity 40, range (200, 280), stroke right 0.4).show { }
    }
    Panel(center).show { }
}'
  ev "co: the same, not clicked (2 frames): the left panel is there" "NV_WIN_FRAMES=2" 'struct NivStudio => self {
    open_sidebar: Bool is true
}
window { }
nivui {
    fn sbtn(name: String) -> UiBtn {
        SButton(size (30, 30), radius 15)
    }
    Panel(top, fixed size 40).show {
        if sbtn("Sidebar").clicked { self.open_sidebar = !self.open_sidebar }
    }
    if self.open_sidebar {
        Panel(left, color default, opacity 40, range (200, 280), stroke right 0.4).show { }
    }
    Panel(center).show { }
}'
  ev "co: the same with a let variable of nivui" "NV_WIN_CLICK=1 NV_WIN_FRAMES=3" 'window { }
nivui {
    let open sidebar = true
    Panel(top, fixed size 40).show {
        let t = SButton(size (30, 30))
        if t.clicked { open sidebar = !open sidebar }
    }
    if open sidebar {
        Panel(left, range (200, 280)).show { }
    }
    Panel(center).show { }
}'
  ev "co: the if and visible together (visible x inside the if: both must be true)" "NV_WIN_FRAMES=2" 'window { }
nivui {
    let a = true
    let b = false
    if a {
        Panel(left, fixed size 100, visible b).show { }
        Panel(right, fixed size 60, visible not b).show { }
    }
    Panel(center).show { }
}'
  ev "co: a range panel in an if keeps its dragged size (drag +50 in frame 1, gone in frame 2, back in frame 3)" "NV_WIN_FRAMES=3 NV_PNL_DRAG_F1=2:+50,0" 'window { }
nivui {
    let n = 1
    Panel(top, fixed size 10).show { n += 1 }
    if n != 3 {
        Panel(left, range (100, 300)).show { }
    }
    Panel(center).show { }
}'
  one "co: if / elif / else, the branch that is true shows (mode 2: a left and a right panel)" 'window { }
nivui {
    let mode = 2
    if mode == 1 {
        Panel(left, fixed size 100)
    } elif mode == 2 {
        Panel(left, fixed size 150)
        Panel(right, fixed size 60)
    } else {
        Panel(left, fixed size 200)
    }
    Panel(center)
}'
  one "co: the else branch (mode 7)" 'window { }
nivui {
    let mode = 7
    if mode == 1 {
        Panel(left, fixed size 100)
    } elif mode == 2 {
        Panel(left, fixed size 150)
    } else {
        Panel(left, fixed size 200)
    }
}'
  one "co: else if, on one line" 'window { }
nivui {
    let m = 0
    if m == 1 { Panel(left, fixed size 10) } else if m == 0 { Panel(left, fixed size 20) }
}'
  one "co: if inside an if, and the inner Panel has its own visible" 'window { }
nivui {
    let a = true
    let b = false
    let c = true
    if a {
        if b {
            Panel(left, fixed size 100).show { }
        } else {
            Panel(left, fixed size 110, visible c).show { }
        }
    }
}'
  one "co: if is_dark / else (system light)" 'window { }
nivui {
    if is_dark {
        Panel(left, fixed size 10)
    } else {
        Panel(left, fixed size 20)
    }
}'
  ev "co: if is_dark / else (system dark)" "NV_WIN_DARK=1" 'window { }
nivui {
    if is_dark {
        Panel(left, fixed size 10)
    } else {
        Panel(left, fixed size 20)
    }
}'
  one "co: an if without a Panel is an ordinary if" 'window { }
nivui {
    let a = true
    if a { print("hello") }
    Panel(left, fixed size 10)
}'
  one "co: an if that holds a Panel and something else is an error" 'window { }
nivui {
    let a = true
    if a {
        let x = 1
        Panel(left, fixed size 10)
    }
}'
  one "Panel inside a loop is an error: use visible" 'window { }
nivui {
    for i in 0..2 {
        Panel(left, fixed size 100)
    }
}'
  one "Panel inside a fn of nivui is an error: use visible" 'window { }
nivui {
    fn side bar() {
        Panel(left, fixed size 100)
    }
    side bar()
}'
  echo "######## (cq) Panel inside a Panel, (cr) Layout inside a Layout: a show { } inside a show { }"
  one "cq: Karan's test: bottom inside center, left beside it (bottom is under center only, the rest of center is above it)" 'window { }
nivui {
    Panel(left, color default, range (200, 280)).show { }
    Panel(center, color default).show {
        Panel(bottom, color default, range (120, 600), stroke top 0.4).show { }
    }
}'
  one "cq: a Panel inside a Panel without .show (made once, no widgets)" 'window { }
nivui {
    Panel(center).show {
        Panel(top, fixed size 50)
    }
}'
  one "cq: buttons of the outer and the inner panels, the inner one comes back to the outer after its show" 'window { }
nivui {
    let n = 0
    Panel(left, fixed size 100).show {
        let b0 = Button(size (30))
    }
    Panel(center).show {
        let b1 = Button(size (20))
        Panel(top, fixed size 50).show {
            let b2 = Button(size (21))
        }
        Panel(bottom, range (100, 300)).show {
            let b3 = Button(size (22))
            Panel(right, fixed size 60).show {
                let b4 = Button(size (23))
            }
        }
        let b5 = Button(size (24))
        n += 1
        print("frame {n}")
    }
}'
  ev "cq: the inner panels are made once (4 frames: the frame count prints 4 times, not more panels)" "NV_WIN_FRAMES=4" 'window { }
nivui {
    let n = 0
    Panel(center).show {
        Panel(bottom, fixed size 80).show {
            n += 1
            print("inner {n}")
        }
    }
}'
  one "cq: three levels, every one in what the one before left over" 'window { }
nivui {
    Panel(top, fixed size 40).show { }
    Panel(center).show {
        Panel(left, fixed size 120).show {
            Panel(bottom, fixed size 30).show {
                Panel(center).show { }
            }
        }
        Panel(center).show { }
    }
}'
  one "cq: two inner panels in one outer panel (top and bottom), then the rest" 'window { }
nivui {
    Panel(center, padding left 10 top 10).show {
        Panel(top, fixed size 50).show { }
        Panel(bottom, fixed size 70, padding top 4).show { }
        Panel(center).show { }
    }
}'
  one "cq: range, stroke, radius and free of an inner panel work as for any panel" 'window { }
nivui {
    Panel(center).show {
        Panel(right, range (100, 300), stroke left 1, radius tl 8 bl 8).show { }
        Panel(top, fixed size 40, free).show { }
    }
}'
  ev "cq: dragging the edge of an inner range panel (inner panel 3 of 3, the grab strip is on its top edge)" "NV_PNL_DRAG=3:0,-40" 'window { }
nivui {
    Panel(left, fixed size 100).show { }
    Panel(center).show {
        Panel(bottom, range (100, 300)).show { }
    }
}'
  ev "cq: visible false on the inner panel: it takes no room, its buttons are not made" "NV_WIN_FRAMES=2" 'window { }
nivui {
    Panel(center).show {
        Panel(bottom, fixed size 100, visible false).show {
            let hidden = Button(size (22))
        }
        let shown = Button(size (24))
    }
}'
  ev "cq: visible false on the OUTER panel hides the inner one too (and the inner one keeps its own size)" "NV_PNL_DRAG=2:0,-30" 'window { }
nivui {
    Panel(left, range (100, 200), visible false).show {
        Panel(bottom, range (50, 150)).show {
            let hidden = Button(size (22))
        }
    }
    Panel(center).show { }
}'
  ev "cq: click toggles the inner panel (button 1 is clicked in frame 2: the inner panel comes and goes)" "NV_WIN_CLICK=1 NV_WIN_FRAMES=3" 'window { }
nivui {
    let open_it = true
    Panel(center).show {
        let toggle = Button(size (30))
        if toggle.clicked { open_it = !open_it }
        Panel(bottom, fixed size 90, visible open_it).show { }
    }
}'
  ev "cq: if around an inner Panel = visible, like at the top level (co): on is false, so the panel is not there" "NV_WIN_FRAMES=1" 'window { }
nivui {
    let on = false
    Panel(center).show {
        if on {
            Panel(bottom, fixed size 90).show { }
        }
    }
}'
  one "cq: a Panel inside a Layout inside a show is an error" 'window { }
nivui {
    Panel(center).show {
        Layout().show {
            Panel(bottom, fixed size 90).show { }
        }
    }
}'
  one "cq: an OutPanel inside a panel: Karan will say" 'window { }
nivui {
    Panel(center).show {
        OutPanel(right, fixed size 90, open true).show { }
    }
}'
  one "cq: a Panel and its show on one line inside a Panel" 'window { }
nivui {
    Panel(center).show { Panel(bottom, fixed size 90).show { } }
}'
  one "cq: Panel in a loop of nivui is still an error: use visible" 'window { }
nivui {
    for i in 0..2 {
        Panel(left, fixed size 100)
    }
}'
  one "cr: Layout(center) inside a Layout: the inner one is centred in the room of the outer" 'window { }
nivui {
    Panel(center).show {
        Layout().show {
            Layout(center).show {
                let a = Button(size (40))
                let b = Button(size (40))
            }
        }
    }
}'
  one "cr: the outer Layout is a room; left / top N cut the room, right / bottom N are from the far sides" 'window { }
nivui {
    Panel(center).show {
        Layout(left 100, top 50).show {
            Layout(right 10, bottom 20).show {
                let c = Button(size (30))
            }
            Layout(left 5, top 5).show {
                let d = Button(size (10))
            }
        }
    }
}'
  one "cr: three Layouts deep, and gap / direction of the inner one" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Layout(left 20).show {
            Layout(top 20).show {
                Layout(left to right, gap 6, center x).show {
                    let a = Button(size (30))
                    let b = Button(size (30))
                }
            }
        }
    }
}'
  one "cr: Layouts inside a Layout inside a Panel inside a Panel" 'window { }
nivui {
    Panel(left, fixed size 100).show { }
    Panel(center).show {
        Panel(bottom, fixed size 200).show {
            Layout().show {
                Layout(center).show {
                    let a = Button(size (40))
                }
            }
        }
    }
}'
  one "cr: a GroupButtons holding a Layout (the capsule is the room)" 'window { }
nivui {
    Panel(center).show {
        GroupButtons(left 10, top 10).show {
            Layout(center).show {
                let a = Button(size (40))
            }
        }
    }
}'
  one "cr: a Layout that holds a Button and then a Layout: Karan will say" 'window { }
nivui {
    Panel(center).show {
        Layout().show {
            let a = Button(size (40))
            Layout(center).show {
                let b = Button(size (40))
            }
        }
    }
}'
  one "cr: a Layout that holds a Layout and then a Button: Karan will say" 'window { }
nivui {
    Panel(center).show {
        Layout().show {
            Layout(center).show {
                let b = Button(size (40))
            }
            let a = Button(size (40))
        }
    }
}'
  ev "cr: a Layout inside a Layout in a panel that is not visible makes nothing" "NV_WIN_FRAMES=2" 'window { }
nivui {
    Panel(center, visible false).show {
        Layout().show {
            Layout(center).show {
                let b = Button(size (40))
            }
        }
    }
}'

  echo "######## B3 pass 4 (27 Nov): cp / cu  blocks take their room, the next one starts after them"
  one "cp: Layout(left 80) with a SButton, then SGroup without left: right after the sidebar button" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        Layout(left 80).show { SButton(size 30) }
        SGroup(top 6).show { SButton(size 30) SButton(size 30) }
    }
}'
  one "cp: Layout(left 80), then SGroup(left 8): 8 px after the sidebar button" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        Layout(left 80).show { SButton(size 30) }
        SGroup(left 8, top 6).show { SButton(size 30) SButton(size 30) }
    }
}'
  one "cp: Karan's test: two GroupButtons in a top panel do not lie over each other" 'window { }
nivui {
    Panel(top, color default, fixed size 60, padding 4, radius 18).show {
        GroupButtons(left 74, top 6, gap 6, color invert, stroke 0.4).show { Button(size 30) Button(size 30) }
        GroupButtons(top 6, gap 6, color invert, stroke 0.4).show { Button(size 30) Button(size 30) }
    }
    Panel(center, color default).show { }
}'
  one "cp: three groups in a row, the middle one has left 20 (20 px after the first)" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        GroupButtons().show { Button(size 30) }
        GroupButtons(left 20).show { Button(size 30) Button(size 30) }
        GroupButtons().show { Button(size 30) }
    }
}'
  one "cp: a row, then a column (Layout default): the column is under the row" 'window { }
nivui {
    Panel(left, fixed size 200).show {
        Layout(left to right, gap 4).show { Button(size 30) Button(size 50) }
        Layout(gap 4).show { Button(size 20) Button(size 20) }
    }
}'
  one "cp: a column, then a row: the row is right of the column" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Layout(gap 4).show { Button(size 20) Button(size 40) }
        Layout(left to right, gap 4, top 10).show { Button(size 30) Button(size 30) }
    }
}'
  one "cp: plain Buttons after a row Layout go under it (and one under the other)" 'window { }
nivui {
    Panel(left, fixed size 200).show {
        Layout(left to right).show { Button(size 30) Button(size 30) }
        Button(size 25)
        Button(size 35)
    }
}'
  one "cp: a plain Button, then a row: the row is right of the button" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 30)
        GroupButtons().show { Button(size 30) }
    }
}'
  one "cp: right N sits at the far end, the next block starts at the panel's left" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        GroupButtons(right 10).show { Button(size 30) Button(size 30) }
        GroupButtons().show { Button(size 30) }
    }
}'
  one "cp: center is the middle of the room that is free (after a block with left 100)" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        Layout(left 100, left to right).show { Button(size 30) }
        Layout(center, left to right).show { Button(size 30) }
    }
}'
  one "cp: bottom N in a column: the next column block starts above it" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        Layout(bottom 10).show { Button(size 30) }
        Layout().show { Button(size 20) }
    }
}'
  one "cp: two panels: each panel has its own flow" 'window { }
nivui {
    Panel(left, fixed size 120).show {
        GroupButtons().show { Button(size 30) }
        GroupButtons(left 5).show { Button(size 30) }
    }
    Panel(center).show {
        GroupButtons().show { Button(size 30) }
    }
}'
  one "cp: top h of a row is from the panel's edge (not after the block before)" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        GroupButtons(top 10).show { Button(size 30) }
        GroupButtons(top 25).show { Button(size 30) }
    }
}'
  one "cp: a Layout inside a Layout still sits in the room of its parent" 'window { }
nivui {
    Panel(center).show {
        Layout().show {
            Layout(left 10, top 10).show { Button(size 30) }
            Layout(center).show { Button(size 30) }
        }
    }
}'
  one "cu: GroupButtons and SGroup without a direction are rows; top to bottom makes a column" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        GroupButtons().show { Button(size 20) Button(size 20) Button(size 20) }
        SGroup(top to bottom).show { SButton(size 20) SButton(size 20) }
        GroupButtons(left to right, left 10).show { Button(size 20) Button(size 20) }
    }
}'
  one "cu: a plain Layout keeps its own default (top to bottom)" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Layout().show { Button(size 20) Button(size 20) }
    }
}'
  echo "######## B3 pass 4: cw  many image(..) and text(..) in one Button"
  one "cw: Karan's Button: two icons (left 10, right 10) and a centered text" 'const Laptop = "icons/laptop.svg"
const Plus = "icons/plus.svg"
window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size (220, 30), image(Image(Laptop, size 16), left 10), image(Image(Plus, size 16), right 10), text(Text("Open project"), center))
    }
}'
  one "cw: each image has its own size, colour, light / dark pair and place" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size (200, 40),
            image(Image(light("a.svg") dark("b.svg"), size (16, 18), color invert), left 8),
            image(Image("c.svg", size 20, color default), right 8, top 4),
            image(Image(dark("d.svg"), size (12)), center x, bottom 3))
    }
}'
  one "cw: two texts (left 10, right 10), each with its own size, colour, bold" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size (240, 30), text(Text("Open"), left 10, size 12, bold high), text(Text("Cmd O"), right 10, color invert, size 10))
    }
}'
  one "cw: images and texts mixed in any order, then hover(pop) pops all of them" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size (200, 30), text(Text("A"), left 30), image(Image("a.svg", size 16), left 8), hover(pop 2 px), text(Text("B"), right 8), image(Image("b.svg", size 16), center y, right 30))
    }
}'
  one "cw: two images at the same place are allowed (one over the other)" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, image(Image("a.svg", size 20)), image(Image("b.svg", size 10)))
    }
}'
  one "cw: one text and one image still print as before (image: / text: without numbers)" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size (100, 30), image(Image("a.svg", size 16), left 6), text(Text("Go"), center))
    }
}'
  one "cw: SButton with many images and a text" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        SButton(size (180, 30), image(Image("a.svg", size 14), left 8), image(Image("b.svg", size 14), right 8), text(Text("Share"), center))
    }
}'
  one "cw: nine images: at most eight" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, image(Image("a.svg")), image(Image("a.svg")), image(Image("a.svg")), image(Image("a.svg")), image(Image("a.svg")), image(Image("a.svg")), image(Image("a.svg")), image(Image("a.svg")), image(Image("a.svg")))
    }
}'
  one "cw: nine texts: at most eight" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, text(Text("1")), text(Text("2")), text(Text("3")), text(Text("4")), text(Text("5")), text(Text("6")), text(Text("7")), text(Text("8")), text(Text("9")))
    }
}'
  one "cw: a place written twice along the same way inside ONE image is still an error" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, image(Image("a.svg"), left 5, right 5))
    }
}'
  one "cw: another word written twice in a Button is still an error (size)" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, size 50, image(Image("a.svg")), image(Image("b.svg")))
    }
}'
  one "cw: a Text widget next to a Button with two texts" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Text("Title", size 14)
        Button(size (100, 30), text(Text("a"), left 4), text(Text("b"), right 4))
    }
}'
  echo "######## B3 pass 4: cm  SButton / SGroup color = the tint of the glass, opacity = the tint's opacity"
  one "cm: SButton color as hex, rgba, light / dark, default, invert; opacity" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        SButton(size 40, color "#2060FF")
        SButton(size 40, color rgba(255, 0, 0, 50))
        SButton(size 40, color light("FF0000") dark("00FF00"))
        SButton(size 40, color default)
        SButton(size 40, color invert, opacity 40)
        SButton(size 40, opacity 70)
    }
}'
  one "cm: SButton hover(color ..) is the tint while hovered; hover opacity / blur / stroke still not for SButton" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        SButton(size 40, color "#2060FF", hover(pop 1.2, color "#FF2060"))
    }
}'
  one "cm: SButton hover opacity is still an error" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        SButton(size 40, hover(opacity 50))
    }
}'
  one "cm: SButton blur is still an error" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        SButton(size 40, blur 30)
    }
}'
  one "cm: SButton stroke is still an error" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        SButton(size 40, stroke 1)
    }
}'
  one "cm: SGroup color and opacity are the tint" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        SGroup(color "#2060FF", opacity 60).show { SButton(size 30) SButton(size 30) }
        SGroup(color light("FF0000") dark("00FF00")).show { SButton(size 30) }
    }
}'
  one "cm: SGroup blur is still an error" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        SGroup(blur 40).show { SButton(size 30) }
    }
}'
  one "cm: SGroup stroke color is still an error" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        SGroup(stroke color "FF0000").show { SButton(size 30) }
    }
}'
  one "cm: a wrong colour for the tint is told" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        SButton(size 40, color 12)
    }
}'
  echo "######## B3 pass 4: cs  a button inside a group has no glass of its own"
  one "cs: SButtons inside an SGroup and a GroupButtons say it" 'window { }
nivui {
    Panel(top, fixed size 60).show {
        SGroup().show { SButton(size 30) SButton(size 30) }
        GroupButtons().show { SButton(size 30) Button(size 30) }
        SButton(size 30)
    }
}'
  echo "######## B3 pass 4: cl  stroke color of each side"
  one "cl: stroke color per side: top bottom red, left right green" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, stroke top 1 bottom 1 left 2 right 2, stroke color top "FF0000" bottom "FF0000" left "00FF00" right "00FF00")
    }
}'
  one "cl: one side colour only (the others use stroke color of all, or the default)" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, stroke 1, stroke color top "FF0000")
        Button(size 40, stroke 1, stroke color "0000FF")
    }
}'
  one "cl: a side colour in light / dark and rgba" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, stroke 1, stroke color top light("FF0000") dark("00FF00") left rgba(0, 0, 255, 50) bottom default right invert)
    }
}'
  one "cl: a side written twice is an error" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, stroke 1, stroke color top "FF0000" top "00FF00")
    }
}'
  one "cl: a side without a colour is an error" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, stroke 1, stroke color top left "00FF00")
    }
}'
  one "cl: stroke color per side written twice (also with the plain stroke color) is an error" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size 40, stroke 1, stroke color "0000FF", stroke color top "FF0000")
    }
}'
  one "cl: per-corner radius and per-side stroke in one Button (the dump has all of it)" 'window { }
nivui {
    Panel(left, fixed size 300).show {
        Button(size (80, 40), radius tl 20 tr 4 bl 4 br 20, stroke top 1 left 2 bottom 3 right 4, stroke color top "FF0000" right "0000FF")
    }
}'
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/show_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/show_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
