/* nvmac.c - the Mac mel (B14), the part that is the same everywhere.  See nvmac.h and UI_WORDS.md section 14.
   The words are Niv functions (libs/ui/macwords.niv) that call the nv_mac_* functions here with  __c_mac_*(..) .  This file keeps what the program asked for
   (menu items, Dock items, recent files, the Document, toasts ...) and answers; the system part (nvmac_mac.m) shows it.  With NV_WIN_DUMP=1 nothing is shown:
   the frames run, the test answers come from the environment (NV_MAC_*), and at the end the dump says what the program asked of the Mac.                      */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <ctype.h>
#include <time.h>
#include <errno.h>
#include <sys/stat.h>
#include "nvwin.h"
#include "nvmac.h"

NvmItem nvm_menu[NVM_ITEMS]; int nvm_menu_n = 0;
NvmItem nvm_dock[NVM_ITEMS]; int nvm_dock_n = 0;
int  nvm_menu_ver = 0, nvm_dock_ver = 0;
int  nvm_dock_list = 1, nvm_dock_newwin = 1;
char nvm_cursor[24] = "arrow";

static int  used = 0;                 /* the program asked something of the Mac: the dump has something to say */
static int  dump_frame = 0;
static int  pos_counter = 0;
static int  item_pos[NVM_ITEMS], item_rank[NVM_ITEMS];     /* menu: order of declaration / sort key inside its menu (recent files come first) */
static char logbuf[16384]; static size_t loglen = 0;

static char *dup_s(const char *s) { size_t n = strlen(s ? s : ""); char *r = (char *)malloc(n + 1); memcpy(r, s ? s : "", n); r[n] = 0; return r; }
static int dumping(void) { return getenv("NV_WIN_DUMP") != NULL; }
static void nvm_fatal(const char *fmt, ...) {
    va_list ap; fflush(stdout);
    fprintf(stderr, "mac: ");
    va_start(ap, fmt); vfprintf(stderr, fmt, ap); va_end(ap);
    fprintf(stderr, "\n"); exit(1);
}
static void nvm_log(const char *fmt, ...) {
    if (loglen + 600 >= sizeof logbuf) return;
    va_list ap; va_start(ap, fmt);
    int n = vsnprintf(logbuf + loglen, sizeof logbuf - loglen - 2, fmt, ap); va_end(ap);
    if (n > 0) { loglen += (size_t)n; logbuf[loglen++] = '\n'; logbuf[loglen] = 0; }
}
static const char *envs(const char *name) { const char *e = getenv(name); return e ? e : NULL; }
static long now_s(void) { return dumping() ? (long)dump_frame : (long)time(NULL); }   /* the test clock: one second per frame */

/* ======================================================= shortcuts ====================================================================================== */
typedef struct { const char *name; unsigned key; } NvmKey;
static const NvmKey named_keys[] = {
    {"return", 0x0D}, {"enter", 0x0D}, {"escape", 0x1B}, {"esc", 0x1B}, {"space", 0x20}, {"tab", 0x09}, {"delete", 0x7F}, {"backspace", 0x7F}, {"forwarddelete", 0xF728},
    {"up", 0xF700}, {"down", 0xF701}, {"left", 0xF702}, {"right", 0xF703}, {"home", 0xF729}, {"end", 0xF72B}, {"pageup", 0xF72C}, {"pagedown", 0xF72D},
    {"comma", ','}, {"period", '.'}, {"slash", '/'}, {"minus", '-'}, {"equals", '='}, {"plus", '+'}, {NULL, 0}
};
static const char *shortcut_help = "a shortcut is written like  Cmd+S  Cmd+Shift+S  Cmd+Alt+W  Ctrl+Cmd+F  F5  Cmd+Left  (words: Cmd, Shift, Alt, Ctrl; keys: a-z 0-9 , . / - = Return Esc Space Tab Delete Up Down Left Right Home End PageUp PageDown F1-F12)";

static void lower_trim(const char *s, char *out, size_t cap) {
    while (*s == ' ') s++;
    size_t n = strlen(s); while (n > 0 && s[n - 1] == ' ') n--;
    if (n >= cap) n = cap - 1;
    for (size_t i = 0; i < n; i++) out[i] = (char)tolower((unsigned char)s[i]);
    out[n] = 0;
}

int nvm_parse_shortcut(const char *text, unsigned *key, int *mods, char *err, size_t ec) {
    *key = 0; *mods = 0;
    if (!text || !*text) { snprintf(err, ec, "an empty shortcut"); return 0; }
    char buf[96]; snprintf(buf, sizeof buf, "%s", text);
    char *parts[8]; int np = 0;
    size_t bl = strlen(buf);
    int plus_key = 0;                                   /* "Cmd++" = Cmd and the plus key */
    if (bl >= 2 && buf[bl - 1] == '+' && buf[bl - 2] == '+') { plus_key = 1; buf[bl - 1] = 0; buf[bl - 2] = 0; if (bl == 2) buf[0] = 0; }
    char *p = buf;
    if (buf[0] || !plus_key) for (;;) {
        char *q = strchr(p, '+');
        if (q) *q = 0;
        if (np >= 7) { snprintf(err, ec, "too many parts in the shortcut \"%s\"", text); return 0; }
        parts[np++] = p;
        if (!q) break;
        p = q + 1;
    }
    if (plus_key) parts[np++] = (char *)"plus";
    int have_key = 0;
    for (int i = 0; i < np; i++) {
        char w[40]; lower_trim(parts[i], w, sizeof w);
        if (!w[0]) { snprintf(err, ec, "the shortcut \"%s\" has an empty part", text); return 0; }
        int m = 0;
        if (!strcmp(w, "cmd") || !strcmp(w, "command")) m = 1;
        else if (!strcmp(w, "shift")) m = 2;
        else if (!strcmp(w, "alt") || !strcmp(w, "option") || !strcmp(w, "opt")) m = 4;
        else if (!strcmp(w, "ctrl") || !strcmp(w, "control")) m = 8;
        if (m) { if (*mods & m) { snprintf(err, ec, "\"%s\" is written twice in the shortcut \"%s\"", parts[i], text); return 0; } *mods |= m; continue; }
        if (have_key) { snprintf(err, ec, "the shortcut \"%s\" has two keys (%s)", text, parts[i]); return 0; }
        unsigned k = 0;
        if (strlen(w) == 1 && (isalnum((unsigned char)w[0]) || strchr(",./-=;'[]`\\", w[0]))) k = (unsigned)w[0];
        else if (w[0] == 'f' && isdigit((unsigned char)w[1])) { int n = atoi(w + 1); if (n >= 1 && n <= 12 && strlen(w) <= 3) k = 0xF704u + (unsigned)(n - 1); }
        if (!k) for (const NvmKey *nk = named_keys; nk->name; nk++) if (!strcmp(nk->name, w)) { k = nk->key; break; }
        if (!k) { snprintf(err, ec, "\"%s\" is not a key name in the shortcut \"%s\"", parts[i], text); return 0; }
        *key = k; have_key = 1;
    }
    if (!have_key) { snprintf(err, ec, "the shortcut \"%s\" has no key (only Cmd / Shift / Alt / Ctrl)", text); return 0; }
    int fkey = (*key >= 0xF704 && *key <= 0xF70F);
    if (!(*mods & (1 | 4 | 8)) && !fkey) { snprintf(err, ec, "the shortcut \"%s\" needs Cmd, Alt or Ctrl (a bare key would take the letters the person types; only F1-F12 may stand alone)", text); return 0; }
    return 1;
}

