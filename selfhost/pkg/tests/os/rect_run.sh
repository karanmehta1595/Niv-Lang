#!/bin/bash
# B8: nivui { Panel(..).show { Rect(..) Circle(..) Ellipse(..) Line(..) Triangle(..) Star(..) } } and the size of GroupButtons / SGroup.
# usage: bash tests/os/rect_run.sh   (result: ALL OK or the diff;  WRITE=1 writes rect_expected.txt;  NIVC=path of nivc)
# NV_WIN_DUMP=1 runs the show { } loop and prints the widgets of the last frame (nvbtn.c nvb_dump): "Rect 1 in panel 1: rect x y w h" and the words that were written.  The drawing
# (Core Graphics paths, nvbtn_mac.m) is looked at by a person: tests/os/gui/rect_check.niv and shapes_check.niv.  NV_WIN_DARK=1 pretends a dark Mac (a shape without color is
# drawn in the text colour: 121213 light, FFFFFF dark).  Same output on Mac and Linux.  One line per case goes to stderr while it runs:  [12/90] title  (38s)
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
TOTAL=$(( $(grep -c '^  \(one\|ev\|P\) "' "$0") ))
NUM=0; T0=$SECONDS
exec 3>&2
# ev <title> <program text> [VAR=value ..] : a program, run with NV_WIN_DUMP=1 (and the environment)
ev() {
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  local title="$1" text="$2"; shift 2
  echo "== $title${*:+ [$*]}"; printf '%s\n' "$text" > $T/one.niv
  ( cd $T && env NV_WIN_DUMP=1 "$@" "$N" run one.niv 2>&1; echo "exit $?" )
}
one() { ev "$@"; }
# P <title> <words between the ( ) of one widget> [VAR=..] : the widget is written alone in a left panel; only the widgets are shown
P() {
  local title="$1" body="$2"; shift 2
  ev "$title" "$(printf 'window { }\nnivui {\n    Panel(left, fixed size 400).show {\n        %s\n    }\n}' "$body")" "$@" > $T/p.out 2>&1
  awk '/^==/{print;next} /^widgets:|^error|^nivui:/{p=1} p{print}' $T/p.out
}
{
  echo "######## Rect: the plain box"
  P "an empty Rect: 40 x 40, no fill" 'Rect()'
  P "size, color, opacity, radius" 'Rect(size (200, 40), color "FF0000", opacity 50, radius 10)'
  P "size one number is a square" 'Rect(size 60, color "00FF00")'
  P "width and height" 'Rect(width 100, height 20, color default)'
  P "size as a vec2 variable" 'Rect(size vec2(30, 20))'
  P "color default / invert (light run)" 'Rect(size 20, color default)
        Rect(size 20, color invert)'
  P "color default / invert (dark run)" 'Rect(size 20, color default)
        Rect(size 20, color invert)' NV_WIN_DARK=1
  P "color light + dark pair" 'Rect(size 20, color light("FF0000") dark("0000FF"))'
  P "radius per corner" 'Rect(size 50, radius tl 10 br 20)'
  P "stroke all, stroke color" 'Rect(size 50, stroke 2, stroke color "336699")'
  P "stroke per side + stroke color per side" 'Rect(size 50, stroke top 1 bottom 3, stroke color top "FF0000" bottom "0000FF")'
  P "blur 40 (glass)" 'Rect(size (100, 30), blur 40, opacity 30, color default)'
  P "blur without a number (the material)" 'Rect(size (100, 30), blur)'
  P "hover(..) effects" 'Rect(size 40, color default, hover(pop 2 px, color invert, opacity 80))'
  P "a Rect with text(..) is a display box" 'Rect(size (200, 40), color default, radius 8, text(Text("0", size 24), right 8))'
  P "hover_text" 'Rect(size 20, hover_text("a box"))'
  P "angle turns it round its middle" 'Rect(size (60, 20), angle 45, color default)'
  P "a negative angle" 'Rect(size 20, angle -30)'
  echo "######## Rect: where it sits (BOARD cp: it takes its room, the next block starts after it)"
  P "two Rects: one under the other" 'Rect(size (100, 20), color "FF0000")
        Rect(size (100, 30), color "00FF00")'
  P "top 10 left 12" 'Rect(size (100, 20), top 10, left 12)'
  P "right 5 bottom 5 (far end of the panel)" 'Rect(size (100, 20), right 5, bottom 5)'
  P "center" 'Rect(size (100, 20), center)'
  P "center x and top 4" 'Rect(size (100, 20), center x, top 4)'
  P "center y and left 3" 'Rect(size (100, 20), center y, left 3)'
  P "after a Rect: top N counts after the block before" 'Rect(size (100, 20))
        Rect(size (100, 20), top 6, left 8)'
  one "a Rect after a Button and a Layout" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        Button(size (40, 30))
        Layout(left to right, gap 4).show {
            Button(size (20, 20))
            Button(size (20, 20))
        }
        Rect(size (60, 10), left 5)
    }
}'
  one "a Rect inside a Layout is placed by the Layout" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        Layout(left to right, gap 4, left 10, top 10).show {
            Rect(size 20, color "FF0000")
            Button(size 20)
            Rect(size 20, color "0000FF")
        }
    }
}'
  one "a Rect in a GroupButtons" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10).show {
            Button(size 30)
            Rect(size (2, 20), color default, opacity 30)
            Button(size 30)
        }
    }
}'
  one "place words on a Rect inside a Layout = an error" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        Layout(left to right).show {
            Rect(size 20, left 5)
        }
    }
}'
  one "size from a variable and from the room" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        let w = min(available_width - 40, 700)
        Rect(width w, height 12)
        Rect(size (frame_width / 2, 8))
    }
}'
  one "a Rect made in a fn" 'fn bar(c: String) {
    Rect(size (80, 6), color c, radius 3)
}
window { }
nivui {
    Panel(left, fixed size 400).show {
        bar("FF0000")
        bar("00FF00")
    }
}'
  one "a Rect in a Panel that is not shown makes nothing" 'window { }
