#!/bin/bash
# B1: window { ... } of main.niv.  usage: bash tests/os/run.sh   (result: ALL OK or the diff;  WRITE=1 writes expected.txt)
# Everything here runs on any machine WITHOUT opening a window: NV_WIN_DUMP=1 makes the OS layer print the window it was told to open
# (so the whole way main.niv -> nivc -> ui package -> C is checked), and the mistakes are nivc's own messages.
# The real window (Cocoa) cannot be tested by a script: tests/os/gui/ has the programs to run by hand on a Mac (see tests/os/README.md).
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
# real (1x1) pictures for the appicon tests: a.png b.png l.png d.png x.png (so a Mac that does try sips has a real png; NV_WIN_DUMP=1 does not make an .icns anyway)
PNG1X1=iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==
for n in a b l d x; do python3 -c 'import base64,sys; sys.stdout.buffer.write(base64.b64decode(sys.argv[1]))' $PNG1X1 > $T/$n.png; done
exec 3>&2
TOTAL=$(grep -c '^  one "' "$0"); NOW=0; T0=$(date +%s)
D() { NV_WIN_DUMP=1 "$N" run "$@" 2>&1; echo "exit $?"; }
one() { # one <title> <program text>
  NOW=$((NOW+1)); echo "[$NOW/$TOTAL] $1 ($(( $(date +%s) - T0 ))s)" >&3
  echo "== $1"; printf '%s\n' "$2" > $T/one.niv; ( cd $T && D one.niv ); }
{
  one "empty window: all defaults" 'window { }'
  one "every word" 'print("before")
window {
    title "Calc"
    size 800 600
    min size 400 300
    max size 1200, 900
    window buttons top 12 left 14
    opacity 90
    blur 40
    theme "#1C1C1E"
    radius 12
    border 1.5
    border color "#FF0000"
    keep running
}
print("after")'
  one "off words: !title !titlebar !border !window buttons (!titlebar needs drag)" 'window {
    !title
    !titlebar
    drag
    !border
    !window buttons
}'
  one "one button hidden: !minimise_button" 'window {
    !minimise_button
}'
  one "one button hidden: !maximise_button" 'window {
    !maximise_button
}'
  one "one button hidden: !close_button" 'window {
    !close_button
}'
  one "one button disappears: !maximise_button_disappear" 'window {
    !maximise_button_disappear
}'
  one "greyed and disappearing together" 'window {
    !minimise_button
    !close_button_disappear
}'
  one "two buttons hidden (the one not written stays)" 'window {
    !close_button
    !minimise_button
}'
  one "all three hidden one by one" 'window {
    !minimise_button
    !maximise_button
    !close_button
}'
  one "hidden button together with window buttons top N left N" 'window {
    window buttons top 12 left 14
    !maximise_button
}'
  one "!window buttons hides all (single hides add nothing)" 'window {
    !window buttons
    !close_button
}'
  one "window buttons written after a hidden button" 'window {
    !close_button
    window buttons left 20
}'
  one "button mistake: !maxmise_button (did you mean)" 'window {
    !maxmise_button
}'
  one "American spelling: !minimize_button" 'window {
    !minimize_button
}'
  one "American spelling: !maximize_button" 'window {
    !maximize_button
}'
  one "American spelling: !minimize_button_disappear" 'window {
    !minimize_button_disappear
}'
  one "American spelling: !maximize_button_disappear" 'window {
    !maximize_button_disappear
}'
  one "American and British spelling mixed (all three hidden)" 'window {
    !minimize_button
    !maximise_button
    !close_button
}'
  one "American spelling with window buttons top N left N" 'window {
    window buttons top 12 left 14
    !maximize_button_disappear
}'
  one "button mistake: !minimize_button and !minimise_button (same word twice)" 'window {
    !minimize_button
    !minimise_button
}'
  one "button mistake: !minimize_button 5 (something after it)" 'window {
    !minimize_button 5
}'
  one "button mistake: minimize_button without ! (typed spelling is shown)" 'window {
    minimize_button
}'
  one "button mistake: !minimzie_button (did you mean, American)" 'window {
    !minimzie_button
}'
  one "button mistake: !maximze_buton (did you mean)" 'window {
    !maximze_buton
}'
  one "button mistake: !closebutton" 'window {
    !closebutton
}'
  one "button mistake: !close_buton" 'window {
    !close_buton
}'
  one "button mistake: no ! in front" 'window {
    close_button
}'
  one "button mistake: misspelt and no !" 'window {
    maxmise_button
}'
  one "button mistake: something after it" 'window {
    !close_button 5
}'
  one "button mistake: written twice" 'window {
    !close_button
    !close_button
}'
  one "button mistake: !xyz (help line lists the three)" 'window {
    !xyz
}'
  one "opacity without a number = 80, blur without a number = the material blur" 'window {
    opacity
    blur
}'
  one "blur (material) alone: opacity 80 by default" 'window {
    blur
}'
  one "blur N (gaussian) alone: opacity 80 by default" 'window {
    blur 40
}'
  one "blur 0 is still the gaussian form (radius 0), opacity 80" 'window {
    blur 0
}'
  one "opacity 20 with each form of blur (the two are separate)" 'window {
    opacity 20
    blur
}'
  one "opacity 20 with blur 10" 'window {
    blur 10
    opacity 20
}'
  one "blur from a u8 variable (100), opacity a float" 'let n: u8 = 100