void nvm_shortcut_text(unsigned key, int mods, char *out, size_t cap) {
    static const struct { unsigned key; const char *name; } show[] = {
        {0x0D, "Return"}, {0x1B, "Esc"}, {0x20, "Space"}, {0x09, "Tab"}, {0x7F, "Delete"}, {0xF728, "ForwardDelete"}, {0xF700, "Up"}, {0xF701, "Down"}, {0xF702, "Left"},
        {0xF703, "Right"}, {0xF729, "Home"}, {0xF72B, "End"}, {0xF72C, "PageUp"}, {0xF72D, "PageDown"}, {0, NULL}};
    char k[24]; k[0] = 0;
    if (key >= 0xF704 && key <= 0xF70F) snprintf(k, sizeof k, "F%u", key - 0xF704u + 1);
    else {
        for (int i = 0; show[i].name; i++) if (show[i].key == key) { snprintf(k, sizeof k, "%s", show[i].name); break; }
        if (!k[0]) { if (key < 128) snprintf(k, sizeof k, "%c", toupper((int)key)); else snprintf(k, sizeof k, "U+%04X", key); }
    }
    snprintf(out, cap, "%s%s%s%s%s", (mods & 8) ? "Ctrl+" : "", (mods & 4) ? "Alt+" : "", (mods & 2) ? "Shift+" : "", (mods & 1) ? "Cmd+" : "", k);
}

/* the shortcuts the system keeps for itself: they cannot be given to a menu item of the program */
static const char *reserved_shortcut(unsigned key, int mods) {
    if (mods == 1 && key == 'q') return "Quit (the app menu)";
    if (mods == 1 && key == 'h') return "Hide (the app menu)";
    if (mods == 5 && key == 'h') return "Hide Others (the app menu)";
    if (mods == 1 && key == 'm') return "Minimize (the Window menu)";
    if (mods == 9 && key == 'f') return "Full Screen (the system)";
    return NULL;
}

int nvm_shortcut_taken(unsigned key, int mods) {
    for (int i = 0; i < nvm_menu_n; i++) if (nvm_menu[i].key == key && nvm_menu[i].mods == mods && nvm_menu[i].kind != 1) return 1;
    return 0;
}

/* ======================================================= menu path ====================================================================================== */
static void check_path(const char *menu, const char *what) {
    if (!menu || !*menu) nvm_fatal("%s: the menu name is empty - write the menu like \"File\" (a submenu like \"File/Open Recent\")", what);
    int depth = 1; size_t seg = 0;
    for (const char *c = menu; ; c++) {
        if (*c == '/' || *c == 0) {
            if (seg == 0) nvm_fatal("%s(\"%s\"): the menu path has an empty part - write it like \"File\" or \"File/Open Recent\"", what, menu);
            seg = 0; if (*c == 0) break; depth++;
        } else seg++;
    }
    if (depth > 3) nvm_fatal("%s(\"%s\"): a menu can hold submenus only 3 levels deep (\"File/Export/Image\")", what, menu);
    if (!strncmp(menu, "Window", 6) && (menu[6] == 0 || menu[6] == '/')) nvm_fatal("%s(\"%s\"): the Window menu is made by the system (New Window, Minimize, Zoom, the list of the windows) - give your menu another name", what, menu);
}

static int find_item(NvmItem *arr, int n, const char *menu, int kind, const char *title, const char *arg) {
    for (int i = 0; i < n; i++) {
        if (strcmp(arr[i].menu, menu) != 0) continue;
        if (arg && *arg) { if (arr[i].arg && !strcmp(arr[i].arg, arg)) return i; continue; }
        if (kind == 1 || arr[i].kind == 1) { if (kind == 1 && arr[i].kind == 1 && arr[i].arg && title && !strcmp(arr[i].arg, title)) return i; continue; }
        if (arr[i].kind != 3 && !strcmp(arr[i].title, title)) return i;
    }
    return -1;
}

/* the per-frame count of separators of each menu: the 1st separator written in "File" is always the same one */
static struct { char *menu; int n; } sepc[40]; static int nsep = 0;
static int sep_index(const char *menu) {
    for (int i = 0; i < nsep; i++) if (!strcmp(sepc[i].menu, menu)) return sepc[i].n++;
    if (nsep < 40) { sepc[nsep].menu = dup_s(menu); sepc[nsep].n = 1; nsep++; }
    return 0;
}
static void reset_seps(void) { for (int i = 0; i < nsep; i++) sepc[i].n = 0; }

static int add_item(NvmItem *arr, int *n, int *ver, const char *menu, int kind, const char *title, const char *shortcut, const char *arg, int enabled, int checked, int rank) {
    if (*n >= NVM_ITEMS) nvm_fatal("too many menu items (at most %d)", NVM_ITEMS);
    NvmItem *it = &arr[*n];
    memset(it, 0, sizeof *it);
    it->menu = dup_s(menu); it->title = dup_s(title); it->shortcut = dup_s(shortcut); it->arg = dup_s(arg);
    it->kind = kind; it->enabled = enabled; it->checked = checked;
    if (shortcut && *shortcut) {
        char err[240];
        if (!nvm_parse_shortcut(shortcut, &it->key, &it->mods, err, sizeof err)) nvm_fatal("menu item \"%s\": %s.  %s", title, err, shortcut_help);
    }
    if (arr == nvm_menu) { item_pos[*n] = ++pos_counter; item_rank[*n] = rank > 0 ? rank : pos_counter; }
    (*n)++; (*ver)++;
    return *n - 1;
}

