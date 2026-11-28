/* nvmac.h - the Mac mel of the window layer (B14): native menu bar, Dock menu, open / save panels, recent files, drag and drop, full screen, cursor, share /
   Quick Look, toast / notification, Document (edited, autosave).
   nvmac.c        the same C everywhere (libc only): keeps the state, answers the nv_mac_* calls of libs/ui/macwords.niv, writes the test dump (NV_WIN_DUMP=1)
   nvmac_mac.m    the real Cocoa part (small)  - Mac          nvmac_none.c   says "needs a Mac" - other systems
   Words in Niv: libs/ui/macwords.niv (UI_WORDS.md section 14).  Test answers (only with NV_WIN_DUMP=1): see tests/os/mac_integration_run.sh.                     */
#ifndef NVMAC_H
#define NVMAC_H
#include <stddef.h>

#define NVM_ITEMS 200
#define NVM_PLAN  420

typedef struct NvmItem {
    char *menu;        /* "File" or "File/Open Recent" (up to 3 levels); "" for a Dock item */
    char *title;       /* "" for a separator */
    char *shortcut;    /* the text as written ("Cmd+S"), "" = none */
    char *arg;         /* Open Recent: the path of the file */
    int   kind;        /* 0 = item, 1 = separator, 2 = item with a tick */
    int   enabled, checked, clicked;
    unsigned key;      /* the key of the shortcut as a unicode scalar (arrows / F keys: the AppKit function key codes), 0 = none */
    int   mods;        /* 1 Cmd, 2 Shift, 4 Alt (Option), 8 Ctrl */
} NvmItem;

/* the menu bar as a flat plan (what the system part builds, what the dump prints): op 0 = a submenu starts (name), op 1 = an item (idx).  depth 0 = the menu bar itself. */
typedef struct NvmOp { int depth, op, idx; char name[96]; } NvmOp;

extern NvmItem nvm_menu[NVM_ITEMS];  extern int nvm_menu_n;
extern NvmItem nvm_dock[NVM_ITEMS];  extern int nvm_dock_n;
extern int  nvm_menu_ver, nvm_dock_ver;          /* grow when the SHAPE changed (new / removed item, title, shortcut, enabled, tick) - the system part rebuilds then */
extern int  nvm_dock_list, nvm_dock_newwin;      /* the Dock menu keeps the window list / New Window (default 1 / 1) */
extern char nvm_cursor[24];                      /* the cursor of this frame ("arrow" when the program did not ask) */
int  nvm_menu_plan(NvmOp *ops, int cap);          /* returns the number of ops */
int  nvm_shortcut_taken(unsigned key, int mods);  /* 1 = a program menu item has this shortcut (the system part then takes the key off its own item, e.g. Cmd+N of New Window) */

/* called by the core (nvwin_core.c) */
void nvm_clear_events(void);                      /* real run: before the events of a frame are taken: clicks / drops of the old frame end, cursor goes back to arrow */
void nvm_dump_begin_frame(int frame);             /* NV_WIN_DUMP: the frame starts; frame 2 gets the test answers (NV_MAC_MENU_CLICK ..) */
void nvm_dump(void *file);                        /* NV_WIN_DUMP: at the end, what the program asked of the Mac (nothing printed when it asked nothing) */
void nvm_sync(void);                              /* real run: after the body, before the events: the system part applies menus / Dock / cursor / full screen / toasts */

/* called by the system part (nvmac_mac.m) */
void nvm_menu_click(int idx);   void nvm_dock_click(int idx);
void nvm_drop_files(const char *joined);          /* paths joined with \n: the program sees them in the next frame */
void nvm_drop_text(const char *text);
void nvm_fullscreen_seen(int h, int on);
int  nvm_fullscreen_wanted(int h);                /* -1 = nothing asked, 0 / 1 = asked and not yet done */
void nvm_fullscreen_done(int h, int on);
int  nvm_toast_next(char *text, size_t cap, int *ms);       /* 1 = a toast waits to be shown */
int  nvm_notify_next(char *title, size_t tcap, char *body, size_t bcap);
int  nvm_share_next(int *is_file, char *what, size_t cap);
int  nvm_quicklook_next(char *path, size_t cap);
int  nvm_dragout_next(char *path, size_t cap);
int  nvm_doc_state(char **path, int *edited);       /* 1 = changed since the last time: the title bar dot / proxy icon */

/* what the system part must give (Mac: nvmac_mac.m; others: nvmac_none.c) */
void nvm_backend_sync(void);
int  nvm_backend_open_panel(const char *title, const char *types, int mode, char *out, size_t cap);   /* mode 0 file, 1 folder, 2 many files; paths joined by \n; 1 = chosen */
int  nvm_backend_save_panel(const char *title, const char *name, const char *types, char *out, size_t cap);
int  nvm_backend_alert(const char *title, const char *msg, const char *buttons, int style);   /* B13: buttons joined by \n (the last is the default); style 0 info, 1 critical, 2 warning; the number chosen, -1 = none */
void nvm_backend_note_recent(const char *path);   /* the Dock / system "recent documents" */

/* shared helpers */
int  nvm_parse_shortcut(const char *text, unsigned *key, int *mods, char *err, size_t errcap);
void nvm_shortcut_text(unsigned key, int mods, char *out, size_t cap);   /* the same shortcut written in one fixed way: Ctrl+Alt+Shift+Cmd+S */
#endif
