# runtime_os - OS layer of nivui (window, buttons, panels, text, Mac integration)
Linux: only the dump (`NV_WIN_DUMP=1`). Mac: Cocoa (*_mac.m).
## Mac integration (B14): nvmac.c / nvmac.h / nvmac_mac.m / nvmac_none.c
- nvmac.c: portable state + rules (shortcut parser, menu plan, recent files, Document, queues of toast / notify / share) + the dump lines. Tested on Linux by tests/os/mac_integration_run.sh.
- nvmac_mac.m: the Cocoa part that only reads that state (menu bar, Dock, NSOpenPanel / NSSavePanel, drag-drop, NSCursor, share picker, Quick Look, toast panel, notifications, title dot). Written WITHOUT a compiler: first run on Mac = tools/build_os.sh.
- Hooks: nvwin_core.c calls nvm_sync / nvm_clear_events once per frame; nvwin_mac.m calls nvm_mac_window_made and nvm_mac_dock_extend.
- Words live in pkg/libs/ui/macwords.niv (UI_WORDS.md section 15).
# runtime_os - OS layer of nivui (window, buttons, panels, text, Mac integration)
Linux: only the dump (`NV_WIN_DUMP=1`). Mac: Cocoa (*_mac.m).
## Mac integration (B14): nvmac.c / nvmac.h / nvmac_mac.m / nvmac_none.c
- nvmac.c: portable state + rules (shortcut parser, menu plan, recent files, Document, queues of toast / notify / share) + the dump lines. Tested on Linux by tests/os/mac_integration_run.sh.
- nvmac_mac.m: the Cocoa part that only reads that state (menu bar, Dock, NSOpenPanel / NSSavePanel, drag-drop, NSCursor, share picker, Quick Look, toast panel, notifications, title dot). Written WITHOUT a compiler: first run on Mac = tools/build_os.sh.
- Hooks: nvwin_core.c calls nvm_sync / nvm_clear_events once per frame; nvwin_mac.m calls nvm_mac_window_made and nvm_mac_dock_extend.
- Words live in pkg/libs/ui/macwords.niv (UI_WORDS.md section 15).
## List / Tree / Table / Grid (B12): nvlist.c
- State per list id (selection bits, rename, right-click menu, drag reorder, sort, column widths, open folds); the words are in pkg/libs/ui/list.niv, tree.niv, table.niv. Plain C, no Obj-C: a Row is a Button. Hooks: nvb_scr_off_cur() (nvbtn.c) for the virtual list, nvl_begin_frame() once per frame, nvi_esc_raw() (nvinput.c).
## Terminal (B39): nvterm.c / nvterm.h / nvterm_mac.m
- nvterm.c: the whole engine, portable (Linux tests it): VT / ANSI parser (CSI, OSC, DCS, UTF-8, wide letters, DEC line drawing, colon colours), grid + scroll back ring, alt screen, scroll regions, selection, keys-to-bytes (arrows, F-keys, Ctrl letters, Alt = ESC), mouse reporting, bracketed paste, answers to the program (DSR / DA), the pty (`runtime/nvpty.h`, a static header because nvos.a is linked after nvrt.a), the `nv_term_*` calls of libs/ui/terminal.niv, the `NV_WIN_DUMP` lines. Up to 16 terminals.
- nvterm_mac.m: only draws the cells in one transparent NSView "nv.terminals", gives the cell size and the clipboard to the engine (hooks), turns the wheel into `nvterm_scroll`. Written WITHOUT a compiler. Keys / mouse come through nvinput.c.
- Test: `bash selfhost/pkg/tests/os/terminal_run.sh` (real shell in a pty) and `tests/os/term_test.c` (engine alone, 127 checks). Words: UI_WORDS.md section 18.