nivui {
    Panel(left, fixed size 400, visible false).show {
        Rect(size 20)
    }
}'
  echo "######## Rect: the mistakes"
  P "a typo gets a hint" 'Rect(sise 40)'
  P "colour is not color" 'Rect(colour default)'
  P "a word twice" 'Rect(size 20, size 30)'
  P "size without a number is not read as a widget (it could be the program's own Rect(size))" 'Rect(size)'
  P "a Line word on a Rect" 'Rect(thickness 3)'
  P "a Star word on a Rect" 'Rect(points 5)'
  P "two places along one way" 'Rect(left 3, right 4)'
  P "center and top together" 'Rect(center, top 4)'
  P "center with a wrong axis" 'Rect(center z)'
  P "opacity as text" 'Rect(opacity "a")'
  P "image(..) is a Button word that a Rect has too (no file: one message)" 'Rect(size 20, image(Image("nofile.svg")))'
  one "Rect( not closed" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        Rect(size 20
    }
}'
  one "a Rect outside Panel(..).show { }" 'fn make() -> UiBtn {
    Rect(size 10)
}
window { }
nivui {
    let r = make()
}'
  echo "######## Circle"
  P "Circle size N" 'Circle(size 24)'
  P "Circle radius N" 'Circle(radius 12, color "FF0000")'
  P "Circle without color is drawn in the text colour (dark)" 'Circle(size 24)' NV_WIN_DARK=1
  P "Circle with stroke and blur" 'Circle(size 40, stroke 2, stroke color "336699", blur 40, opacity 40)'
  P "Circle stroke per side (it is a round Rect)" 'Circle(size 40, stroke top 1 bottom 4)'
  P "Circle hover and angle and place" 'Circle(size 20, hover(pop 2 px, color invert), angle 30, right 4, top 4)'
  P "Circle size (w, w) is fine" 'Circle(size (30, 30))'
  P "Circle size with two different numbers = an error (use Ellipse)" 'Circle(size (30, 20))'
  P "Circle width is not a word" 'Circle(width 30)'
  P "Circle image is not a word" 'Circle(text("a"))'
  echo "######## Ellipse"
  P "Ellipse size (w, h)" 'Ellipse(size (60, 30), color "00FF00")'
  P "Ellipse width and height" 'Ellipse(width 50, height 20)'
  P "Ellipse stroke one width" 'Ellipse(size (60, 30), stroke 2, stroke color "FF0000")'
  P "Ellipse stroke per side = an error" 'Ellipse(size 30, stroke top 2)'
  P "Ellipse blur is not a word" 'Ellipse(size 30, blur 40)'
  P "Ellipse radius is not a word" 'Ellipse(radius 10)'
  echo "######## Line"
  P "a Line with nothing: 40 long to the right" 'Line()'
  P "from (x, y) to (x, y)" 'Line(from (0, 0) to (40, 20), thickness 3, round ends, color "FF0000")'
  P "from / to going up and left" 'Line(from (40, 20) to (0, 0))'
  P "from / to with variables" 'Line(from (0, 0) to (30 + 10, 5 * 2))'
  P "length and angle 45" 'Line(length 40, angle 45, thickness 2)'
  P "length and angle 180 (to the left)" 'Line(length 30, angle 180)'
  P "length and angle 90 (down)" 'Line(length 30, angle 90, thickness 4)'
  P "an angle alone turns the default 40 long line" 'Line(angle 270)'
  P "a Line place words" 'Line(length 30, left 5, top 5)'
  P "Line with hover / opacity" 'Line(length 30, opacity 50, hover(color invert))'
  P "from without to" 'Line(from (0, 0))'
  P "from needs two numbers in each ( )" 'Line(from (0) to (4, 4))'
  P "from + length is too much" 'Line(from (0, 0) to (4, 4), length 5)'
  P "from + angle is too much" 'Line(from (0, 0) to (4, 4), angle 5)'
  P "to alone" 'Line(to (4, 4))'
  P "a Line has no size" 'Line(size 20)'
  P "a Line has no stroke" 'Line(stroke 2)'
  P "round ends with something after it" 'Line(round ends 3)'
  P "thickness as text" 'Line(thickness "x")'
  echo "######## Triangle"
  P "Triangle size N" 'Triangle(size 30)'
  P "Triangle width and height, angle 90" 'Triangle(width 20, height 30, angle 90, color "FF0000")'
  P "Triangle stroke and hover" 'Triangle(size 30, stroke 1, hover(pop 1.2))'
  P "Triangle radius is not a word" 'Triangle(radius 3)'
  echo "######## Star"
  P "Star defaults: 5 points, inner 40" 'Star()'
  P "Star points 6 inner 50" 'Star(size 32, points 6, inner 50)'
  P "Star points under 3 count as 3" 'Star(points 2)'
  P "Star inner over 100 counts as 100" 'Star(inner 150)'
  P "Star inner 0 (a pointed spike star)" 'Star(size 40, inner 0)'
  P "Star with a calculation" 'Star(size 40, points (3 + 4))'
  P "Star in the dark" 'Star(size 40, angle 18)' NV_WIN_DARK=1
  P "Star points without a number is not read as a widget either" 'Star(points)'
  P "Star from is a Line word" 'Star(from (0, 0) to (1, 1))'
  echo "######## shapes together, in the flow"
  P "all of them in one panel (each after the one before)" 'Rect(size (50, 10))
        Circle(size 10)
        Ellipse(size (30, 10))
        Line(length 20)
        Triangle(size 10)
        Star(size 12)'
  one "shapes in a Layout row" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        Layout(left to right, gap 4, left 10, top 10).show {
            Circle(size 10)
            Triangle(size 10)
            Star(size 10)
            Line(length 10, angle 45)
        }
    }
}'
  one "shapes in a window with two panels" 'window { }