static void shortcut_conflict_check(int self, const char *menu, const char *title) {
    NvmItem *me = &nvm_menu[self];
    if (!me->key) return;
    const char *r = reserved_shortcut(me->key, me->mods);
    char buf[64]; nvm_shortcut_text(me->key, me->mods, buf, sizeof buf);
    if (r) nvm_fatal("menu item \"%s/%s\": %s is kept by the system for %s - choose another shortcut", menu, title, buf, r);
    for (int i = 0; i < nvm_menu_n; i++) if (i != self && nvm_menu[i].kind != 1 && nvm_menu[i].key == me->key && nvm_menu[i].mods == me->mods)
        nvm_fatal("menu item \"%s/%s\": the shortcut %s is already used by \"%s/%s\" - one shortcut can do only one thing", menu, title, buf, nvm_menu[i].menu, nvm_menu[i].title);
}

/* the menu item: written every frame, made the first time, gives 1 in the frame after the person chose it.  kind 0 item, 2 item with a tick */
long nv_mac_menu_item(const char *menu, const char *title, const char *shortcut, long kind, long enabled, long checked) {
    used = 1;
    check_path(menu, "SMenuItem");
    if (kind == 1) {
        int k = sep_index(menu); char nm[16]; snprintf(nm, sizeof nm, "#%d", k);
        int i = find_item(nvm_menu, nvm_menu_n, menu, 1, nm, NULL);
        if (i < 0) add_item(nvm_menu, &nvm_menu_n, &nvm_menu_ver, menu, 1, "", "", nm, 1, 0, 0);
        return 0;
    }
    if (!title || !*title) nvm_fatal("SMenuItem(\"%s\", ..): the item has no title - write SMenuItem(\"File\", \"Save\", \"Cmd+S\")", menu);
    if (strchr(title, '\n')) nvm_fatal("SMenuItem(\"%s\", \"..\"): a title is one line", menu);
    int i = find_item(nvm_menu, nvm_menu_n, menu, 0, title, NULL);
    int sh = shortcut && *shortcut;
    if (i < 0) {
        i = add_item(nvm_menu, &nvm_menu_n, &nvm_menu_ver, menu, (int)kind, title, shortcut ? shortcut : "", "", enabled != 0, checked != 0, 0);
        shortcut_conflict_check(i, menu, title);
    } else {
        NvmItem *it = &nvm_menu[i];
        if (strcmp(it->shortcut, sh ? shortcut : "") != 0) {
            unsigned k2 = 0; int m2 = 0; char err[240];
            if (sh && !nvm_parse_shortcut(shortcut, &k2, &m2, err, sizeof err)) nvm_fatal("menu item \"%s\": %s.  %s", title, err, shortcut_help);
            free(it->shortcut); it->shortcut = dup_s(sh ? shortcut : ""); it->key = k2; it->mods = m2; nvm_menu_ver++;
            shortcut_conflict_check(i, menu, title);
        }
        if (it->enabled != (enabled != 0)) { it->enabled = enabled != 0; nvm_menu_ver++; }
        if (kind == 2 && it->checked != (checked != 0)) { it->checked = checked != 0; nvm_menu_ver++; }
        if (it->kind != (int)kind) { it->kind = (int)kind; nvm_menu_ver++; }
    }
    return nvm_menu[i].clicked ? 1 : 0;
}
long nv_mac_menu_enable(const char *menu, const char *title, long on) {
    used = 1; int i = find_item(nvm_menu, nvm_menu_n, menu, 0, title, NULL);
    if (i < 0) nvm_fatal("SMenuEnable(\"%s\", \"%s\"): there is no such item (it is made by the first SMenuItem(\"%s\", \"%s\", ..))", menu, title, menu, title);
    if (nvm_menu[i].enabled != (on != 0)) { nvm_menu[i].enabled = on != 0; nvm_menu_ver++; }
    return 0;
}
long nv_mac_menu_tick(const char *menu, const char *title, long on) {
    used = 1; int i = find_item(nvm_menu, nvm_menu_n, menu, 0, title, NULL);
    if (i < 0) nvm_fatal("SMenuTick(\"%s\", \"%s\"): there is no such item (it is made by the first SMenuItem(\"%s\", \"%s\", ..))", menu, title, menu, title);
    nvm_menu[i].kind = 2;
    if (nvm_menu[i].checked != (on != 0)) { nvm_menu[i].checked = on != 0; nvm_menu_ver++; }
    return 0;
}
static void remove_at(NvmItem *arr, int *n, int *ver, int i) {
    free(arr[i].menu); free(arr[i].title); free(arr[i].shortcut); free(arr[i].arg);
    for (int j = i; j + 1 < *n; j++) { arr[j] = arr[j + 1]; if (arr == nvm_menu) { item_pos[j] = item_pos[j + 1]; item_rank[j] = item_rank[j + 1]; } }
    (*n)--; (*ver)++;
}
long nv_mac_menu_remove(const char *menu, const char *title) {
    used = 1; int i = find_item(nvm_menu, nvm_menu_n, menu, 0, title, NULL);
    if (i >= 0) remove_at(nvm_menu, &nvm_menu_n, &nvm_menu_ver, i);
    return 0;
}
long nv_mac_menu_count(void) { int n = 0; for (int i = 0; i < nvm_menu_n; i++) if (nvm_menu[i].kind != 1 && nvm_menu[i].kind != 3) n++; return n; }

/* ======================================================= the plan of the menu bar ========================================================================= */
static int has_prefix_path(const char *m, const char *p) { size_t n = strlen(p); return strncmp(m, p, n) == 0 && m[n] == '/'; }
static int plan_walk(const char *path, int depth, NvmOp *ops, int cap, int n) {
    /* children of the menu `path` ("" = the menu bar): direct items (key = rank) and submenus (key = the first position of anything inside) */
    typedef struct { int is_menu; int idx; int key; char name[96]; } Cand;
    Cand c[NVM_ITEMS + 16]; int nc = 0;
    size_t pl = strlen(path);
    for (int i = 0; i < nvm_menu_n && nc < NVM_ITEMS; i++) {
        const char *m = nvm_menu[i].menu;
        if (!strcmp(m, path)) {
            if (nvm_menu[i].kind == 3) continue;
            c[nc].is_menu = 0; c[nc].idx = i; c[nc].key = item_rank[i]; c[nc].name[0] = 0; nc++;
        } else if (pl == 0 || has_prefix_path(m, path)) {
            const char *rest = pl == 0 ? m : m + pl + 1;
            size_t sl = strcspn(rest, "/");
            char seg[96]; snprintf(seg, sizeof seg, "%.*s", (int)(sl < 95 ? sl : 95), rest);
            int found = -1; for (int j = 0; j < nc; j++) if (c[j].is_menu && !strcmp(c[j].name, seg)) { found = j; break; }
            if (found < 0) { c[nc].is_menu = 1; c[nc].idx = -1; c[nc].key = item_pos[i]; snprintf(c[nc].name, sizeof c[nc].name, "%s", seg); nc++; }
            else if (item_pos[i] < c[found].key) c[found].key = item_pos[i];
        }
    }
    for (int a = 1; a < nc; a++) { Cand t = c[a]; int b = a - 1; while (b >= 0 && c[b].key > t.key) { c[b + 1] = c[b]; b--; } c[b + 1] = t; }
    for (int j = 0; j < nc; j++) {
        if (n >= cap) return n;
        if (c[j].is_menu) {
            ops[n].depth = depth; ops[n].op = 0; ops[n].idx = -1; snprintf(ops[n].name, sizeof ops[n].name, "%s", c[j].name); n++;
            char sub[200]; if (pl) snprintf(sub, sizeof sub, "%s/%s", path, c[j].name); else snprintf(sub, sizeof sub, "%s", c[j].name);
            n = plan_walk(sub, depth + 1, ops, cap, n);
        } else { ops[n].depth = depth; ops[n].op = 1; ops[n].idx = c[j].idx; ops[n].name[0] = 0; n++; }
    }
    return n;
}
int nvm_menu_plan(NvmOp *ops, int cap) { return plan_walk("", 0, ops, cap, 0); }

