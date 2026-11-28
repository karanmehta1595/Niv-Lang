#!/bin/bash
# B14: the Mac mel as words: native menu bar (SMenuItem ..), Dock menu (SDockItem ..), open / save panels, recent files, Document (autosave), drag and drop, full screen,
# cursor, share / Quick Look, Toast / SNotify.  Right and wrong cases per word.
# usage: bash tests/os/mac_integration_run.sh   (result: ALL OK or the diff;  WRITE=1 writes mac_integration_expected.txt)
# NV_WIN_DUMP=1: no window opens; the OS layer (nvmac.c) runs the frames and says what the program asked of the Mac.  The answers of the person come from the environment:
#   NV_MAC_MENU_CLICK="File/Save;View/Zoom"  NV_MAC_DOCK_CLICK="Refresh"  NV_MAC_OPEN_PANEL="/a:/b"  NV_MAC_SAVE_PANEL="/x.txt"  NV_MAC_DROP_FILES="/a:/b"  NV_MAC_DROP_TEXT="abc"
#   NV_MAC_RECENT_FILE=<file> (where the recent files are kept)  NV_MAC_AUTOSAVE_DIR=<folder>.  The test clock is one second per frame; frame 2 gets the answers.
# What a script cannot judge (the real menu bar, Dock, panels, drag, toast) is in tests/os/gui/mac_integration_check.niv.
export NV_WIN_DARK=${NV_WIN_DARK:-0}
P=$(cd "$(dirname "$0")/../.." && pwd)
N=${NIVC:-$P/target/release/nivc}
export NIV_HOME=$P NO_COLOR=1
T=$(cd "$(mktemp -d)" && pwd -P)
HERE=$(cd "$(dirname "$0")" && pwd)
W=$T/w; mkdir -p $W
TOTAL=$(grep -c '^  \(one\|ev\|evp\|full\) "' "$0"); NUM=0; T0=$SECONDS
exec 3>&2
HEAD='window { title "Notes" }
nivui {
    Panel(center, color default).show {'
TAIL='    }
}'
# one "title" 'lines of the show body'          : a program with a window and one panel;  @T@ = the folder of the test
# ev  "title" "ENV='a b' ENV2=2" 'body'            : the same with test answers (shell words, quote what has spaces)
# evp "title" "ENV" 'shell that makes files in $T first' 'body'
# full "title" "ENV" 'the whole program'           : a program written out (state outside the panel, fn ...)
run_one() { ( cd $W && eval "env NV_MAC_RECENT_FILE=$W/recent.txt $1 NV_WIN_DUMP=1 '$N' run one.niv 2>&1"; echo "exit $?" ); }
sub() { printf '%s' "${1//@T@/$W}"; }
clean() { find $W -mindepth 1 ! -name one.niv -delete 2>/dev/null; }
one() { NUM=$((NUM+1)); clean; echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3; echo "== $1"; printf '%s\n%s\n%s\n' "$HEAD" "$(sub "$2")" "$TAIL" > $W/one.niv; run_one ""; }
ev() { NUM=$((NUM+1)); clean; echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3; echo "== $1 [$2]"; printf '%s\n%s\n%s\n' "$HEAD" "$(sub "$3")" "$TAIL" > $W/one.niv; run_one "$(sub "$2")"; }
evp() { NUM=$((NUM+1)); clean; echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3; echo "== $1 [$2]"; printf '%s\n%s\n%s\n' "$HEAD" "$(sub "$4")" "$TAIL" > $W/one.niv; ( cd $W && eval "$3" ); run_one "$(sub "$2")"; }
full() { NUM=$((NUM+1)); clean; echo "[$NUM/$TOTAL] $1  ($((SECONDS-T0))s)" >&3; echo "== $1 [$2]"; printf '%s\n' "$(sub "$3")" > $W/one.niv; run_one "$(sub "$2")"; }
{
  echo "######## right cases: menu bar"
  one "one menu item with a shortcut" '        SMenuItem("File", "Save", "Cmd+S")'
  one "items of two menus, in the order written" '        SMenuItem("File", "New", "Cmd+N")
        SMenuItem("Edit", "Find", "Cmd+F")
        SMenuItem("File", "Close", "Cmd+W")'
  one "separator, and the same separator is not made again every frame" '        SMenuItem("File", "Open", "Cmd+O")
        SMenuSeparator("File")
        SMenuItem("File", "Save", "Cmd+S")
        SMenuSeparator("File")
        SMenuItem("File", "Quit it", "")'
  one "a submenu, two levels" '        SMenuItem("File", "Print", "Cmd+P")
        SMenuItem("File/Export", "As PDF", "")
        SMenuItem("File/Export", "As Text", "")
        SMenuItem("File", "Close", "Cmd+W")'
  one "a submenu, three levels" '        SMenuItem("File/Export/Image", "PNG", "")'
  one "no shortcut = empty text" '        SMenuItem("Tools", "Clean up", "")'
  one "SMenuTick ticked and not ticked" '        let on = true
        SMenuTick("View", "Show Sidebar", "Cmd+Alt+S", on)
        SMenuTick("View", "Show Ruler", "", false)'
  one "SMenuItemIf grey item" '        SMenuItemIf("File", "Save", "Cmd+S", false)
        SMenuItemIf("File", "Open", "Cmd+O", true)'
  ev "click File/Save (frame 2)" "NV_MAC_MENU_CLICK=File/Save" '        if SMenuItem("File", "Save", "Cmd+S").clicked { Toast("saved") }
        if SMenuItem("File", "Open", "Cmd+O").clicked { Toast("opened") }'
  ev "two clicks in one frame" "NV_MAC_MENU_CLICK='File/Save;View/Zoom'" '        if SMenuItem("File", "Save", "Cmd+S").clicked { Toast("saved") }
        if SMenuItem("View", "Zoom", "Cmd+Alt+Z").clicked { Toast("zoomed") }'
  full "a click is seen in ONE frame only" "NV_MAC_MENU_CLICK=File/Save NV_WIN_FRAMES=5" 'window { title "Notes" }
nivui {
    Panel(center, color default).show {
        let c = SMenuItem("File", "Save", "Cmd+S")
        print("clicked {c.clicked}")
    }
}'
  ev "click of a grey item does nothing" "NV_MAC_MENU_CLICK=File/Save" '        if SMenuItemIf("File", "Save", "Cmd+S", false).clicked { Toast("WRONG") }'
  full "tick follows a variable that changes" "NV_WIN_FRAMES=3" 'window { title "Notes" }
nivui {
    let n = 0
    Panel(center, color default).show {
        n += 1
        SMenuTick("View", "Sidebar", "", n == 1)
        print("frame {n}")
    }
}'
  one "SMenuEnable after the item is made" '        SMenuItem("File", "Save", "Cmd+S")
        SMenuEnable("File", "Save", false)'
  one "SMenuRemove" '        SMenuItem("File", "Save", "Cmd+S")
        SMenuItem("File", "Open", "Cmd+O")
        SMenuRemove("File", "Save")'
  full "menu item written in another fn" "NV_WIN_FRAMES=1" 'fn menus() {
    SMenuItem("File", "Save", "Cmd+S")
}
window { title "Notes" }
nivui {
    Panel(center, color default).show {
        menus()
    }
}'
  one "the same item written twice in a frame is one item" '        SMenuItem("File", "Save", "Cmd+S")
        SMenuItem("File", "Save", "Cmd+S")'
  echo "######## right cases: shortcut spellings"
  one "lower case words and Option / Control / Command" '        SMenuItem("K", "a", "cmd+shift+s")
        SMenuItem("K", "b", "Command+Option+W")
        SMenuItem("K", "c", "Control+Cmd+G")
        SMenuItem("K", "d", "Ctrl+Alt+Shift+Cmd+X")'
  one "function keys and arrows and named keys" '        SMenuItem("K", "f5", "F5")
        SMenuItem("K", "f12", "Shift+F12")
        SMenuItem("K", "left", "Cmd+Left")
        SMenuItem("K", "pgdn", "Alt+PageDown")
        SMenuItem("K", "ret", "Cmd+Return")
        SMenuItem("K", "esc", "Cmd+Esc")
        SMenuItem("K", "space", "Ctrl+Space")
        SMenuItem("K", "del", "Cmd+Delete")
        SMenuItem("K", "tab", "Ctrl+Tab")'
  one "punctuation keys" '        SMenuItem("K", "prefs", "Cmd+,")
        SMenuItem("K", "plus", "Cmd++")
        SMenuItem("K", "minus", "Cmd+-")
        SMenuItem("K", "slash", "Cmd+/")'
  one "digits" '        SMenuItem("K", "one", "Cmd+1")
        SMenuItem("K", "zero", "Cmd+0")'
  echo "######## right cases: Dock menu"
  one "Dock items and a separator" '        SDockItem("Refresh all")
        SDockSeparator()
        SDockItem("Pause")'
  ev "click a Dock item" "NV_MAC_DOCK_CLICK=Pause" '        if SDockItem("Refresh all").clicked { Toast("WRONG") }
        if SDockItem("Pause").clicked { Toast("paused") }'
  one "Dock without New Window and without the window list" '        SDockOptions(false, false)'
  one "Dock without New Window, list kept" '        SDockOptions(true, false)'
  echo "######## right cases: panels and recent files"
  ev "open panel answered" "NV_MAC_OPEN_PANEL=/tmp/a.niv" '        let p = SOpenPanel("Open a file", "niv, .TXT")
        print("chosen: {p}")'
  ev "open panel cancelled" "NV_MAC_OPEN_PANEL=" '        let p = SOpenPanel("Open", "")
        if p == "" { print("cancelled") }'
  ev "open folder panel" "NV_MAC_OPEN_PANEL=/tmp/proj" '        let p = SOpenFolderPanel("Choose a project folder")
        print("folder: {p}")'
  ev "open many files, two answers" "NV_MAC_OPEN_PANEL=/tmp/a:/tmp/b" '        let p = SOpenPanelMany("Pick", "png")
        print("paths: {p}")'
  ev "open (one file) takes the first answer" "NV_MAC_OPEN_PANEL=/tmp/a:/tmp/b" '        let p = SOpenPanel("Pick", "")
        print("first only: {p}")'
  ev "save panel answered" "NV_MAC_SAVE_PANEL=/tmp/out.txt" '        let p = SSavePanel("Save as", "note.txt", "txt")
        print("save to: {p}")'
  ev "save panel cancelled" "NV_MAC_SAVE_PANEL=" '        let p = SSavePanel("Save", "x", "")
        print("save to: [{p}]")'
  evp "recent_add newest first, repeated file moves to the top" "NV_WIN_FRAMES=1" ': ' '        recent_add("/tmp/a.txt")
        recent_add("/tmp/b.txt")
        recent_add("/tmp/a.txt")
        print("count {recent_count()}")
        print("list {recent_files()}")'
  evp "recent keeps 10" "NV_WIN_FRAMES=1" ': ' '        let i = 0
        while i < 13 {
            recent_add("/tmp/f{i}.txt")
            i += 1
        }
        print("count {recent_count()}")'
  evp "recent_clear and recent_remove" "NV_WIN_FRAMES=1" ': ' '        recent_add("/tmp/a.txt")
        recent_add("/tmp/b.txt")
        recent_remove("/tmp/a.txt")
        print("after remove {recent_count()}")
        recent_clear()
        print("after clear {recent_count()}")'
  evp "recent files are kept between runs (file made first)" "NV_WIN_FRAMES=1" 'printf "/tmp/old1.txt\n/tmp/old2.txt\n" > $W/recent.txt' '        print("count {recent_count()}")
        recent_add("/tmp/new.txt")
        print("list {recent_files()}")'
  evp "File > Open Recent menu lists the files, newest first" "NV_WIN_FRAMES=1" 'printf "/tmp/x/one.txt\n/tmp/x/two.txt\n" > $W/recent.txt' '        SMenuItem("File", "Open...", "Cmd+O")
        SOpenRecentMenu("File")
        SMenuItem("File", "Close", "Cmd+W")'
  evp "File > Open Recent with no files: only Clear Menu (grey)" "NV_WIN_FRAMES=1" ': ' '        SOpenRecentMenu("File")'
  evp "click a recent file in the menu" "NV_MAC_MENU_CLICK='File/Open Recent/two.txt'" 'printf "/tmp/x/one.txt\n/tmp/x/two.txt\n" > $W/recent.txt' '        let r = SOpenRecentMenu("File")
        if r != "" { print("open {r}") }'
  evp "click Clear Menu empties the list" "NV_MAC_MENU_CLICK='File/Open Recent/Clear Menu'" 'printf "/tmp/x/one.txt\n" > $W/recent.txt' '        SOpenRecentMenu("File")
        print("count {recent_count()}")'
  echo "######## right cases: Document"
  evp "document_open reads the file, title, not edited" "NV_WIN_FRAMES=1" 'printf "hello\n" > $W/a.txt' '        let ok = document_open("@T@/a.txt")
        print("opened {ok} title {document_title()} edited {document_edited()}")
        print("text [{document_text()}]")'
  evp "document_set_text marks it edited, same text does not" "NV_WIN_FRAMES=1" 'printf "hello" > $W/a.txt' '        document_open("@T@/a.txt")
        document_set_text("hello")
        print("same text: edited {document_edited()}")
        document_set_text("hello world")
        print("changed: edited {document_edited()}")'
  evp "document_save writes the file and clears edited" "NV_WIN_FRAMES=1" 'printf "old" > $W/a.txt' '        document_open("@T@/a.txt")
        document_set_text("new text")
        let ok = document_save()
        print("saved {ok} edited {document_edited()}")'
  evp "a new document has no path: document_save says false, document_save_as works" "NV_WIN_FRAMES=1" ': ' '        document_new()
        document_set_text("abc")
        print("save without path: {document_save()}  title {document_title()}")
        let ok = document_save_as("@T@/made.txt")
        print("save as {ok}  title {document_title()}  edited {document_edited()}")'
  evp "document_save_with_panel asks the panel when there is no path" "NV_MAC_SAVE_PANEL=@T@/p.txt" ': ' '        document_new()
        document_set_text("zz")
        print("saved {document_save_with_panel()}")'
  full "autosave to the path of the document every 2 seconds" "NV_WIN_FRAMES=6" 'window { title "Notes" }
nivui {
    let started = false
    Panel(center, color default).show {
        if not started {
            let _f = files.write("@T@/a.txt", "x")
            document_open("@T@/a.txt")
            document_autosave(2)
            started = true
        }
        document_set_text("typed")
        print("edited {document_edited()}")
    }
}'
  full "autosave of a document with no path goes to a recovery file" "NV_WIN_FRAMES=4 NV_MAC_AUTOSAVE_DIR=@T@/auto" 'window { title "Notes" }
nivui {
    let started = false
    Panel(center, color default).show {
        if not started { document_autosave(1) started = true }
        document_set_text("typed")
        print("edited {document_edited()}")
    }
}'
  full "autosave off (-1) keeps it edited" "NV_WIN_FRAMES=5" 'window { title "Notes" }
nivui {
    let started = false
    Panel(center, color default).show {
        if not started {
            let _f = files.write("@T@/a.txt", "x")
            document_open("@T@/a.txt")
            document_autosave(-1)
            started = true
        }
        document_set_text("typed")
        print("edited {document_edited()}")
    }
}'
  evp "SDocumentMenu: Open... then Save" "NV_MAC_MENU_CLICK='File/Open...;File/Save' NV_MAC_OPEN_PANEL=@T@/a.txt" 'printf "first" > $W/a.txt' '        if SDocumentMenu("File") { print("changed, title {document_title()}") }'
  evp "SDocumentMenu: Save As..." "NV_MAC_MENU_CLICK='File/Save As...' NV_MAC_SAVE_PANEL=@T@/b.txt" ': ' '        document_new()
        document_set_text("some")
        if SDocumentMenu("File") { print("saved as {document_path()}") }'
  evp "SDocumentMenu draws Open, Open Recent, Save, Save As" "NV_WIN_FRAMES=1" ': ' '        SDocumentMenu("File")'
  echo "######## right cases: drag and drop"
  ev "files dropped (frame 2 only)" "NV_MAC_DROP_FILES=/tmp/a.png:/tmp/b.png NV_WIN_FRAMES=4" '        let n = drop_count()
        if n > 0 { print("dropped {n}: {dropped_files()}") }'
  ev "text dropped" "NV_MAC_DROP_TEXT=hello" '        if dropped_text() != "" { print("text [{dropped_text()}]") }'
  ev "nothing dropped" "NV_WIN_FRAMES=2" '        print("count {drop_count()} [{dropped_files()}] [{dropped_text()}]")'
  evp "drag_out_file of a real file" "NV_WIN_FRAMES=1" 'printf "x" > $W/a.txt' '        drag_out_file("@T@/a.txt")'
  echo "######## right cases: full screen, cursor, share, toast, notification"
  one "fullscreen_on" '        fullscreen_on()
        print("is full screen {window_is_fullscreen()}")'
  one "fullscreen_toggle twice" '        fullscreen_toggle()
        fullscreen_toggle()
        print("is full screen {window_is_fullscreen()}")'
  one "fullscreen_off when it is not on says nothing" '        fullscreen_off()
        print("is full screen {window_is_fullscreen()}")'
  one "set_cursor hand" '        set_cursor("hand")'
  one "every cursor name" '        set_cursor("arrow")
        set_cursor("text")
        set_cursor("grab")
        set_cursor("grabbing")
        set_cursor("crosshair")
        set_cursor("not_allowed")
        set_cursor("resize_left_right")
        set_cursor("resize_up_down")
        set_cursor("resize_left")
        set_cursor("resize_right")
        set_cursor("resize_up")
        set_cursor("resize_down")
        set_cursor("hidden")'
  full "the cursor goes back to arrow when the program does not ask again" "NV_WIN_FRAMES=3" 'window { title "Notes" }
nivui {
    let n = 0
    Panel(center, color default).show {
        n += 1
        if n == 1 { set_cursor("hand") }
        if n == 3 { Toast("frame three") }
    }
}'
  one "Toast and ToastFor" '        Toast("Saved")
        ToastFor("Copied to the clipboard", 4.0)'
  one "SNotify" '        SNotify("Download", "3 files are ready")
        SNotify("Done", "")'
  evp "SShare text, SShareFile, SQuickLook" "NV_WIN_FRAMES=1" 'printf "x" > $W/a.txt' '        SShare("hello")
        SShareFile("@T@/a.txt")
        SQuickLook("@T@/a.txt")'
  ev "light and dark: the Mac words do not change with the theme" "NV_WIN_DARK=1" '        SMenuItem("File", "Save", "Cmd+S")
        Toast("dark")'
  echo "######## wrong cases"
  one "empty menu name" '        SMenuItem("", "Save", "Cmd+S")'
  one "empty part in the menu path" '        SMenuItem("File//Export", "x", "")'
  one "menu path with an empty last part" '        SMenuItem("File/", "x", "")'
  one "four levels of submenus" '        SMenuItem("A/B/C/D", "x", "")'
  one "the Window menu is the system's" '        SMenuItem("Window", "Mine", "")'
  one "a submenu of the Window menu" '        SMenuItem("Window/More", "Mine", "")'
  one "item without a title" '        SMenuItem("File", "", "Cmd+S")'
  one "title with a new line" '        SMenuItem("File", "a
b", "")'
  one "shortcut: empty part" '        SMenuItem("File", "x", "Cmd++S")'
  one "shortcut: no key" '        SMenuItem("File", "x", "Cmd+Shift")'
  one "shortcut: two keys" '        SMenuItem("File", "x", "Cmd+A+B")'
  one "shortcut: unknown key name" '        SMenuItem("File", "x", "Cmd+Banana")'
  one "shortcut: a bare letter would take the typing" '        SMenuItem("File", "x", "S")'
  one "shortcut: Shift alone is not enough" '        SMenuItem("File", "x", "Shift+S")'
  one "shortcut: Cmd twice" '        SMenuItem("File", "x", "Cmd+Cmd+S")'
  one "shortcut: F13 does not exist" '        SMenuItem("File", "x", "F13")'
  one "shortcut used by two items" '        SMenuItem("File", "Save", "Cmd+S")
        SMenuItem("File", "Store", "cmd+s")'
  one "shortcut kept by the system: Quit" '        SMenuItem("File", "Leave", "Cmd+Q")'
  one "shortcut kept by the system: Hide" '        SMenuItem("File", "Away", "Cmd+H")'
  one "shortcut kept by the system: Minimize" '        SMenuItem("File", "Small", "Cmd+M")'
  one "SMenuEnable of an item that is not there" '        SMenuEnable("File", "Ghost", false)'
  one "SOpenRecentMenu with an empty menu" '        SOpenRecentMenu("")'
  ev "test answer: a menu item that does not exist" "NV_MAC_MENU_CLICK=File/Ghost" '        SMenuItem("File", "Save", "Cmd+S")'
  one "Dock item without a title" '        SDockItem("")'
  one "cursor name that is not known" '        set_cursor("pointy")'
  one "open panel: a type with a wrong letter" '        SOpenPanel("Open", "ni*v")'
  one "save panel: a type with a dot in the middle" '        SSavePanel("Save", "a", "tar.gz")'
  one "Toast without a text" '        Toast("")'
  one "ToastFor too short" '        ToastFor("x", 0.1)'
  one "ToastFor too long" '        ToastFor("x", 120.0)'
  one "SNotify without a title" '        SNotify("", "body")'
  one "SShare without a text" '        SShare("")'
  one "SShareFile of a file that is not there" '        SShareFile("/no/such/file.txt")'
  one "SQuickLook of a file that is not there" '        SQuickLook("/no/such/file.txt")'
  one "drag_out_file of a file that is not there" '        drag_out_file("/no/such/file.txt")'
  one "drag_out_file with no path" '        drag_out_file("")'
  one "document_autosave too big" '        document_autosave(100000)'
  one "document_autosave below -1" '        document_autosave(-5)'
  one "document_save_as with no path" '        document_new()
        document_save_as("")'
  one "document_open of a file that is not there gives false" '        let ok = document_open("/no/such/file.txt")
        print("opened {ok}")'
  one "recent_add with no path" '        recent_add("")'
  one "SOpenRecentMenu name too long" '        SOpenRecentMenu("xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx")'
  one "shortcut kept by the system: Full Screen" '        SMenuItem("View", "Big", "Ctrl+Cmd+F")'
  one "shortcut: a lonely plus" '        SMenuItem("View", "x", "Cmd+")'
} 2>&1 | sed 's#'"$T"'#TMP#g' > $T/out.txt
if [ -n "$WRITE" ]; then cp $T/out.txt "$HERE/mac_integration_expected.txt"; echo "written"; exit 0; fi
if diff "$HERE/mac_integration_expected.txt" $T/out.txt > $T/diff.txt; then echo "ALL OK"; else cat $T/diff.txt | head -60; fi
rm -rf "$T"