window {
    blur n
    opacity 5.5
}'
  one "blur over 100 counts as 100" 'window {
    blur 250
}'
  one "blur written twice is an error (like the other words)" 'window {
    blur 40
    blur
}'
  one "blur with text" 'window {
    blur "a lot"
}'
  one "over 100 counts as 100, under 0 as 0, floats ok" 'window {
    opacity 250
    blur 60.5
    size 100.5 50
    radius -3
}'
  one "blur and opacity from variables of other number types" 'let b: u8 = 40
let o: f32 = 12.5
window {
    blur b
    opacity o
}'
  one "a vec2 variable for size" 'let sz = vec2(120, 400)
let top = 30
window {
    size sz
    min size (top + 10) 20
    window buttons top top
}'
  one "radius with 4 numbers" 'window {
    radius 1 2 3 4
}'
  one "appicon: one picture for both themes" 'window {
    appicon("a.png")
}'
  one "appicon: light and dark in a let, then used (Karan's example)" 'window {
    let appicon = appicon(light("a.png"), dark("b.png"))
    appicon(appicon)
}'
  one "appicon: dark first, inline" 'window {
    appicon(dark("d.png"), light("l.png"))
}'
  one "appicon: only light / only dark = the same icon in both themes" 'window {
    appicon(light("a.png"))
}'
  one "appicon: only dark" 'window {
    let icon = appicon(dark("d.png"))
    appicon(icon)
}'
  one "appicon: a let with one picture" 'window {
    let appicon = appicon("x.png")
    appicon(appicon)
}'
  one "title with a variable" 'let name = "Bills"
window {
    title "App {name}"
}'
  one "nivui is recognised (its inside comes with B2/B3)" 'nivui {
}
window { title "ok" }'
  echo "== theme: every way to write a colour"
  one "theme hex: # and 6 digits, no #, 3 digits" 'window {
    theme "#1C1C1E"
}'
  one "theme hex without #" 'window {
    theme "336699"
}'
  one "theme hex with 3 digits" 'window {
    theme "#fA0"
}'
  one "theme rgb as text" 'window {
    theme "rgb(10, 20, 30)"
}'
  one "theme rgba as text (alpha is 0..100)" 'window {
    theme "rgba(10,20,30,40)"
}'
  one "theme rgb as a function" 'window {
    theme rgb(255, 135, 0)
}'
  one "theme rgba as a function" 'window {
    theme rgba(28, 28, 30, 55)
}'
  one "theme rgba alpha 0 and 100" 'window {
    theme rgba(1, 2, 3, 0)
}'
  one "theme rgba alpha 100 prints no alpha" 'window {
    theme rgba(1, 2, 3, 100)
}'
  one "theme from a text variable" 'let c = "#336699"