/* ======================================================= Dock menu ======================================================================================= */
long nv_mac_dock_item(const char *title, long kind, long enabled) {
    used = 1;
    if (kind == 1) {
        int k = sep_index("\x01dock"); char nm[16]; snprintf(nm, sizeof nm, "#%d", k);
        if (find_item(nvm_dock, nvm_dock_n, "", 1, nm, NULL) < 0) add_item(nvm_dock, &nvm_dock_n, &nvm_dock_ver, "", 1, "", "", nm, 1, 0, 0);
        return 0;
    }
    if (!title || !*title) nvm_fatal("SDockItem(\"\"): the item has no title - write SDockItem(\"Refresh all\")");
    int i = find_item(nvm_dock, nvm_dock_n, "", 0, title, NULL);
    if (i < 0) i = add_item(nvm_dock, &nvm_dock_n, &nvm_dock_ver, "", 0, title, "", "", enabled != 0, 0, 0);
    else if (nvm_dock[i].enabled != (enabled != 0)) { nvm_dock[i].enabled = enabled != 0; nvm_dock_ver++; }
    return nvm_dock[i].clicked ? 1 : 0;
}
long nv_mac_dock_remove(const char *title) {
    used = 1; int i = find_item(nvm_dock, nvm_dock_n, "", 0, title, NULL);
    if (i >= 0) remove_at(nvm_dock, &nvm_dock_n, &nvm_dock_ver, i);
    return 0;
}
/* what 1 = the list of the windows (default on), 2 = New Window (default on) */
long nv_mac_dock_option(long what, long on) {
    used = 1;
    if (what == 1) { if (nvm_dock_list != (on != 0)) { nvm_dock_list = on != 0; nvm_dock_ver++; } }
    else if (what == 2) { if (nvm_dock_newwin != (on != 0)) { nvm_dock_newwin = on != 0; nvm_dock_ver++; } }
    return 0;
}

void nvm_menu_click(int idx) { if (idx >= 0 && idx < nvm_menu_n) nvm_menu[idx].clicked = 1; }
void nvm_dock_click(int idx) { if (idx >= 0 && idx < nvm_dock_n) nvm_dock[idx].clicked = 1; }

/* ======================================================= recent files ===================================================================================== */
#define NVM_RECENT 10
static void app_name(char *out, size_t cap) {
    const char *t = (nvw_specs[0].used && nvw_specs[0].title && nvw_specs[0].title[0]) ? nvw_specs[0].title : "app";
    size_t j = 0;
    for (size_t i = 0; t[i] && j + 1 < cap; i++) out[j++] = (isalnum((unsigned char)t[i]) || t[i] == '-' || t[i] == '_') ? t[i] : '_';
    out[j] = 0; if (!j) snprintf(out, cap, "app");
}
static void mkdirs(const char *path) {
    char b[600]; snprintf(b, sizeof b, "%s", path);
    for (char *p = b + 1; *p; p++) if (*p == '/') { *p = 0; mkdir(b, 0755); *p = '/'; }
    mkdir(b, 0755);
}
static void recent_path(char *out, size_t cap) {
    const char *e = envs("NV_MAC_RECENT_FILE");
    if (e) { snprintf(out, cap, "%s", e); return; }
    char app[80]; app_name(app, sizeof app);
    const char *home = getenv("HOME"); if (!home) home = ".";
#ifdef __APPLE__
    snprintf(out, cap, "%s/Library/Application Support/%s/recent.txt", home, app);
#else
    snprintf(out, cap, "%s/.niv/recent/%s.txt", home, app);
#endif
}
static int recent_load(char list[NVM_RECENT][512]) {
    char p[600]; recent_path(p, sizeof p);
    FILE *f = fopen(p, "r"); if (!f) return 0;
    int n = 0; char line[520];
    while (n < NVM_RECENT && fgets(line, sizeof line, f)) { size_t l = strlen(line); while (l && (line[l - 1] == '\n' || line[l - 1] == '\r')) line[--l] = 0; if (l) snprintf(list[n++], 512, "%s", line); }
    fclose(f); return n;
}
static void recent_save(char list[NVM_RECENT][512], int n) {
    char p[600]; recent_path(p, sizeof p);
    char dir[600]; snprintf(dir, sizeof dir, "%s", p); char *sl = strrchr(dir, '/'); if (sl) { *sl = 0; mkdirs(dir); }
    FILE *f = fopen(p, "w"); if (!f) return;
    for (int i = 0; i < n; i++) fprintf(f, "%s\n", list[i]);
    fclose(f);
}
long nv_mac_recent_add(const char *path) {
    used = 1;
    if (!path || !*path) nvm_fatal("recent_add(\"\"): a recent file needs a path");
    char list[NVM_RECENT][512]; int n = recent_load(list);
    int at = -1; for (int i = 0; i < n; i++) if (!strcmp(list[i], path)) at = i;
    if (at >= 0) { for (int i = at; i > 0; i--) memcpy(list[i], list[i - 1], 512); }
    else { if (n < NVM_RECENT) n++; for (int i = n - 1; i > 0; i--) memcpy(list[i], list[i - 1], 512); }
    snprintf(list[0], 512, "%s", path);
    recent_save(list, n);
    nvm_backend_note_recent(path);
    return 0;
}
long nv_mac_recent_remove(const char *path) {
    used = 1; char list[NVM_RECENT][512]; int n = recent_load(list), m = 0;
    for (int i = 0; i < n; i++) if (strcmp(list[i], path) != 0) memcpy(list[m++], list[i], 512);
    recent_save(list, m); return 0;
}
long nv_mac_recent_clear(void) { used = 1; char list[NVM_RECENT][512]; recent_save(list, 0); return 0; }
long nv_mac_recent_count(void) { char list[NVM_RECENT][512]; return recent_load(list); }
const char *nv_mac_recent_list(void) {
    char list[NVM_RECENT][512]; int n = recent_load(list);
    char *r = (char *)malloc((size_t)n * 520 + 1); r[0] = 0;
    for (int i = 0; i < n; i++) { if (i) strcat(r, "\n"); strcat(r, list[i]); }
    return r;
}
static const char *base_name(const char *p) { const char *s = strrchr(p, '/'); return s && s[1] ? s + 1 : p; }

