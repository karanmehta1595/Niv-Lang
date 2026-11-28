#!/bin/bash
# B11: the editor words of TextBox (syntax colours, Find / Replace, Undo, secret, Search, spans, clipboard, IME) and of Text / Link.
# usage: bash tests/os/editor_run.sh   (result: ALL OK or the diff;  WRITE=1 writes editor_expected.txt;  NV_WIN_DARK=0|1 picks light / dark, default 0 and then 1 for a few cases)
# Same way as textbox_run.sh: NV_WIN_DUMP=1 prints the boxes of the last frame.  New test steps (NV_WIN_TEXT): mark <text> (IME: text still being composed), commit <text>, unmark,
# windowclick x,y (a click from the window's corner: used for the toolbar), barclick prev|next|close|case|word|replace|replace_all|find_field|replace_field, cmd <name> [a b], cmds <name> <text>, get <name>.
# Every word has a right test AND a wrong test.  The drawing (Cocoa) is looked at by a person on the Mac: nothing here says how it looks there.
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
TOTAL=$(( $(grep -c '^  \(one\|ev\) "' "$0") ))
NUM=0; T0=$SECONDS
exec 3>&2
ev() {
  NUM=$((NUM+1)); echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3
  local title="$1" text="$2"; shift 2
  echo "== $title${*:+ [$*]}"; printf '%s\n' "$text" > $T/one.niv
  ( cd $T && env NV_WIN_DUMP=1 "$@" "$N" run one.niv 2>&1 | grep -v '^warning: variable\|^ *|$\|^ *= help\|^ *--> \|^niv: 1 warning\|^ *[0-9]* | .*\(let \(t\|_t\) = \)' ; echo "exit $?" )
}
one() { ev "$@"; }
# a box with a program text inside:  CODE '<words after &code>'
CODE() {
  printf 'window { }\nnivui {\n    let code = "fn main() {\\n    let x = 42 # note\\n    print(\\"hi\\")\\n}"\n    Panel(left, fixed size 420).show {\n        let t = TextBox(&code%s)\n        if t.changed { print("changed") }\n    }\n}' "$1"
}
# a plain text box:  BOX '<words>'  (the text is "")
BOX() {
  printf 'window { }\nnivui {\n    let name = ""\n    Panel(left, fixed size 320).show {\n        let t = TextBox(&name%s)\n        if t.changed { print("changed [{name}]") }\n        if t.entered { print("entered [{name}]") }\n    }\n}' "$1"
}
# a box with a text of three lines for find / replace
FIND() {
  printf 'window { }\nnivui {\n    let name = "one two one\\nTwo ONE one\\none"\n    Panel(left, fixed size 420).show {\n        let t = TextBox(&name, lines 6%s)\n        if t.changed { print("changed [{name}]") }\n    }\n}' "$1"
}
{
  echo "######## syntax colours (Span by token kind)"
  one "syntax niv: keywords, functions, numbers, strings, comments get their kind" "$(CODE ', syntax niv, lines 6, mono')"
  ev "dark colours of the same text" "$(CODE ', syntax niv, lines 6, mono')" "NV_WIN_DARK=1"
  one "syntax rust" "$(CODE ', syntax rust, lines 6')"
  one "syntax c" "$(CODE ', syntax c, lines 6')"
  one "syntax python" "$(CODE ', syntax python, lines 6')"
  one "syntax json" "$(BOX ', syntax json, lines 3')"
  ev "syntax json colours (typed)" "$(BOX ', syntax json, lines 3')" "NV_WIN_TEXT=1: type {\\n  \\\"a\\\": [1, true, null],\\n  \\\"b\\\": \\\"x\\\"\\n}"
  ev "syntax markdown colours (typed)" "$(BOX ', syntax markdown, lines 6')" "NV_WIN_TEXT=1: type # Title\\n*em* and \`code\` and [a](http://x)"
  one "no syntax word: everything is plain" "$(CODE ', lines 6')"
  one "WRONG syntax name (with a guess)" "$(CODE ', syntax pyton')"
  one "WRONG syntax without a name" "$(CODE ', syntax')"
  one "WRONG syntax with a string" "$(CODE ', syntax "niv"')"
  one "syntax twice" "$(CODE ', syntax niv, syntax rust')"
  echo "######## colors (the program's own spans)"
  one "colors with a list of TextSpan" 'window { }
nivui {
    let code = "hello world"
    let spans = [TextSpan(0, 5, "keyword"), TextSpan(6, 11, "#ff8800")]
    Panel(left, fixed size 420).show {
        let t = TextBox(&code, colors spans)
    }
}'
  one "WRONG colors without a list" "$(CODE ', colors')"
  one "WRONG colors with a bad kind name is plain (no crash)" 'window { }
nivui {
    let code = "hello world"
    let spans = [TextSpan(0, 5, "nothing")]
    Panel(left, fixed size 420).show {
        let t = TextBox(&code, colors spans)
    }
}'
  echo "######## Find / Replace"
  ev "Cmd+F opens the bar, the letters go to the find field" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+f | type one"
  ev "find bar word needed: without it Cmd+F does nothing" "$(FIND '')" "NV_WIN_TEXT=1: key cmd+f | type one"
  ev "Cmd+G next, Cmd+Shift+G previous" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+f | type one | key cmd+g | key cmd+g | key cmd+shift+g"
  ev "Enter in the find field = next, Shift+Enter = previous" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+f | type one | key enter | key enter | key shift+enter"
  ev "Cmd+E uses the selection as the find text" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+a | key left | key shift+right | key shift+right | key shift+right | key cmd+e | get find_query"
  ev "case sensitive (Cmd+Alt+C)" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+f | type two | key cmd+alt+c"
  ev "whole word (Cmd+Alt+W)" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+f | type on | key cmd+alt+w"
  ev "Cmd+Alt+F opens the bar with the replace row" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+alt+f | type one | key tab | type 1"
  ev "replace one (first click selects the match, second replaces it and moves on)" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+alt+f | type one | key tab | type 1 | barclick replace | barclick replace"
  ev "Cmd+Alt+Enter in the bar = replace all" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+alt+f | type two | key tab | type 2 | key cmd+alt+enter"
  ev "Enter in the replace field = replace one" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+alt+f | type two | key tab | type 2 | key enter | key enter"
  ev "Up / Down in the find field = previous / next" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+f | type one | key down | key down | key up"
  ev "replace all is ONE undo step" "$(FIND ', find bar')" "NV_WIN_FRAMES=3" "NV_WIN_TEXT=1: key cmd+alt+f | type one | key tab | type X | barclick replace_all" "NV_WIN_TEXT3=1: key escape | key cmd+z"
  ev "Esc closes the bar and the box keeps the keyboard" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+f | type one | key escape | type Z"
  ev "bar buttons: next prev case word close" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+f | type one | barclick next | barclick prev | barclick case | barclick word | barclick close"
  ev "find text / replace text words fill the bar" "$(FIND ', find bar, find text "two", replace text "2"')" "NV_WIN_TEXT=1: key cmd+alt+f"
  ev "find case / find word words" "$(FIND ', find bar, find case, find word, find text "one"')" "NV_WIN_TEXT=1: key cmd+f"
  ev "no match: the bar says 0" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+f | type zzz | key enter"
  ev "an empty find text matches nothing" "$(FIND ', find bar')" "NV_WIN_TEXT=1: key cmd+f | key enter"
  ev "read only box: find works, replace does nothing" "$(FIND ', find bar, read only')" "NV_WIN_TEXT=1: key cmd+alt+f | type one | key tab | type X | barclick replace_all"
  one "WRONG find bar with a value" "$(FIND ', find bar 1')"
  one "WRONG find text without the text" "$(FIND ', find text')"
  one "WRONG find alone (needs a second word)" "$(FIND ', find')"
  one "WRONG replace text without the text" "$(FIND ', replace text')"
  echo "######## Undo / Redo"
  ev "undo limit 2 keeps only two steps (three undos end at a, not at empty)" "$(BOX ', undo limit 2')" "NV_WIN_FRAMES=4" "NV_WIN_TEXT=1: type a | key left | key right | type b | key left | key right | type c" "NV_WIN_TEXT3=1: key cmd+z | key cmd+z | key cmd+z"
  ev "undo limit 0 = no undo" "$(BOX ', undo limit 0')" "NV_WIN_FRAMES=4" "NV_WIN_TEXT=1: type abc" "NV_WIN_TEXT3=1: key cmd+z"
  ev "undo of a paste is one step" "$(BOX '')" "NV_WIN_FRAMES=4" "NV_WIN_TEXT=1: type ab" "NV_WIN_TEXT3=1: clip XYZ | key cmd+v" "NV_WIN_TEXT4=1: key cmd+z"
  ev "undo then new typing clears redo" "$(BOX '')" "NV_WIN_FRAMES=5" "NV_WIN_TEXT=1: type ab" "NV_WIN_TEXT3=1: key cmd+z" "NV_WIN_TEXT4=1: type Q | key cmd+shift+z"
  one "WRONG undo limit without a number" "$(BOX ', undo limit')"
  echo "######## the program asks the box (UiTextBox calls)"
  one "undo / redo / can_undo from the program" 'window { }
nivui {
    let name = "abc"
    let n = 0
    Panel(left, fixed size 300).show {
        let t = TextBox(&name)
        n += 1
        if n == 2 { print("can_undo {t.can_undo()} count {t.letter_count()}") }
    }
}'
  one "find_for / find_count / replace_all from the program" 'window { }
nivui {
    let name = "one two one"
    let n = 0
    Panel(left, fixed size 300).show {
        let t = TextBox(&name, find bar)
        n += 1
        if n == 2 {
            let found = t.find_for("one")
            let set = t.replace_with("1")
            let done = t.replace_all()
            print("found {found} set {set} replaced {done}")
        }
        if n == 3 { print("text [{name}]") }
    }
}' "NV_WIN_FRAMES=3"
  one "clipboard from the program" 'window { }
nivui {
    let name = ""
    let n = 0
    Panel(left, fixed size 300).show {
        let t = TextBox(&name)
        n += 1
        if n == 2 {
            clipboard_set("from program")
            print("clip [{clipboard_text()}] has {clipboard_has_text()}")
            clipboard_clear()
            print("after clear has {clipboard_has_text()}")
        }
    }
}'
  echo "######## secret field, eye, Search field"
  ev "secret shows dots" "$(BOX ', secret')" "NV_WIN_TEXT=1: type hunter2"
  ev "secret: copy and cut give nothing" "$(BOX ', secret')" "NV_WIN_TEXT=1: clip old | type hunter2 | key cmd+a | key cmd+c | key cmd+x | get clipboard_text"
  ev "secret + eye: the eye shows the letters (cmd bar not needed, the program asks show_secret)" "$(BOX ', secret, eye')" "NV_WIN_TEXT=1: type hunter2"
  one "the program shows the secret (show_secret) and hides it again" 'window { }
nivui {
    let name = "hunter2"
    let n = 0
    Panel(left, fixed size 300).show {
        let t = TextBox(&name, secret, eye)
        n += 1
        if n == 2 { let ok = t.show_secret(true) }
    }
}'
  ev "secret has no undo history" "$(BOX ', secret')" "NV_WIN_FRAMES=3" "NV_WIN_TEXT=1: type abc" "NV_WIN_TEXT3=1: key cmd+z"
  one "eye without secret: nothing to hide, nothing drawn" "$(BOX ', eye')"
  one "WRONG secret with a value" "$(BOX ', secret 1')"
  ev "Search( is a TextBox with a loupe and a clear button" 'window { }
nivui {
    let q = ""
    Panel(left, fixed size 300).show {
        let t = Search(&q, hint "Search")
        if t.changed { print("search [{q}]") }
    }
}' "NV_WIN_TEXT=1: type abc"
  ev "Search: Esc clears the text first" 'window { }
nivui {
    let q = ""
    Panel(left, fixed size 300).show {
        let t = Search(&q, hint "Search")
        if t.changed { print("search [{q}]") }
    }
}' "NV_WIN_TEXT=1: type abc | key escape"
  ev "TextBox with the word search is the same" "$(BOX ', search')" "NV_WIN_TEXT=1: type abc"
  one "WRONG Search without & " 'window { }
nivui {
    let q = ""
    Panel(left, fixed size 300).show {
        let t = Search(q)
    }
}'
  echo "######## tab width, Hindi / IME, clusters"
  ev "tab width 2: a Tab is typed" "$(BOX ', lines 3, tab width 2')" "NV_WIN_TEXT=1: type a | key tab | type b"
  one "WRONG tab width without a number" "$(BOX ', tab width')"
  ev "Hindi letters: one cluster is one step of the caret" "$(BOX '')" "NV_WIN_TEXT=1: type नमस्ते | key left | type X"
  ev "Hindi: backspace removes a matra alone, then the letter" "$(BOX '')" "NV_WIN_TEXT=1: type कि | key backspace | key backspace"
  ev "emoji with ZWJ is one cluster" "$(BOX '')" "NV_WIN_TEXT=1: type a👨‍👩‍👧b | key left | key backspace"
  ev "IME: mark (composing) then commit" "$(BOX '')" "NV_WIN_TEXT=1: type a | mark न | mark नम | commit नमस्ते"
  ev "IME: cancelled composition leaves nothing and no undo step" "$(BOX '')" "NV_WIN_FRAMES=3" "NV_WIN_TEXT=1: type a | mark xyz | commit " "NV_WIN_TEXT3=1: key cmd+z"
  ev "IME: unmark keeps the text as typed" "$(BOX '')" "NV_WIN_TEXT=1: mark abc | unmark"
  echo "######## Text styles and Link"
  one "Text styles: heading small mono italic underline strike" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Text("Big", heading)
        Text("Tiny", small)
        Text("Code", mono)
        Text("Slant", italic, underline, strike)
    }
}'
  one "Text align center and right" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Text("middle", align center, width 300)
        Text("end", align right, width 300)
    }
}'
  one "Text selectable becomes a read-only box with a selection" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Text("copy me", selectable)
    }
}'
  ev "Text selectable: Cmd+A and copy work, typing does not" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Text("copy me", selectable)
    }
}' "NV_WIN_TEXT=1: key cmd+a | key cmd+c | type zzz | get clipboard_text"
  one "Link shows an underlined blue text" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Link("Niv website", url "https://example.com")
    }
}'
  ev "Link in dark" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Link("Niv website", url "https://example.com")
    }
}' "NV_WIN_DARK=1"
  ev "Link click opens the page" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Link("Niv website", url "https://example.com")
    }
}' "NV_WIN_CLICK=1"
  one "Text with url is a link too" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Text("Docs", url "https://example.org/docs")
    }
}'
  one "WRONG Link without url" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Link("Docs")
    }
}'
  one "WRONG Text word with a guess (headin)" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Text("x", headin)
    }
}'
  one "WRONG heading and small together" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Text("x", heading, small)
    }
}'
  one "WRONG align without a side" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Text("x", align up)
    }
}'
  one "WRONG heading with a value" 'window { }
nivui {
    Panel(left, fixed size 420).show {
        Text("x", heading 3)
    }
}'
  echo "######## the toolbar does not take the selection away"
  ev "a click on a Button (keeps focus) leaves the selection" 'window { }
nivui {
    let name = "hello world"
    Panel(left, fixed size 420).show {
        let _t = TextBox(&name)
        let _b = Button(text(Text("Bold")))
    }
}' "NV_WIN_TEXT=1: key cmd+a | windowclick 20,30"
  ev "a click in the empty window DOES take the keyboard away" 'window { }
nivui {
    let name = "hello world"
    Panel(left, fixed size 420).show {
        let t = TextBox(&name)
    }
}' "NV_WIN_TEXT=1: key cmd+a | windowclick 600,400"
  echo "######## a few old words still right"
  one "TextBox with a wrong word shows all the new words" "$(BOX ', bogus')"
  ev "dark: find bar" "$(FIND ', find bar')" "NV_WIN_DARK=1" "NV_WIN_TEXT=1: key cmd+f | type one"
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/editor_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/editor_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