window {
    theme c
}'
  one "theme rgb from number variables" 'let r = 10
let g = 20 + 5
window {
    theme rgb(r, g, 30)
}'
  one "theme default" 'window {
    theme default
}'
  one "theme invert" 'window {
    theme invert
}'
  one "theme default with opacity and blur (transparency is only the word opacity)" 'window {
    theme default
    opacity 40
    blur 60
}'
  one "theme light and dark with hex" 'window {
    theme light("#FFFFFF") dark("#1C1C1E")
}'
  one "theme dark first, mixed forms" 'window {
    theme dark(rgba(0, 0, 0, 40)) light("rgb(250, 250, 250)")
}'
  one "theme light and dark with a comma, variables" 'let l = "ABCDEF"
window {
    theme light(l), dark(rgb(1, 2, 3))
}'
  one "theme light and dark with alpha both sides" 'window {
    theme light(rgba(255, 255, 255, 30)) dark(rgba(0, 0, 0, 70))
}'
  one "the other words stay: theme with border color and everything" 'window {
    title "T"
    theme invert
    border color "#FF0000"
    opacity 50
}'
  echo "== theme: mistakes"
  one "theme alone" 'window {
    theme
}'
  one "theme: not a hex colour" 'window {
    theme "#12345"
}'
  one "theme: rgb with 2 numbers" 'window {
    theme "rgb(1, 2)"
}'
  one "theme: rgb text over 255" 'window {
    theme "rgb(1, 2, 300)"
}'
  one "theme: rgba text with alpha 255 (it is 0..100)" 'window {
    theme "rgba(1, 2, 3, 255)"
}'
  one "theme: rgba function with alpha 255" 'window {
    theme rgba(1, 2, 3, 255)
}'
  one "theme: rgb function over 255" 'window {
    theme rgb(256, 0, 0)
}'
  one "theme: rgb function with 4 numbers" 'window {
    theme rgb(1, 2, 3, 4)
}'
  one "theme: rgba function with 3 numbers" 'window {
    theme rgba(1, 2, 3)
}'
  one "theme: rgb with a decimal" 'window {
    theme rgb(1.5, 2, 3)
}'
  one "theme: rgb negative" 'window {
    theme rgb(-1, 2, 3)
}'
  one "theme: rgb text not a number" 'window {
    theme "rgb(a, b, c)"
}'
  one "theme: rgb text not closed" 'window {
    theme "rgb(1, 2, 3"
}'
  one "theme: rgb function with text inside" 'window {
    theme rgb("1", 2, 3)
}'
  one "theme: something after default" 'window {
    theme default 30
}'
  one "theme: reverse is not a word (invert is)" 'window {
    theme reverse
}'
  one "theme: only light(..)" 'window {
    theme light("FFFFFF")
}'
  one "theme: only dark(..)" 'window {
    theme dark("FFFFFF")
}'
  one "theme: light twice" 'window {
    theme light("FFFFFF") light("000000")
}'
  one "theme: a bad colour inside dark(..)" 'window {
    theme light("FFFFFF") dark("nope")
}'
  one "theme: alpha too big inside light(..)" 'window {
    theme light(rgba(1, 2, 3, 200)) dark("000000")
}'
  one "theme: a number" 'window {
    theme 5
}'
  one "theme twice" 'window {
    theme default
    theme invert
}'
  one "transparent is not a window word" 'window {
    transparent
}'
  echo "== theme: mistakes only known when the program runs (one line, the system colour is used)"
  one "a text variable that is not a colour" 'let c = "zz"
window {
    theme c
}'
  one "rgb numbers out of range at run time" 'let r = 300
window {
    theme rgb(r, 0, 0)
}'
  one "alpha 255 at run time" 'let a = 255
window {
    theme rgba(1, 2, 3, a)
}'
  one "a bad colour in light(..) at run time" 'let bad = "xyz"
