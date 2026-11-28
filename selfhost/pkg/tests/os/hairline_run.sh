#!/bin/bash
# S39 + S40: the stroke of a Rect / Circle / Ellipse / Triangle / Star / Button: hairline widths (0.1 0.2 0.5 .. x100 in the dump), stroke inside | center | outside (and the long way
# stroke align inside), `stroke color default` / `invert` = the text colour (121213 light, FFFFFF dark; NV_WIN_DARK=0/1), wrong words, 0 / negative / huge widths, and the geometry
# numbers (tests/os/stroke_geom_test.c).  usage: bash tests/os/hairline_run.sh   (result: ALL OK or the diff;  WRITE=1 writes hairline_expected.txt;  NIVC=path of nivc)
# NV_WIN_DUMP=1 runs the show { } loop and prints the widgets of the last frame (nvbtn.c nvb_dump): "Rect 1 in panel 1: rect x y w h" and the words that were written.  The drawing
# (Core Graphics paths, nvbtn_mac.m) is looked at by a person: tests/os/gui/hairline_check.niv, rect_check.niv and shapes_check.niv.  NV_WIN_DARK=1 pretends a dark Mac (a shape without color is
# drawn in the text colour: 121213 light, FFFFFF dark).  Same output on Mac and Linux.  One line per case goes to stderr while it runs:  [12/90] title  (38s)
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
TOTAL=$(( $(grep -c '^  P ' "$0") ))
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
  echo "######## hairline widths: x100 in the dump"
  P 'Rect stroke 0.1' 'Rect(size 50, stroke 0.1)'
  P 'Rect stroke 0.2' 'Rect(size 50, stroke 0.2)'
  P 'Rect stroke 0.5' 'Rect(size 50, stroke 0.5)'
  P 'Rect stroke 1' 'Rect(size 50, stroke 1)'
  P 'Rect stroke 2' 'Rect(size 50, stroke 2)'
  P 'Rect stroke 1.234' 'Rect(size 50, stroke 1.234)'
  P 'Rect stroke 0.001' 'Rect(size 50, stroke 0.001)'
  P 'Circle stroke 0.1' 'Circle(size 40, stroke 0.1)'
  P 'Ellipse stroke 0.5' 'Ellipse(size (60, 30), stroke 0.5)'
  P 'Star stroke 0.2' 'Star(size 40, stroke 0.2)'
  P 'Triangle stroke 0.5' 'Triangle(size 40, stroke 0.5)'
  P 'Button stroke 0.1' 'Button(size 40, stroke 0.1)'
  P 'per side hairlines' 'Rect(size 50, stroke top 0.1 bottom 0.5, stroke color top "FF0000" bottom "0000FF")'
  P 'per side same colour, widths differ' 'Rect(size 50, stroke top 0.5 left 2 bottom 1 right 0.1, stroke color "336699")'
  P 'round corners and 0.5' 'Rect(size (120, 40), radius 12, stroke 0.5, stroke color "336699")'
  echo "######## stroke inside | center | outside"
  P 'Rect stroke inside' 'Rect(size 40, stroke 1, stroke inside)'
  P 'Circle stroke inside' 'Circle(size 40, stroke 1, stroke inside)'
  P 'Ellipse stroke inside' 'Ellipse(size (60, 30), stroke 1, stroke inside)'
  P 'Triangle stroke inside' 'Triangle(size 40, stroke 1, stroke inside)'
  P 'Star stroke inside' 'Star(size 40, stroke 1, stroke inside)'
  P 'Button stroke inside' 'Button(size 40, stroke 1, stroke inside)'
  P 'long way: stroke align inside' 'Rect(size 40, stroke 1, stroke align inside)'
  P 'Rect stroke center' 'Rect(size 40, stroke 1, stroke center)'
  P 'Circle stroke center' 'Circle(size 40, stroke 1, stroke center)'
  P 'Ellipse stroke center' 'Ellipse(size (60, 30), stroke 1, stroke center)'
  P 'Triangle stroke center' 'Triangle(size 40, stroke 1, stroke center)'
  P 'Star stroke center' 'Star(size 40, stroke 1, stroke center)'
  P 'Button stroke center' 'Button(size 40, stroke 1, stroke center)'
  P 'long way: stroke align center' 'Rect(size 40, stroke 1, stroke align center)'
  P 'Rect stroke outside' 'Rect(size 40, stroke 1, stroke outside)'
  P 'Circle stroke outside' 'Circle(size 40, stroke 1, stroke outside)'
  P 'Ellipse stroke outside' 'Ellipse(size (60, 30), stroke 1, stroke outside)'
  P 'Triangle stroke outside' 'Triangle(size 40, stroke 1, stroke outside)'
  P 'Star stroke outside' 'Star(size 40, stroke 1, stroke outside)'
  P 'Button stroke outside' 'Button(size 40, stroke 1, stroke outside)'
  P 'long way: stroke align outside' 'Rect(size 40, stroke 1, stroke align outside)'
  P 'align before the width' 'Rect(size 40, stroke outside, stroke 2)'
  P 'align only (no width written)' 'Rect(size 40, stroke center)'
  P 'align with one side width' 'Rect(size 40, stroke top 1, stroke center)'
  P 'align with hover' 'Rect(size 40, stroke 1, stroke outside, hover(pop 1.2))'
  echo "######## stroke align: wrong words"
  P 'wrong: middle' 'Rect(size 50, stroke middle)'
  P 'wrong: insde (a typo)' 'Rect(size 50, stroke insde)'
  P 'wrong: centre' 'Rect(size 50, stroke centre)'
  P 'wrong: two places' 'Rect(size 50, stroke inside outside)'
  P 'wrong: align alone' 'Rect(size 50, stroke align)'
  P 'wrong: align top' 'Rect(size 50, stroke align top)'
  P 'wrong: align a number' 'Rect(size 50, stroke align 3)'
  P 'wrong: written twice' 'Rect(size 50, stroke 1, stroke inside, stroke outside)'
  P 'wrong: a Line has none' 'Line(stroke inside)'
  P 'wrong: SButton has none' 'SButton(size 40, stroke inside)'
  P 'wrong: Ellipse per side + align' 'Ellipse(size 30, stroke top 2, stroke inside)'
  echo "######## widths: 0, negative, huge, text"
  P 'width 0' 'Rect(size 50, stroke 0)'
  P 'width -2' 'Rect(size 50, stroke -2)'
  P 'width 100000' 'Rect(size 50, stroke 100000)'
  P 'width 1000 outside' 'Rect(size 50, stroke 1000, stroke outside)'
  P 'width text' 'Rect(size 50, stroke "a")'
  P 'width 0 on every side' 'Rect(size 50, stroke top 0 left 0 bottom 0 right 0)'
  echo "######## stroke color default / invert = the text colour"
  P 'Rect stroke color default (light run)' 'Rect(size 50, stroke 2, stroke color default)' NV_WIN_DARK=0
  P 'Circle stroke color invert (light run)' 'Circle(size 40, stroke 2, stroke color invert)' NV_WIN_DARK=0
  P 'Star stroke color default (light run)' 'Star(size 40, stroke 1, stroke color default)' NV_WIN_DARK=0
  P 'Button stroke color default (light run)' 'Button(size 40, stroke 1, stroke color default)' NV_WIN_DARK=0
  P 'per side default / invert (light run)' 'Rect(size 50, stroke 1, stroke color top default bottom invert)' NV_WIN_DARK=0
  P 'hover stroke color default (light run)' 'Button(size 40, stroke 1, hover(stroke color default))' NV_WIN_DARK=0
  P 'fill color default stays the panel rule (light run)' 'Rect(size 50, color default, stroke 1, stroke color invert)' NV_WIN_DARK=0
  P 'Rect stroke color default (dark run)' 'Rect(size 50, stroke 2, stroke color default)' NV_WIN_DARK=1
  P 'Circle stroke color invert (dark run)' 'Circle(size 40, stroke 2, stroke color invert)' NV_WIN_DARK=1
  P 'Star stroke color default (dark run)' 'Star(size 40, stroke 1, stroke color default)' NV_WIN_DARK=1
  P 'Button stroke color default (dark run)' 'Button(size 40, stroke 1, stroke color default)' NV_WIN_DARK=1
  P 'per side default / invert (dark run)' 'Rect(size 50, stroke 1, stroke color top default bottom invert)' NV_WIN_DARK=1
  P 'hover stroke color default (dark run)' 'Button(size 40, stroke 1, hover(stroke color default))' NV_WIN_DARK=1
  P 'fill color default stays the panel rule (dark run)' 'Rect(size 50, color default, stroke 1, stroke color invert)' NV_WIN_DARK=1
  P 'a written colour stays' 'Rect(size 50, stroke 2, stroke color "FF0000")'
  P 'light dark pair stays' 'Rect(size 50, stroke 2, stroke color light("FFFFFF") dark("000000"))'
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
# the numbers of the stroke geometry (plain C, the same on every system): built with the clang of this machine
G=$(mktemp -d)
if clang -I"$P/runtime_os" "$HERE/stroke_geom_test.c" -lm -w -o $G/geom 2>$G/err; then
  { echo "######## stroke geometry (stroke_geom_test.c)"; $G/geom; } >> $T/out.txt
else { echo "######## stroke geometry"; echo "the C test did not build:"; head -5 $G/err; } >> $T/out.txt; fi
rm -rf $G
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/hairline_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/hairline_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf $T