/* File > Open Recent: the submenu  menu/Open Recent  with the last files (newest first) and Clear Menu.  Gives the path the person chose in this frame ("" = none). */
const char *nv_mac_recent_menu(const char *menu) {
    used = 1; check_path(menu, "SOpenRecentMenu");
    char sub[200]; snprintf(sub, sizeof sub, "%s/Open Recent", menu);
    if (strlen(sub) > 150) nvm_fatal("SOpenRecentMenu(\"%s\"): the menu name is too long", menu);
    int an = find_item(nvm_menu, nvm_menu_n, sub, 3, "anchor", NULL);
    (void)an;
    int has_anchor = 0; for (int i = 0; i < nvm_menu_n; i++) if (nvm_menu[i].kind == 3 && !strcmp(nvm_menu[i].menu, sub)) has_anchor = 1;
    if (!has_anchor) add_item(nvm_menu, &nvm_menu_n, &nvm_menu_ver, sub, 3, "", "", "", 0, 0, 0);
    char list[NVM_RECENT][512]; int n = recent_load(list);
    /* items of the submenu that are not in the list any more go away */
    for (int i = nvm_menu_n - 1; i >= 0; i--) if (!strcmp(nvm_menu[i].menu, sub) && nvm_menu[i].kind == 0 && nvm_menu[i].arg[0]) {
        int keep = 0; for (int j = 0; j < n; j++) if (!strcmp(list[j], nvm_menu[i].arg)) keep = 1;
        if (!keep) remove_at(nvm_menu, &nvm_menu_n, &nvm_menu_ver, i);
    }
    const char *picked = "";
    for (int j = 0; j < n; j++) {
        int i = find_item(nvm_menu, nvm_menu_n, sub, 0, base_name(list[j]), list[j]);
        if (i < 0) { i = add_item(nvm_menu, &nvm_menu_n, &nvm_menu_ver, sub, 0, base_name(list[j]), "", list[j], 1, 0, 100 + j); }
        else if (item_rank[i] != 100 + j) { item_rank[i] = 100 + j; nvm_menu_ver++; }
        if (nvm_menu[i].clicked) picked = list[j];
    }
    /* the separator and Clear Menu stay after the files */
    int si = find_item(nvm_menu, nvm_menu_n, sub, 1, "#0", NULL);
    if (si < 0) { si = add_item(nvm_menu, &nvm_menu_n, &nvm_menu_ver, sub, 1, "", "", "#0", 1, 0, 500); }
    int ci = find_item(nvm_menu, nvm_menu_n, sub, 0, "Clear Menu", NULL);
    if (ci < 0) { ci = add_item(nvm_menu, &nvm_menu_n, &nvm_menu_ver, sub, 0, "Clear Menu", "", "", n > 0, 0, 501); }
    else if (nvm_menu[ci].enabled != (n > 0)) { nvm_menu[ci].enabled = n > 0; nvm_menu_ver++; }
    if (nvm_menu[ci].clicked) nv_mac_recent_clear();
    return dup_s(picked);
}

/* ======================================================= open / save panels =================================================================================== */
static void clean_types(const char *types, char *out, size_t cap, const char *what) {
    size_t j = 0; const char *p = types ? types : "";
    while (*p) {
        while (*p == ' ' || *p == ',' || *p == '.') p++;
        char w[40]; size_t k = 0;
        while (*p && *p != ' ' && *p != ',') { if (k + 1 < sizeof w) w[k++] = (char)tolower((unsigned char)*p); p++; }
        w[k] = 0; if (!k) break;
        for (size_t i = 0; i < k; i++) if (!isalnum((unsigned char)w[i])) nvm_fatal("%s: \"%s\" is not a file type - write the endings like  \"niv, txt, png\"", what, w);
        if (j + k + 2 < cap) { if (j) out[j++] = ','; memcpy(out + j, w, k); j += k; }
    }
    out[j] = 0;
}
static char *answer_list(const char *e) {      /* a test answer "a:b" -> "a\nb" */
    char *r = dup_s(e); for (char *c = r; *c; c++) if (*c == ':') *c = '\n'; return r;
}
const char *nv_mac_open_panel(const char *title, const char *types, long mode) {
    used = 1;
    char t[200]; clean_types(types, t, sizeof t, "SOpenPanel");
    if (mode < 0 || mode > 2) nvm_fatal("SOpenPanel: the mode is 0 (a file), 1 (a folder) or 2 (many files)");
    static const char *mn[] = {"file", "folder", "many files"};
    if (dumping()) {
        const char *e = envs("NV_MAC_OPEN_PANEL");
        char *ans = (e && *e) ? answer_list(e) : dup_s("");
        if (mode != 2) { char *nl = strchr(ans, '\n'); if (nl) *nl = 0; }
        nvm_log("open panel (%s) \"%s\" types \"%s\" -> %s", mn[mode], title ? title : "", t, ans[0] ? ans : "cancelled");
        return ans;
    }
    char *out = (char *)malloc(8192); out[0] = 0;
    if (!nvm_backend_open_panel(title ? title : "", t, (int)mode, out, 8192)) out[0] = 0;
    return out;
}
const char *nv_mac_save_panel(const char *title, const char *name, const char *types) {
    used = 1;
    char t[200]; clean_types(types, t, sizeof t, "SSavePanel");
    if (dumping()) {
        const char *e = envs("NV_MAC_SAVE_PANEL");
        char *ans = dup_s(e ? e : "");
        nvm_log("save panel \"%s\" name \"%s\" types \"%s\" -> %s", title ? title : "", name ? name : "", t, ans[0] ? ans : "cancelled");
        return ans;
    }
    char *out = (char *)malloc(2048); out[0] = 0;
    if (!nvm_backend_save_panel(title ? title : "", name ? name : "", t, out, 2048)) out[0] = 0;
    return out;
}