window {
    theme light(bad) dark("000000")
}'
  echo "== mistakes"
  one "unknown word" 'window {
    colour "red"
}'
  one "size with text" 'window {
    size "a" 600
}'
  one "size with one number" 'window { size 800 }'
  one "size with a text variable" 'let s = "q"
window {
    size s 600
}'
  one "window twice" 'window {
}
window {
}'
  one "radius with 3 numbers" 'window {
    radius 3 4 5
}'
  one "a word twice" 'window {
    size 1 2
    size 3 4
}'
  one "not a colour" 'window {
    theme "zz"
}'
  one "title is text" 'window {
    title 5.5
}'
  one "! on a word that has none" 'window {
    !size
}'
  one "appicon with nothing" 'window {
    appicon()
}'
  one "appicon with a number" 'window {
    appicon(5)
}'
  one "appicon with three things" 'window {
    appicon(light("a.png"), dark("b.png"), "c.png")
}'
  one "appicon with two plain pictures" 'window {
    appicon("a.png", "b.png")
}'
  one "appicon written without brackets" 'window {
    appicon "a.png"
}'
  one "appicon twice" 'window {
    appicon("a.png")
    appicon("b.png")
}'
  one "B1c drag: bare = the top bar 28" 'window {
    !titlebar
    drag
}'
  one "B1c drag top N" 'window {
    !titlebar
    drag top 40
}'
  one "B1c drag: all four edges" 'window {
    !titlebar
    drag top 28 left 10 right 10 bottom 6.5
}'
  one "B1c drag: left only, a calculation, a variable" 'let bar = 30
window {
    !titlebar
    drag left (bar + 2) top bar
}'
  one "B1c drag all" 'window {
    !titlebar
    drag all
}'
  one "B1c drag with the system title bar (allowed)" 'window {
    drag top 40
}'
  one "B1c a title bar window without drag word" 'window {
    title "x"
}'
  one "B1c !titlebar without drag is an error" 'window {
    title "x"
    !titlebar
}'
  one "B1c drag: all with a side" 'window {
    !titlebar
    drag all top 5
}'
  one "B1c drag: a side without a number" 'window {
    !titlebar
    drag top
}'
  one "B1c drag: a text for a number" 'window {
    !titlebar
    drag top "x"
}'
  one "B1c drag: a wrong side" 'window {
    !titlebar
    drag middle 5
}'
  one "B1c drag: a side twice" 'window {
    !titlebar
    drag top 5 top 6
}'
  one "B1c drag written twice" 'window {
    !titlebar
    drag
    drag all
}'
  one "B1c !drag has no meaning" 'window {
    !drag
}'
  one "B1c remember size" 'window {
    remember size
}'
  one "B1c remember position" 'window {
    remember position
}'
  one "B1c remember both" 'window {
    remember size
    remember position
}'
  one "B1c remember alone" 'window {
    remember
}'
  one "B1c remember colour (not a word)" 'window {
    remember colour
}'
  one "B1c remember size with a number" 'window {
    remember size 5
}'
  one "B1c remember size twice" 'window {
    remember size
    remember size
}'
  one "B1c radius: corners by name (tl tr bl br)" 'window {
    radius tl 12 br 4
}'
  one "B1c radius: long corner names, all four" 'window {
    radius topleft 1 topright 2 bottomleft 3 bottomright 4
}'
  one "B1c radius: one corner" 'window {
    radius br 6.5
}'
  one "B1c radius: four numbers are tl tr bl br" 'window {
    radius 10 20 30 40
}'
  one "B1c radius: a corner word without a number" 'window {
    radius tl
}'
  one "B1c radius: a wrong corner" 'window {
    radius tl 1 middle 2
}'
  one "B1c radius: a corner twice (short and long name)" 'window {
    radius tl 1 topleft 2
}'
  one "B1c radius: a text for a corner" 'window {
    radius tl "a"
}'
  one "B1c border: width, colour, off" 'window {
    border 2.5
    border color "#00FF00"
}'
  one "B1c border: no border" 'window {
    !border
}'
  one "B1c border: width 0 and a whole number" 'window {
    border 0
}'
  one "B1c border: a calculation" 'let w = 2