nivui {
    Panel(left, fixed size 100).show {
        Circle(size 10)
    }
    Panel(center).show {
        Star(size 20, center)
    }
}'
  one "a shape in a fn, used in a loop" 'fn dot(c: String) {
    Circle(size 8, color c)
}
window { }
nivui {
    Panel(left, fixed size 400).show {
        for i in 0..3 {
            dot("FF0000")
        }
    }
}'
  ev "a Rect / shape has .clicked / .hovered like a Button (the mouse words are B16, BOARD dn): frame 2 sees what the user did" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        let r = Rect(size 20, hover(pop 2 px))
        let c = Circle(size 20)
        if r.hovered { print("rect hovered") }
        if r.clicked { print("rect clicked") }
        if c.clicked { print("circle clicked") }
    }
}' NV_WIN_CLICK=1,2 NV_WIN_HOVER=1
  echo "######## GroupButtons / SGroup size"
  one "GroupButtons without a size: as before" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10).show {
            Button(size 30)
            Button(size 30)
        }
    }
}'
  one "GroupButtons size (w, h): the buttons sit in the middle" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10, size (200, 44)).show {
            Button(size 30)
            Button(size 30)
        }
    }
}'
  one "GroupButtons size N (a square)" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10, size 120).show {
            Button(size 30)
        }
    }
}'
  one "GroupButtons width N only (height stays what is inside)" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10, width 160).show {
            Button(size 30)
            Button(size 30)
        }
    }
}'
  one "GroupButtons height N only" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10, height 60).show {
            Button(size 30)
            Button(size 30)
        }
    }
}'
  one "GroupButtons width and height" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10, width 160, height 50).show {
            Button(size 30)
        }
    }
}'
  one "a vertical GroupButtons with a size" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(top to bottom, left 10, top 10, size (50, 150)).show {
            Button(size 30)
            Button(size 30)
        }
    }
}'
  one "GroupButtons size right to left: the buttons stay in the middle" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(right to left, left 10, top 10, size (200, 44)).show {
            Button(size 30)
            Button(size 30)
        }
    }
}'
  one "GroupButtons size from variables and the room" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        let w = frame_width - 40
        GroupButtons(left 10, top 10, size (w, 36)).show {
            Button(size 30)
        }
    }
}'
  one "GroupButtons size smaller than what is inside (the buttons come out of it)" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10, size (40, 20)).show {
            Button(size 30)
            Button(size 30)
        }
    }
}'
  one "the next block starts after a sized group" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10, size (200, 44)).show {
            Button(size 30)
        }
        Button(size (40, 40))
        Rect(size (50, 5))
    }
}'
  one "available_width after a sized row" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10, width 150).show {
            Button(size 30)
            Button(size 30)
        }
        let a = available_width
        Rect(width a, height 4)
    }
}'
  one "SGroup size" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        SGroup(left 10, top 10, size (160, 40)).show {
            SButton(size 30)
            SButton(size 30)
        }
    }
}'
  one "GroupButtons size with the other words" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(left 10, top 10, size (200, 44), padding 6, radius 14, selected 2, opacity 40, blur 60).show {
            Button(size 30)
            Button(size 30)
        }
    }
}'
  one "GroupButtons size twice" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(size 10, size 20).show {
            Button(size 30)
        }
    }
}'
  one "GroupButtons size and width together" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(size 100, width 20).show {
            Button(size 30)
        }
    }
}'
  one "GroupButtons width then size together" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(width 20, size 100).show {
            Button(size 30)
        }
    }
}'
  one "GroupButtons size without a number" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(size).show {
            Button(size 30)
        }
    }
}'
  one "GroupButtons size as text" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        GroupButtons(size "big").show {
            Button(size 30)
        }
    }
}'
  one "a Layout has no size (only the groups have)" 'window { }
nivui {
    Panel(left, fixed size 400).show {
        Layout(size 100).show {
            Button(size 30)
        }
    }
}'
  echo "######## a program's own Rect / Circle is left alone"
  one "struct Rect with Rect(w, h)" 'struct Rect {
    w: Int
    h: Int
}
let r = Rect(3, 4)
print("{r.w} {r.h}")'
  one "enum Shape with Circle(..) and Rect(..)" 'enum Shape {
    Circle(r: Float)
    Rect(w: Float, h: Float)
}
fn area(s: Shape) -> Float {
    match s {
        Circle(r) { 3.0 * r * r }
        Rect(w, h) { w * h }
    }
}
print("{area(Shape.Circle(2.0))} {area(Shape.Rect(2.0, 3.0))}")'
  one "fn Star and a local named radius" 'fn Star(n: Int) -> Int {
    n * 2
}
fn Circle(radius: Int) -> Int {
    radius + 1
}
let radius = 5
print("{Star(4)} {Circle(radius)}")'
  one "a program with a window and its own struct Rect" 'struct Rect {
    w: Int
    h: Int
}
window { }
nivui {
    let _r = Rect(3, 4)
    Panel(left, fixed size 100).show {
        Button(size 10)
    }
}'
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/rect_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/rect_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