/* ======================================================= drag and drop ======================================================================================= */
static char *drop_files = NULL, *drop_text = NULL;      /* seen by the program in ONE frame (the frame after the person dropped) */
void nvm_drop_files(const char *joined) { free(drop_files); drop_files = dup_s(joined); }
void nvm_drop_text(const char *text) { free(drop_text); drop_text = dup_s(text); }
static void drops_end(void) { free(drop_files); free(drop_text); drop_files = NULL; drop_text = NULL; }
const char *nv_mac_dropped_files(void) { used = 1; return dup_s(drop_files ? drop_files : ""); }
const char *nv_mac_dropped_text(void) { used = 1; return dup_s(drop_text ? drop_text : ""); }
long nv_mac_drop_count(void) { long n = 0; if (drop_files && *drop_files) { n = 1; for (const char *c = drop_files; *c; c++) if (*c == '\n') n++; } return n; }
static char dragout[600]; static int dragout_want = 0;
long nv_mac_drag_out(const char *path) {
    used = 1;
    if (!path || !*path) nvm_fatal("drag_out_file(\"\"): a file drag needs a path");
    struct stat st; if (stat(path, &st) != 0) nvm_fatal("drag_out_file(\"%s\"): there is no such file", path);
    if (dumping()) { nvm_log("drag out file \"%s\"", path); return 0; }
    snprintf(dragout, sizeof dragout, "%s", path); dragout_want = 1; return 0;
}
int nvm_dragout_next(char *path, size_t cap) { if (!dragout_want) return 0; dragout_want = 0; snprintf(path, cap, "%s", dragout); return 1; }

/* ======================================================= full screen, cursor ================================================================================== */
static int fs_want[NVW_MAX], fs_now[NVW_MAX], fs_init = 0;
static void fs_setup(void) { if (!fs_init) { for (int i = 0; i < NVW_MAX; i++) fs_want[i] = -1; fs_init = 1; } }
long nv_mac_fullscreen(long mode) {
    used = 1; fs_setup();
    int h = nvw_current(); if (h < 0 || h >= NVW_MAX) h = 0;
    if (mode < 0 || mode > 2) nvm_fatal("fullscreen: the mode is 0 (off), 1 (on) or 2 (toggle)");
    int target = mode == 2 ? !fs_now[h] : (int)mode;
    if (dumping()) { if (fs_now[h] != target) nvm_log("window %d: full screen %s", h + 1, target ? "on" : "off"); fs_now[h] = target; return 0; }
    fs_want[h] = target; return 0;
}
long nv_mac_is_fullscreen(void) { fs_setup(); int h = nvw_current(); if (h < 0 || h >= NVW_MAX) h = 0; return fs_now[h]; }
void nvm_fullscreen_seen(int h, int on) { fs_setup(); if (h >= 0 && h < NVW_MAX) { fs_now[h] = on; if (fs_want[h] == on) fs_want[h] = -1; } }
int  nvm_fullscreen_wanted(int h) { fs_setup(); return (h >= 0 && h < NVW_MAX) ? fs_want[h] : -1; }
void nvm_fullscreen_done(int h, int on) { nvm_fullscreen_seen(h, on); }

static const char *cursor_names[] = {"arrow", "text", "hand", "grab", "grabbing", "crosshair", "not_allowed", "resize_left_right", "resize_up_down", "resize_left", "resize_right", "resize_up", "resize_down", "hidden", NULL};
long nv_mac_cursor(const char *name) {
    used = 1;
    for (int i = 0; cursor_names[i]; i++) if (name && !strcmp(cursor_names[i], name)) { snprintf(nvm_cursor, sizeof nvm_cursor, "%s", name); return 0; }
    fflush(stdout); fprintf(stderr, "mac: set_cursor(\"%s\"): this cursor name is not known. The names:", name ? name : "");
    for (int i = 0; cursor_names[i]; i++) fprintf(stderr, " %s", cursor_names[i]);
    fprintf(stderr, "\n"); exit(1);
}

/* ======================================================= share, Quick Look, toast, notification ========================================================================= */
static char share_what[1024]; static int share_file_flag = 0, share_want = 0;
static char ql_path[600]; static int ql_want = 0;
long nv_mac_share_text(const char *text) {
    used = 1; if (!text || !*text) nvm_fatal("SShare(\"\"): there is nothing to share - give a text, or SShareFile(path) for a file");
    if (dumping()) { nvm_log("share text \"%s\"", text); return 0; }
    snprintf(share_what, sizeof share_what, "%s", text); share_file_flag = 0; share_want = 1; return 0;
}
long nv_mac_share_file(const char *path) {
    used = 1; struct stat st;
    if (!path || stat(path, &st) != 0) nvm_fatal("SShareFile(\"%s\"): there is no such file", path ? path : "");
    if (dumping()) { nvm_log("share file \"%s\"", path); return 0; }
    snprintf(share_what, sizeof share_what, "%s", path); share_file_flag = 1; share_want = 1; return 0;
}
long nv_mac_quick_look(const char *path) {
    used = 1; struct stat st;
    if (!path || stat(path, &st) != 0) nvm_fatal("SQuickLook(\"%s\"): there is no such file", path ? path : "");
    if (dumping()) { nvm_log("quick look \"%s\"", path); return 0; }
    snprintf(ql_path, sizeof ql_path, "%s", path); ql_want = 1; return 0;
}
int nvm_share_next(int *is_file, char *what, size_t cap) { if (!share_want) return 0; share_want = 0; *is_file = share_file_flag; snprintf(what, cap, "%s", share_what); return 1; }
int nvm_quicklook_next(char *path, size_t cap) { if (!ql_want) return 0; ql_want = 0; snprintf(path, cap, "%s", ql_path); return 1; }

typedef struct { char text[300]; int ms; } NvmToast;
static NvmToast toasts[8]; static int ntoast = 0;
/* B13 SAlert: the system's alert (NSAlert).  buttons: the labels joined by \n, the LAST one is the default (right).  Gives the number of the button chosen (0 = the first label), -1 = none.
   Test dump: NV_MAC_ALERT=1 says which one the "person" chose (not set = -1) */
