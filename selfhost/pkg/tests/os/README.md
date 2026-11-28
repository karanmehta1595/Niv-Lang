# tests/os - the window (B1)
- `run.sh` (also called by `tests/run_all.sh`, group `os`): `window { }` with `NV_WIN_DUMP=1`, so no window opens; all words, the mistakes, `nivui`, packages, build+run. Same output on Mac and Linux.
- `gui/` : programs that open a REAL window. A script cannot judge a window, so run_all.sh lists them as
  `SKIP os/gui (window: OS layer needs a Mac and a person to look)`. Commands are in `selfhost/reports/B1.md`.

## B2a: panels (nivui { Panel(..) })
- `panel_run.sh` (+ `panel_expected.txt`, also called by `tests/run_all.sh`, group `os`): every panel word and mistake with `NV_WIN_DUMP=1` (the dump also lists the panels with the rect of each); `NV_WIN_DARK=1` pretends dark mode. Same output on Mac and Linux.
- `gui/panel_check.niv`: opens a REAL window with panels (what to look at is written at the top of the file). Commands are in `selfhost/reports/B2a.md`.

## B3: Button in Panel(..).show { } 
- `show_run.sh` (+ `show_expected.txt`, called by `tests/run_all.sh`, group `os`): the frame loop (show runs every frame, state outside stays), every Button field, clicked / hovered (NV_WIN_CLICK / NV_WIN_HOVER say which button was clicked in frame 2), and the mistakes. One progress line per case on stderr.
- `gui/button_check.niv`: a REAL window with buttons (what to look at is written at the top). Commands are in `selfhost/reports/B3.md`.

## B1c: drag, radius, border, remember, keep running
- `run.sh` has the B1c cases (`B1c ...` titles: drag, remember, radius corners, border, keep running) and, at the end, a small C test (`clamp_test.c`: the grab zones `nvw_drag_hit` and the position clamp `nvw_clamp_pos`, with one, two and stacked screens).
- `gui/button_blur_check.niv`, `gui/SButton_check.niv`: REAL windows for `Button(blur N)` and `SButton(..)` (what to look at is written at the top of each). Commands are in `selfhost/reports/B3.md`.
- `gui/drag_check.niv`: a REAL window (what to look at is written at the top of the file). Commands are in `selfhost/reports/B1c.md`.

## B3 step 2: Button in any fn, Layout, Image files, Text (tests/os/show_run.sh, 95 cases, `[n/total] title (Ns)` on stderr)

- `Button(..)` and `Text(..)` may be written in any fn of any file; the fn must be called from a `Panel(..).show { }` (else: stop with "used outside Panel(..).show { }").
- `Layout(<words>).show { }` = one row / column of the buttons written inside (a block: its `let`s stay inside, no nested Layout yet).
  Words: `left to right | right to left | top to bottom | bottom to top` (or `horizontal` / `vertical`; none = top to bottom), `left N | right N | top N | bottom N`
  (px from that side), `center | center x | center y`, `gap N`. A Layout is one box: its place says where the box sits, its direction says which button is first.
  Buttons outside a Layout stack from the top left of the panel; a Layout is put independently (it can overlap the stack).
- `available_width / available_height / frame_width / frame_height` (plain words, inside a show): frame = the panel; available = frame minus what the buttons written
  before take (rows: their widths + gaps, columns and the plain stack: their heights).
- Image: svg is a vector picture (drawn by the OS at any size), png / jpg / jpeg / webp / gif / bmp / tiff / heic are raster; other file names stop the program,
  a missing file gives one message and the button is drawn without it. Real compile-time svg baking is not built (see BOARD cg).
- `Text("ABC", color .., size .., bold ..)`: a text widget, default colour light 121213 / dark FFFFFF, invert the other way (Button text/icon `default` too).
  Its box is worked out from the letters (0.55 x font size each; the Mac part may measure the real font later).
- Mac (never run yet): nvbtn_mac.m draws the buttons / texts; look at tests/os/gui/button_check.niv when Karan allows GUI tests.

## B2a: Panel(.., visible x) (BOARD cn)
- `show_run.sh` has the `visible` cases (22): shown / gone, changed by a click, a range panel keeps its dragged size, hidden panels make no widgets, OutPanel, and the mistakes (no show, no value, twice, Panel inside if / loop / fn). `NV_PNL_DRAG_F1="1:+50,0"` = a drag in frame 1 (so a later hide / show can be checked).
- `gui/visible_check.niv`: a REAL window, an SButton hides and shows the left panel (what to look at is written at the top).
- `gui/visible_if_check.niv`: Karan's own code (BOARD co): `if self.open_sidebar { Panel(..).show { } }` + an SButton that flips it (nivc turns that if into `visible`).

