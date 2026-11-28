#!/bin/bash
# B9: many windows in one program: nivui { Window("name", ..).show { Panel(..).show { } } }, open_window / close_window / ... .
# usage: bash tests/os/multiwin_run.sh   (result: ALL OK or the diff;  WRITE=1 writes multiwin_expected.txt)
# NV_WIN_DUMP=1: no window opens; the OS layer runs the frames and dumps every open window (nvwin_core.c).  NV_WIN_CLICK_2=1 = "button 1 of window 2 clicked".
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
TOTAL=$(grep -c '^  \(one\|ev\) "' "$0"); NUM=0; T0=$SECONDS
exec 3>&2
one() { NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3; echo "== $1"; printf '%s\n' "$2" > $T/one.niv
  ( cd $T && NV_WIN_DUMP=1 "$N" run one.niv 2>&1; echo "exit $?" ); }
ev() { NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3; echo "== $1 [$2]"; printf '%s\n' "$3" > $T/one.niv
  ( cd $T && env $2 bash -c "NV_WIN_DUMP=1 '$N' run one.niv 2>&1; echo \"exit \$?\"" ); }
{
  echo "######## right cases"
  one "a second window, closed at start: only main is open" 'window { }
nivui {
    Panel(center, color default).show { }
    Window("settings", title "Settings", size 420 300).show {
        Panel(center, color default).show { }
    }
}'
  one "starts open: both windows open" 'window { }
nivui {
    Panel(center, color default).show { }
    Window("settings", title "Settings", starts open).show {
        Panel(center, color default).show { }
    }
}'
  one "open_window from main (frame 1)" 'window { }
nivui {
    Panel(center, color default).show { open_window("settings") }
    Window("settings", title "Settings").show {
        Panel(center, color default).show { }
    }
}'
  one "open then close_window" 'window { }
nivui {
    let n = 0
    Panel(center, color default).show {
        n += 1
        if n == 1 { open_window("settings") }
        if n == 2 { close_window("settings") }
    }
    Window("settings", title "Settings").show {
        Panel(center, color default).show { }
    }
}'
  ev "toggle_window twice" "NV_WIN_FRAMES=3" 'window { }
nivui {
    let n = 0
    Panel(center, color default).show {
        n += 1
        if n <= 2 { toggle_window("settings") }
    }
    Window("settings", title "Settings").show {
        Panel(center, color default).show { }
    }
}'
  one "window_is_open and window_count" 'window { }
nivui {
    Panel(center, color default).show {
        let before = window_is_open("settings")
        let c1 = window_count("settings")
        open_window("settings")
        let after = window_is_open("settings")
        let c2 = window_count("settings")
        print("open before: {before} count {c1}, after: {after} count {c2}")
    }
    Window("settings", title "Settings").show {
        Panel(center, color default).show { }
    }
}'
  one "many windows: three instances, window_number" 'window { }
nivui {
    Panel(center, color default).show { open_window("note") open_window("note") }
    Window("note", title "Note", many windows).show {
        Panel(center, color default).show { print("I am window {window_number()}") }
    }
}'
  one "a plain Window is one window: open_window twice only raises it" 'window { }
nivui {
    Panel(center, color default).show { open_window("note") open_window("note") }
    Window("note", title "Note").show {
        Panel(center, color default).show { }
    }
}'
  one "only one window in the main window { } block" 'window {
    only one window
}
nivui {
    Panel(center, color default).show { }
}'
  one "float, modal, child of, closes with parent" 'window { }
nivui {
    Panel(center, color default).show { open_window("child") }
    Window("child", title "Child", float, modal, child of "main", closes with parent).show {
        Panel(center, color default).show { }
    }
}'
  one "quit when closed, quit when last window closes, on screen 2" 'window { }
nivui {
    Panel(center, color default).show { }
    Window("tools", title "Tools", quit when closed, quit when last window closes, on screen 2, starts open).show {
        Panel(center, color default).show { }
    }
}'
  one "window-local state: a let inside Window.show is per window" 'window { }
nivui {
    let shared = 0
    Panel(center, color default).show { shared += 1 open_window("note") open_window("note") }
    Window("note", title "Note", many windows).show {
        let mine = 0
        Panel(center, color default).show { mine += 1 shared += 1 print("w{window_number()} mine {mine} shared {shared}") }
    }
}'
  ev "a Button in the second window gets its own click" "NV_WIN_CLICK_2=1 NV_WIN_FRAMES=3" 'window { }
nivui {
    let clicked = 0
    Panel(center, color default).show { open_window("settings") }
    Window("settings", title "Settings").show {
        Panel(center, color default).show {
            let b = Button(size 40)
            if b.clicked { clicked += 1 print("settings button clicked") }
        }
    }
}'
  ev "Dark theme: second window dumps its own theme" "NV_WIN_DARK=1" 'window { }
nivui {
    Panel(center, color default).show { }
    Window("settings", title "Settings", starts open).show {
        Panel(center, color default).show { }
    }
}'
  echo "######## wrong cases"
  one "unknown window name" 'window { }
nivui {
    Panel(center, color default).show { open_window("nothere") }
}'
  one "Window outside nivui" 'window { }
Window("settings", title "S").show { }'
  one "only one window written inside Window(..)" 'window { }
nivui {
    Window("note", title "Note", only one window).show { Panel(center, color default).show { } }
}'
  one "Window without a name" 'window { }
nivui {
    Window(title "S").show {
        Panel(center, color default).show { }
    }
}'
  one "Window without .show" 'window { }
nivui {
    Window("settings", title "S")
}'
  one "same window name twice" 'window { }
nivui {
    Window("a", title "A").show { Panel(center, color default).show { } }
    Window("a", title "B").show { Panel(center, color default).show { } }
}'
  one "Window inside a Panel show" 'window { }
nivui {
    Panel(center, color default).show {
        Window("a", title "A").show { }
    }
}'
  one "float written twice" 'window { }
nivui {
    Window("a", title "A", float, float).show { Panel(center, color default).show { } }
}'
  one "modal word in the main window { } block" 'window {
    modal
}'
  one "child of an unknown window" 'window { }
nivui {
    Panel(center, color default).show { open_window("c") }
    Window("c", title "C", child of "ghost").show { Panel(center, color default).show { } }
}'
  one "on screen without a number" 'window { }
nivui {
    Window("a", title "A", on screen).show { Panel(center, color default).show { } }
}'
  one "close_window of a window that is not open is fine" 'window { }
nivui {
    Panel(center, color default).show { close_window("settings") }
    Window("settings", title "S").show { Panel(center, color default).show { } }
}'
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/multiwin_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/multiwin_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