long nv_mac_alert(const char *title, const char *msg, const char *buttons, long style) {
    used = 1;
    if (style < 0 || style > 2) nvm_fatal("SAlert: the style is info, warning or critical");
    if (dumping()) {
        const char *e = envs("NV_MAC_ALERT");
        long idx = (e && *e) ? atol(e) : -1;
        static const char *sn[] = {"info", "critical", "warning"};
        nvm_log("alert (%s) \"%s\" / \"%s\" buttons \"%s\" -> %ld", sn[style], title ? title : "", msg ? msg : "", buttons ? buttons : "", idx);
        return idx;
    }
    return nvm_backend_alert(title ? title : "", msg ? msg : "", buttons ? buttons : "", (int)style);
}
long nv_mac_toast(const char *text, long ms) {
    used = 1;
    if (!text || !*text) nvm_fatal("Toast(\"\"): a toast has a text - write Toast(\"Saved\")");
    if (ms < 300 || ms > 60000) nvm_fatal("Toast(\"%s\"): the time of a toast is 0.3 to 60 seconds", text);
    if (dumping()) { nvm_log("toast \"%s\" %g s", text, ms / 1000.0); return 0; }
    if (ntoast >= 8) { memmove(toasts, toasts + 1, sizeof(NvmToast) * 7); ntoast = 7; }
    snprintf(toasts[ntoast].text, sizeof toasts[ntoast].text, "%s", text); toasts[ntoast].ms = (int)ms; ntoast++; return 0;
}
int nvm_toast_next(char *text, size_t cap, int *ms) {
    if (!ntoast) return 0;
    snprintf(text, cap, "%s", toasts[0].text); *ms = toasts[0].ms; memmove(toasts, toasts + 1, sizeof(NvmToast) * (size_t)(ntoast - 1)); ntoast--; return 1;
}
static char note_t[200], note_b[600]; static int note_want = 0;
long nv_mac_notify(const char *title, const char *body) {
    used = 1;
    if (!title || !*title) nvm_fatal("SNotify(\"\", ..): a notification has a title - write SNotify(\"Download\", \"3 files ready\")");
    if (dumping()) { nvm_log("notification \"%s\" \"%s\"", title, body ? body : ""); return 0; }
    snprintf(note_t, sizeof note_t, "%s", title); snprintf(note_b, sizeof note_b, "%s", body ? body : ""); note_want = 1; return 0;
}
int nvm_notify_next(char *title, size_t tcap, char *body, size_t bcap) { if (!note_want) return 0; note_want = 0; snprintf(title, tcap, "%s", note_t); snprintf(body, bcap, "%s", note_b); return 1; }

/* ======================================================= Document ================================================================================================= */
static char *doc_path = NULL, *doc_text = NULL;
static int  doc_edited = 0, doc_exists = 0, doc_autosave = -1, doc_state_sent_edited = -2;
static long doc_last_save = 0;
static char *doc_state_sent_path = NULL;
static int  doc_autosaves = 0;
static void doc_ensure(void) { if (!doc_exists) { doc_exists = 1; doc_text = dup_s(""); doc_last_save = now_s(); } }
long nv_mac_doc_new(void) { used = 1; free(doc_path); doc_path = NULL; free(doc_text); doc_text = dup_s(""); doc_edited = 0; doc_exists = 1; doc_last_save = now_s(); return 0; }
static char *read_file(const char *path, long *len) {
    FILE *f = fopen(path, "rb"); if (!f) return NULL;
    fseek(f, 0, SEEK_END); long n = ftell(f); fseek(f, 0, SEEK_SET);
    if (n < 0) { fclose(f); return NULL; }
    char *r = (char *)malloc((size_t)n + 1); size_t got = fread(r, 1, (size_t)n, f); fclose(f); r[got] = 0; if (len) *len = (long)got; return r;
}
long nv_mac_doc_open(const char *path) {
    used = 1; char *t = path && *path ? read_file(path, NULL) : NULL;
    if (!t) { nvm_log("document: could not open \"%s\"", path ? path : ""); return 0; }
    free(doc_text); doc_text = t; free(doc_path); doc_path = dup_s(path); doc_edited = 0; doc_exists = 1; doc_last_save = now_s();
    nv_mac_recent_add(path);
    return 1;
}
long nv_mac_doc_set_text(const char *text) {
    used = 1; doc_ensure();
    if (strcmp(doc_text, text ? text : "") != 0) { free(doc_text); doc_text = dup_s(text); doc_edited = 1; }
    return 0;
}
const char *nv_mac_doc_text(void) { used = 1; doc_ensure(); return dup_s(doc_text); }
const char *nv_mac_doc_path(void) { return dup_s(doc_path ? doc_path : ""); }
const char *nv_mac_doc_title(void) { return dup_s(doc_path ? base_name(doc_path) : "Untitled"); }
long nv_mac_doc_edited(void) { return doc_edited; }
long nv_mac_doc_has_path(void) { return doc_path != NULL; }
static int write_file(const char *path, const char *text) {
    FILE *f = fopen(path, "wb"); if (!f) return 0;
    size_t n = strlen(text); int ok = fwrite(text, 1, n, f) == n; if (fclose(f) != 0) ok = 0; return ok;
}
long nv_mac_doc_save_as(const char *path) {
    used = 1; doc_ensure();
    if (!path || !*path) nvm_fatal("document_save_as(\"\"): a document needs a path");
    if (!write_file(path, doc_text)) { nvm_log("document: could not write \"%s\"", path); return 0; }
    free(doc_path); doc_path = dup_s(path); doc_edited = 0; doc_last_save = now_s();
    nv_mac_recent_add(path);
    return 1;
}
long nv_mac_doc_save(void) {          /* 1 = saved, 0 = could not write, -1 = the document has no path yet (ask with a save panel) */
    used = 1; doc_ensure();
    if (!doc_path) return -1;
    if (!write_file(doc_path, doc_text)) { nvm_log("document: could not write \"%s\"", doc_path); return 0; }
    doc_edited = 0; doc_last_save = now_s(); return 1;
}
long nv_mac_doc_autosave(long seconds) {
    used = 1; if (seconds < -1 || seconds > 86400) nvm_fatal("document_autosave: the seconds are 0 .. 86400 (-1 = off)");
    doc_autosave = (int)seconds; return 0;
}
static void autosave_tick(void) {
    if (doc_autosave < 0 || !doc_exists || !doc_edited) return;
    if (now_s() - doc_last_save < doc_autosave) return;
    if (doc_path) { if (write_file(doc_path, doc_text)) { doc_edited = 0; doc_last_save = now_s(); doc_autosaves++; nvm_log("document autosaved to \"%s\"", doc_path); } return; }
    char dir[600]; const char *e = envs("NV_MAC_AUTOSAVE_DIR");
    if (e) snprintf(dir, sizeof dir, "%s", e);
    else { char app[80]; app_name(app, sizeof app); const char *home = getenv("HOME"); if (!home) home = ".";
#ifdef __APPLE__
        snprintf(dir, sizeof dir, "%s/Library/Application Support/%s/autosave", home, app);
#else
        snprintf(dir, sizeof dir, "%s/.niv/autosave/%s", home, app);
#endif
    }
    mkdirs(dir);
    char p[700]; snprintf(p, sizeof p, "%s/Untitled.txt", dir);
    if (write_file(p, doc_text)) { doc_last_save = now_s(); doc_autosaves++; nvm_log("document autosaved to \"%s\" (it has no path yet; the text stays edited)", p); }
}
int nvm_doc_state(char **path, int *edited) {
    int cur = doc_exists ? doc_edited : 0; const char *cp = doc_path ? doc_path : "";
    if (cur == doc_state_sent_edited && doc_state_sent_path && !strcmp(doc_state_sent_path, cp)) return 0;
    doc_state_sent_edited = cur; free(doc_state_sent_path); doc_state_sent_path = dup_s(cp);
    *path = doc_state_sent_path; *edited = cur; return 1;
}