## B3 pass 4 (27 Nov): cp cu cw cm cs cl  (tests/os/show_run.sh, 268 cases)
- `cp` / `cu`: blocks (plain Button, Layout, GroupButtons, SGroup written in a panel, not inside a Layout) take their room and the next block starts AFTER them, in writing order:
  a row after a row = right of it, a column after a column = under it, a column after a row = under the row, a row after a column = right of the column.
  `left N` / `right N` / `top N` / `bottom N` are measured inside the room that is still free (N px after the block before); the words of the other way (`top N` of a row) are from the panel's edge.
  GroupButtons / SGroup are rows by default (`top to bottom` makes a column), a plain Layout stays top to bottom.  A Layout inside a Layout is placed in the room of its parent, as before (BOARD cr).
- `cw`: `Button(.., image(..), image(..), text(..), text(..))`: up to 8 images and 8 texts, each with its own size / colour / light-dark pair / place; the dump has `image 1:` `image 2:` .. (and `image:` when there is one).
- `cm`: SButton and SGroup take `color` (the tint of the glass), `opacity` (the tint's opacity) and `hover(color ..)` for an SButton; blur / stroke / stroke color stay errors.  The dump says `tint:`.
- `cs`: the dump says "in a group: no glass of its own" for a button inside a GroupButtons / SGroup (Mac: no glass / blur view of its own, so one capsule shows).
- `cl`: `stroke color top "FF0000" bottom "FF0000" left "00FF00" right "00FF00"` (a colour per side; the dump has `stroke color top:` ..).  Mac: per-side stroke + per-corner radius are drawn from shape layers.
- GUI (by eye on the Mac): `gui/flow_check.niv` (Karan's test), `gui/multi_image_check.niv`, `gui/tint_check.niv`, `gui/stroke_side_check.niv`.

## B7: TextBox (tests/os/textbox_run.sh, 80 cases, `[n/total] title (Ns)` on stderr)
- `bash selfhost/pkg/tests/os/textbox_run.sh` -> ALL OK or a diff (WRITE=1 writes textbox_expected.txt; NV_WIN_DARK=0/1 for light / dark).  The keys / mouse of a person come from `NV_WIN_TEXT="1: type hello | key shift+left ; 2: click 5,5"` (applied at frame 2, `NV_WIN_TEXT3` at frame 3, `NV_WIN_FRAMES` = how many frames).  Steps: type, key, click, dblclick, tripleclick, shiftclick, drag, clip, focus, blur, scroll.
- The engine is `runtime_os/nvtext.c` (pure C, same on Mac and Linux: text, caret, selection, undo, clipboard hook, wrap, scroll).  Cocoa only draws (`nvtext_mac.m`: one transparent view with letters, selection, caret, line numbers) and feeds keys / wheel / clipboard.
- GUI by eye on the Mac: `gui/textbox_check.niv` (what to look at is written on top of the file).
- Not drawn / not tested on Linux: the real Cocoa drawing, real keyboard, NSPasteboard, caret blink.

## B8: Rect, shapes, Group size (tests/os/rect_run.sh, 123 cases, `[n/total] title (Ns)` on stderr)
- `bash selfhost/pkg/tests/os/rect_run.sh` -> ALL OK or a diff (WRITE=1 writes rect_expected.txt; NV_WIN_DARK=0/1 for light / dark; also in run_all group os). Right and wrong words for Rect, Circle, Ellipse, Line, Triangle, Star, GroupButtons / SGroup size, and a program's own `struct Rect` / `enum` / `fn Star`.
- GUI by eye on the Mac: `gui/rect_check.niv`, `gui/shapes_check.niv` (what to look at is written on top of each file).
- Not drawn / not tested on Linux: the real Core Graphics shapes (written without a compiler), rotation on screen, blur inside a circle.

## B9: many windows (tests/os/multiwin_run.sh, 24 cases, `[n/total] title (Ns)` on stderr)
- `bash selfhost/pkg/tests/os/multiwin_run.sh` -> ALL OK or a diff (WRITE=1 writes multiwin_expected.txt; NV_WIN_DARK=0/1; also in run_all group os). Right cases: Window(..).show closed / starts open, open_window / close_window / toggle_window / window_is_open / window_count / window_number, many windows, float / modal / child of / closes with parent, quit rules, on screen, window-local `let`, a click in the second window (NV_WIN_CLICK_2=1), Dark. Wrong cases: unknown name, Window outside nivui / without a name / without .show / inside a Panel show / same name twice, word twice, modal in main, only one window in Window(..), child of an unknown window, on screen without a number.
- GUI by eye on the Mac: `gui/multiwin_check.niv` (what to look at is written on top).
- Not tested on Linux: the real NSWindow part (nvwin_mac.m: open / close / raise, float level, child window, on screen, modal blocking the mouse, per-window events in nvbtn_mac / nvtext_mac / nvpanel_mac) - written WITHOUT a compiler.


## B6: Hold(..) + Scroll(..) (27 Nov): `scroll_run.sh` (+ `scroll_expected.txt`, also in run_all group os, 59 steps)
- 58 programs with `NV_WIN_DUMP=1` (holds, release up / down, room, content, offset, clamp, kept between frames, Layout / GroupButtons / Text / Rect / fn / if inside a Scroll, two Scrolls, hidden panel, every mistake) + the C unit `scroll_test.c` (mouse nvb_hit, wheel nvb_scroll_by, nvb_visible; no window system). `NV_WIN_SCROLL=120` or `1:30,2:60` scrolls in frame 2.
- `gui/scroll_check.niv`: a REAL window (what to look at is written at the top). Commands are in `selfhost/reports/B6.md`.

## mac_integration_run.sh (B14)
Every Mac word, right and wrong cases, on Linux with NV_WIN_DUMP=1 (answers by NV_MAC_* env). `WRITE=1` rewrites mac_integration_expected.txt. Mac by eye: gui/mac_integration_check.niv.

## S38: link_check.sh ("Undefined symbols" of the window programs, Mac and Linux)
`bash tests/os/link_check.sh` (in run_all group `os`; ALL OK or the FAIL lines). It scans the C / Objective-C function definitions by text (the .m files cannot be compiled on Linux; the scanner is first compared with `nm` of the .c files), checks that every function the shared C files need from the system part (what the `*_none.c` files give on Linux) is defined in a `*_mac.m`, builds `gui/rect_check.niv shapes_check.niv multiwin_check.niv textbox_check.niv` (`--keep-ll`), and asks the object of each for its `nv_*` symbols: every one must be defined in the Mac set (shared .c + `*_mac.m`, without `*_none.c`) or in `runtime/nv*.c`. Then the real link is tried and the names of undefined symbols are printed. It also says `FAIL stale` when `nvos.a` / `nvrt.a` is older than a C / Objective-C source (that was the Mac error of 27 Nov: runtime.ll and libs were new, nvos.a was made before). On the Mac it is the first thing to run when `niv run` ends with `Undefined symbols`.

## B16: Key + Mouse (tests/os/key_run.sh, 44 cases, `[n/total] title (Ns)` on stderr)
- `bash selfhost/pkg/tests/os/key_run.sh` -> ALL OK or a diff (WRITE=1 writes key_expected.txt; NV_WIN_DARK=0/1). Fake input: `NV_WIN_KEYS="down Cmd+Shift+F | up F | tap Num5 | repeat Space | mods Shift | type hello"`, `NV_WIN_MOUSE="move x,y | down | up | click | rclick | mclick | dclick | drag x1,y1,x2,y2 | scroll dx,dy"` (frame 2; `NV_WIN_KEYS3` / `NV_WIN_MOUSE3` = frame 3 ..; `NV_WIN_FRAMES=4` to run longer).
- `bash selfhost/pkg/tests/os/key_names_check.sh`: the 100 key names of C (nvkeys.h) and of nivc (kw_key_names) are the same list.
- By hand on a Mac (real NSEvent): `niv run tests/os/gui/key_check.niv` - prints every key / mouse event it hears.


## B11: editor words (tests/os/editor_run.sh, ~100 cases)
- `bash selfhost/pkg/tests/os/editor_run.sh` -> ALL OK or a diff (WRITE=1 writes editor_expected.txt; NV_WIN_DARK=0/1 light / dark: only the colour lines differ). Right AND wrong test for every word: syntax (+ bad name), colors, find bar / case / word / text, replace text, undo limit, tab width, secret, eye, search / Search(, Text styles, align, Link, selectable, toolbar click keeps the selection, clipboard, Hindi / IME.
- New test steps (NV_WIN_TEXT): `mark <text>` (IME composing), `commit <text>`, `unmark`, `windowclick x,y` (click from the window corner, like a toolbar), `barclick prev|next|close|case|word|replace|replace_all|find_field|replace_field`, `cmd <name> [a b]`, `cmds <name> <text>`, `get <name>`.

## B12: List / Tree / Table / Grid (tests/os/list_run.sh 36 cases, tree_run.sh 28 cases, `[n/total] title (Ns)` on stderr)
- `bash selfhost/pkg/tests/os/list_run.sh` and `tree_run.sh` -> ALL OK or a diff (WRITE=1 writes list_expected.txt / tree_expected.txt; NV_WIN_DARK=0/1). Every word has a right and a wrong case.
- Fake mouse of a frame: `NV_WIN_MOUSE` (frame 2), `NV_WIN_MOUSE3` .. ; new step `dragto x,y` = move with the button held (use `down` in frame 3, `dragto` in the next frames, `up` last). Press in frame 3 or later (frame 1 buttons are hit-tested).
- By hand on a Mac: `niv run tests/os/gui/list_check.niv` (Light and Dark).

## S39 + S40: stroke (tests/os/hairline_run.sh, 73 cases + tests/os/stroke_geom_test.c 42 checks)
- `bash selfhost/pkg/tests/os/hairline_run.sh` -> ALL OK or a diff (WRITE=1 writes hairline_expected.txt; also in run_all group os). Thin widths x100 in the dump, `stroke inside|center|outside` (right and wrong words), 0 / negative / huge widths, `stroke color default` / `invert` in a light and a dark run (NV_WIN_DARK=0/1), and the geometry numbers of nvb_stroke_geom (plain C).
- GUI by eye on the Mac: `gui/hairline_check.niv` (what to look at is written on top; take a zoom screenshot, Light and Dark).