window {
    border (w * 1.5)
}'
  one "B1c keep running with the other B1c words" 'window {
    !titlebar
    drag
    radius 14
    border 1
    border color "#FF0000"
    remember size
    remember position
    keep running
}'
  one "the old form" 'window "x" {
}'
  one "the old Ui block" 'Ui {
}'
  echo "== window in another file of a package"
  rm -rf $T/p; mkdir -p $T/p/src; printf 'name = "demo"\n' > $T/p/pack.kind
  printf 'print("main", helper())\nwindow {\n    title "pack"\n}\n' > $T/p/src/main.niv
  printf 'fn helper() -> Int {\n    return 1\n}\nwindow {\n}\n' > $T/p/src/other.niv
  ( cd $T/p && D . )
  printf 'fn helper() -> Int {\n    return 1\n}\n' > $T/p/src/other.niv
  ( cd $T/p && D . )
  echo "== mkicns.sh (the .icns of an appicon png) with stand-in sips / iconutil"
  mkdir -p $T/fake; printf '#!/bin/sh\nout=""; while [ $# -gt 0 ]; do [ "$1" = "--out" ] && out="$2"; shift; done; echo png > "$out"\n' > $T/fake/sips
  printf '#!/bin/sh\nout=""; while [ $# -gt 0 ]; do [ "$1" = "-o" ] && out="$2"; shift; done; echo icns > "$out"\n' > $T/fake/iconutil; chmod +x $T/fake/sips $T/fake/iconutil
  echo png > $T/a.png
  ( PATH=$T/fake:$PATH bash $P/tools/mkicns.sh $T/a.png $T/a.icns; echo "exit $?"; ls $T | grep '^a\.'; cat $T/a.icns )
  ( PATH=$T/fake:$PATH bash $P/tools/mkicns.sh $T/a.png $T/a.icns; echo "again (nothing to do) exit $?" )
  ( PATH=$T/fake:$PATH bash $P/tools/mkicns.sh $T/missing.png $T/m.icns; echo "exit $?"; ls $T | grep -c '^m\.icns' )
  echo "== gui/glass_check_*.niv (the five blur variants of Karan, Nov 26): what each one would open"
  for f in $HERE/gui/glass_check_*.niv; do echo "-- $(basename $f)"; ( cd $HERE/gui && D $(basename $f) | grep -E '^  (title|opacity|blur):|^exit' ); done
  echo "== check only (no OS layer needed)"
  ( cd $T/p && "$N" check . 2>&1; echo "exit $?" )
  echo "== build, then run the program"
  ( cd $T/p && "$N" build . -o $T/prog 2>&1 | sed 's/in [0-9.]*s//' ; NV_WIN_DUMP=1 $T/prog 2>&1; echo "exit $?" )
  echo "== a program without a window does not need the OS layer; one with a window says what is missing"
  rm -rf $T/nh; mkdir -p $T/nh
  for f in runtime.ll stdlib.niv stdlib.idx nvrt.a libs libs.idx progress.sh; do [ -e "$P/$f" ] && ln -s "$P/$f" "$T/nh/$f"; done
  printf 'print("no window here")\n' > $T/hello.niv
  ( cd $T && NIV_HOME=$T/nh HOME=$T/nohome "$N" run hello.niv 2>&1; echo "exit $?" )
  ( cd $T && printf 'window { }\n' > w.niv; NIV_HOME=$T/nh HOME=$T/nohome "$N" run w.niv 2>&1 | sed 's#'"$T"'#TMP#g'; echo "exit $?" )
  echo "== C unit: nvw_drag_hit and nvw_clamp_pos (the window position of  remember position )"
  ( cd $T && ${CC:-cc} -I$P/runtime_os $HERE/clamp_test.c $P/nvos.a $(cat $P/nvos.a.link 2>/dev/null) -lm -o clamp_test 2>&1 && ./clamp_test; echo "exit $?" )
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