/* ======================================================= the frame ================================================================================================= */
void nvm_clear_events(void) {
    for (int i = 0; i < nvm_menu_n; i++) nvm_menu[i].clicked = 0;
    for (int i = 0; i < nvm_dock_n; i++) nvm_dock[i].clicked = 0;
    reset_seps();
    snprintf(nvm_cursor, sizeof nvm_cursor, "arrow");
    drops_end();
    autosave_tick();
}
static void click_by_path(const char *list) {
    char buf[1000]; snprintf(buf, sizeof buf, "%s", list);
    for (char *tok = strtok(buf, ";"); tok; tok = strtok(NULL, ";")) {
        int hit = 0;
        for (int i = 0; i < nvm_menu_n && !hit; i++) {
            if (nvm_menu[i].kind == 1 || nvm_menu[i].kind == 3) continue;
            char full[500]; snprintf(full, sizeof full, "%s/%s", nvm_menu[i].menu, nvm_menu[i].title);
            char full2[800]; snprintf(full2, sizeof full2, "%s/%s", nvm_menu[i].menu, nvm_menu[i].arg);
            if (!strcmp(full, tok) || (nvm_menu[i].arg[0] && !strcmp(full2, tok))) { if (nvm_menu[i].enabled) nvm_menu[i].clicked = 1; hit = 1; }
        }
        if (!hit) nvm_fatal("test answer NV_MAC_MENU_CLICK: there is no menu item \"%s\" (the items are written like  File/Save )", tok);
    }
}
void nvm_dump_begin_frame(int frame) {
    dump_frame = frame;
    for (int i = 0; i < nvm_menu_n; i++) nvm_menu[i].clicked = 0;
    for (int i = 0; i < nvm_dock_n; i++) nvm_dock[i].clicked = 0;
    reset_seps();
    snprintf(nvm_cursor, sizeof nvm_cursor, "arrow");
    drops_end();
    if (frame == 2) {
        const char *e;
        if ((e = envs("NV_MAC_MENU_CLICK")) && *e) click_by_path(e);
        if ((e = envs("NV_MAC_DOCK_CLICK")) && *e) {
            int hit = 0; for (int i = 0; i < nvm_dock_n; i++) if (nvm_dock[i].kind == 0 && !strcmp(nvm_dock[i].title, e)) { if (nvm_dock[i].enabled) nvm_dock[i].clicked = 1; hit = 1; }
            if (!hit) nvm_fatal("test answer NV_MAC_DOCK_CLICK: there is no Dock item \"%s\"", e);
        }
        if ((e = envs("NV_MAC_DROP_FILES")) && *e) { char *a = answer_list(e); nvm_drop_files(a); free(a); }
        if ((e = envs("NV_MAC_DROP_TEXT")) && *e) nvm_drop_text(e);
    }
    autosave_tick();
}
void nvm_sync(void) { if (used) nvm_backend_sync(); }

static void dump_item(FILE *o, const NvmItem *it, int depth) {
    for (int i = 0; i < depth; i++) fputs("  ", o);
    if (it->kind == 1) { fputs("---\n", o); return; }
    fputs(it->title, o);
    if (it->shortcut[0]) { char b[64]; nvm_shortcut_text(it->key, it->mods, b, sizeof b); fprintf(o, "  (%s)", b); }
    if (it->kind == 2) fputs(it->checked ? "  [x]" : "  [ ]", o);
    if (!it->enabled) fputs("  (off)", o);
    if (it->arg[0] && it->kind == 0) fprintf(o, "  = %s", it->arg);
    fputc('\n', o);
}
void nvm_dump(void *file) {
    FILE *o = (FILE *)file;
    if (!used && !loglen) return;
    if (nvm_menu_n > 0) {
        NvmOp ops[NVM_PLAN]; int n = nvm_menu_plan(ops, NVM_PLAN);
        fputs("mac menu bar (the system adds the app menu and the Window menu):\n", o);
        for (int i = 0; i < n; i++) {
            if (ops[i].op == 0) { for (int d = 0; d < ops[i].depth + 1; d++) fputs("  ", o); fprintf(o, "%s%s\n", ops[i].name, ops[i].depth > 0 ? "  >" : ""); }
            else dump_item(o, &nvm_menu[ops[i].idx], ops[i].depth + 1);
        }
    }
    if (nvm_dock_n > 0 || !nvm_dock_list || !nvm_dock_newwin) {
        fprintf(o, "mac dock menu (the system adds%s%s):\n", nvm_dock_newwin ? " New Window" : "", nvm_dock_list ? (nvm_dock_newwin ? " and the list of the windows" : " the list of the windows") : (nvm_dock_newwin ? "" : " nothing"));
        for (int i = 0; i < nvm_dock_n; i++) dump_item(o, &nvm_dock[i], 1);
    }
    if (doc_exists) fprintf(o, "mac document: \"%s\"%s%s, %ld bytes%s\n", doc_path ? base_name(doc_path) : "Untitled", doc_edited ? " edited" : " saved", doc_path ? "" : " (no path yet)", (long)strlen(doc_text),
                            doc_autosave >= 0 ? (doc_autosave == 0 ? ", autosave every frame" : ", autosave on") : "");
    if (strcmp(nvm_cursor, "arrow") != 0) fprintf(o, "mac cursor: %s\n", nvm_cursor);
    { char list[NVM_RECENT][512]; int n = recent_load(list); if (n > 0 && used) { fprintf(o, "mac recent files (%d):", n); for (int i = 0; i < n; i++) fprintf(o, " %s;", base_name(list[i])); fputc('\n', o); } }
    if (drop_files && *drop_files) { fputs("mac dropped files this frame:", o); for (const char *c = drop_files; *c; ) { const char *e = strchr(c, '\n'); size_t l = e ? (size_t)(e - c) : strlen(c); fprintf(o, " %.*s;", (int)l, c); c += l; if (e) c++; } fputc('\n', o); }
    if (drop_text && *drop_text) fprintf(o, "mac dropped text this frame: \"%s\"\n", drop_text);
    if (loglen) { fputs("mac events:\n", o); for (const char *c = logbuf; *c; ) { const char *e = strchr(c, '\n'); size_t l = e ? (size_t)(e - c) : strlen(c); fprintf(o, "  %.*s\n", (int)l, c); c += l; if (e) c++; } }
    fflush(o);
}
