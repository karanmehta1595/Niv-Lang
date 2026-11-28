/* nvlist.c - the state of the data widgets  List / Tree / Fold / Table / Grid  (B12): what must stay from one frame to the next (selection, open folders,
   sort, column widths, rename, drag to reorder, the right-click menu) and which rows of a long list are really made (a virtual list).
   The rows themselves are plain buttons / texts made by libs/ui/list.niv, tree.niv, table.niv, so the Mac drawing (nvbtn_mac.m) needs nothing new.
   Plain C, libc only, the same on every machine.  All the numbers that come from Niv are plain (not x100) except where a name says x100.            */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "nvbtn.h"
#include "nvinput.h"
#include "nvkeys.h"

#define NL_MAX 32
#define NL_COLS 16
#define NL_MENU 8
#define NL_FOLDS 4096
#define NL_DEPTH 16

typedef struct NvList {
    int  used, kind;                    /* kind 0 List, 1 Tree, 2 Table, 3 Grid */
    char id[64];
    int  seen;                          /* the frame number of the last nv_lst_open */
    /* the words of this frame */
    int  rh, selmode, reorder, renamable, cols, cellw, cellh, gap, sortable, resizable, nmenu, ncol;
    char *menu[NL_MENU];
    char *coltitle[NL_COLS];
    int  coldecl[NL_COLS], colalign[NL_COLS], colmin[NL_COLS];
    /* kept */
    unsigned char *sel; int selcap, nsel, anchor, cursor, active, total;
    int  colw[NL_COLS];
    int  sortcol, sortdown;
    int  rename_want, rename_idx, rename_done, rename_new_ok; char rename_text[256], rename_new[256];
    int  drag_from, moved_from, moved_to, moved_frame; double drag_acc;
    int  menu_open, menu_row, menu_x, menu_y; char *menu_choice; int menu_choice_idx, menu_choice_frame;
    int  clicked_row, clicked_frame;
    /* of this frame */
    int  idx, depth, first, last, emitted, last_unit, open_cols; unsigned long path[NL_DEPTH];
} NvList;

static NvList nl_lists[NL_MAX];
static int    nl_cur = -1;
static int    nl_frame;
static long   nl_fold_key[NL_FOLDS];
static char   nl_fold_val[NL_FOLDS];            /* 0 empty, 1 closed, 2 open */
static int    nl_gdepth;                        /* Fold(..) written straight in a panel: how deep they sit (no list) */
static unsigned long nl_gpath[NL_DEPTH];

static unsigned long nl_hash(const char *s, unsigned long h) { for (; *s; s++) { h ^= (unsigned char)*s; h *= 1099511628211UL; } return h ? h : 1; }
static char *nl_dup(const char *s) { size_t n = strlen(s ? s : ""); char *p = (char *)malloc(n + 1); if (p) { memcpy(p, s ? s : "", n); p[n] = 0; } return p; }
static void nl_fatal(const char *msg) { fflush(stdout); fprintf(stderr, "nivui: %s\n", msg); exit(1); }
static NvList *nl_get(long s) { return (s >= 0 && s < NL_MAX && nl_lists[s].used) ? &nl_lists[s] : NULL; }

/* ---------------------------------------------------------------- selection */
static void nl_sel_room(NvList *l, int n) {
    if (n < l->selcap) return;
    int nc = l->selcap ? l->selcap : 256;
    while (nc <= n) nc *= 2;
    l->sel = (unsigned char *)realloc(l->sel, nc);
    memset(l->sel + l->selcap, 0, nc - l->selcap);
    l->selcap = nc;
}
static void nl_sel_clear(NvList *l) { if (l->sel) memset(l->sel, 0, l->selcap); l->nsel = 0; }
static void nl_sel_set(NvList *l, int i, int on) {
    if (i < 0) return;
    nl_sel_room(l, i);
    if (on && !l->sel[i]) { l->sel[i] = 1; l->nsel++; }
    if (!on && l->sel[i]) { l->sel[i] = 0; l->nsel--; }
}
static int nl_is_sel(const NvList *l, int i) { return i >= 0 && i < l->selcap && l->sel[i]; }
static int nl_first_sel(const NvList *l) { for (int i = 0; i < l->selcap; i++) if (l->sel[i]) return i; return -1; }

/* the select rules of a click on row idx: one = just that row; many = Cmd / Ctrl toggles, Shift takes the rows from the anchor; none = nothing is selected */
static void nl_click(NvList *l, int idx) {
    long mods = nv_key_mods(0);
    if (l->selmode == 0) return;
    if (l->selmode == 1 || !(mods & (NVK_CMD | NVK_CTRL | NVK_SHIFT))) { nl_sel_clear(l); nl_sel_set(l, idx, 1); l->anchor = idx; }
    else if (mods & NVK_SHIFT) {
        int a = l->anchor < 0 ? idx : l->anchor, lo = a < idx ? a : idx, hi = a < idx ? idx : a;
        nl_sel_clear(l);
        for (int i = lo; i <= hi; i++) nl_sel_set(l, i, 1);
    } else { nl_sel_set(l, idx, !nl_is_sel(l, idx)); l->anchor = idx; }
    l->cursor = idx;
}

/* ---------------------------------------------------------------- one list / tree / table / grid per frame */
long nv_lst_open(const char *id, long kind) {
    int s = -1;
    for (int i = 0; i < NL_MAX; i++) if (nl_lists[i].used && !strcmp(nl_lists[i].id, id)) { s = i; break; }
    if (s < 0) {
        for (int i = 0; i < NL_MAX; i++) if (!nl_lists[i].used) { s = i; break; }
        if (s < 0) nl_fatal("too many lists / trees / tables in one program (32)");
        NvList *n = &nl_lists[s];
        memset(n, 0, sizeof *n);
        n->used = 1; snprintf(n->id, sizeof n->id, "%s", id);
        n->anchor = n->cursor = -1; n->rename_idx = n->rename_want = -1; n->drag_from = -1; n->moved_from = n->moved_to = -1; n->sortcol = -1; n->menu_choice_idx = -1;
    }
    NvList *l = &nl_lists[s];
    l->kind = (int)kind; l->seen = nl_frame;
    l->rh = 28; l->selmode = 1; l->reorder = l->renamable = 0; l->cols = 1; l->cellw = 100; l->cellh = 100; l->gap = 8; l->sortable = l->resizable = 0;
    for (int i = 0; i < l->nmenu; i++) { free(l->menu[i]); l->menu[i] = NULL; }
    for (int i = 0; i < l->ncol; i++) { free(l->coltitle[i]); l->coltitle[i] = NULL; }
    l->nmenu = l->ncol = 0;
    l->idx = 0; l->depth = 0; l->emitted = 0; l->last_unit = -1;
    nl_cur = s;
    return s;
}
long nv_lst_cur(void) { return nl_cur; }

/* key: 0 row height  1 selection (0 none, 1 one, 2 many)  2 reorder  3 renamable  4 grid columns  5 cell width  6 cell height  7 gap  8 sort  9 resize */
long nv_lst_cfg(long s, long key, long a) {
    NvList *l = nl_get(s); if (!l) return 0;
    switch (key) {
    case 0: l->rh = (int)a; break;
    case 1: l->selmode = (int)a; break;
    case 2: l->reorder = 1; break;
    case 3: l->renamable = 1; break;
    case 4: l->cols = (int)(a < 1 ? 1 : a); break;
    case 5: l->cellw = (int)a; break;
    case 6: l->cellh = (int)a; break;
    case 7: l->gap = (int)a; break;
    case 8: l->sortable = 1; break;
    case 9: l->resizable = 1; break;
    }
    return 0;
}
/* key 0: a menu item of the right-click menu;  key 1: a column (title, width, align 0 left 1 center 2 right, min width in b) */
long nv_lst_text(long s, long key, const char *t, long a, long b, long c) {
    NvList *l = nl_get(s); if (!l) return 0;
    if (key == 0 && l->nmenu < NL_MENU) l->menu[l->nmenu++] = nl_dup(t);
    if (key == 1 && l->ncol < NL_COLS) {
        int k = l->ncol++;
        l->coltitle[k] = nl_dup(t); l->coldecl[k] = (int)a; l->colalign[k] = (int)b; l->colmin[k] = (int)(c > 0 ? c : 30);
        if (l->colw[k] <= 0) l->colw[k] = (int)a;
    }
    return 0;
}

/* where the rows are made: the unit (a row; a row of cells in a grid) of the rows that are in view, a few more above and below */
static void nl_range(NvList *l) {
    double ww, wh; nvb_get_win(&ww, &wh);
    int uh = l->kind == 3 ? l->cellh + l->gap : l->rh; if (uh < 1) uh = 1;
    double off = nvb_scr_off_cur();
    int f = (int)(off / uh) - 3; if (f < 0) f = 0;
    l->first = f; l->last = f + (int)(wh / uh) + 8;
}
static int nl_unit(const NvList *l, int idx) { return l->kind == 3 ? idx / (l->cols < 1 ? 1 : l->cols) : idx; }

/* the next row: its number, or -1 - number when it is out of view (nothing is made for it) */
long nv_lst_next(long s) {
    NvList *l = nl_get(s); if (!l) return -1;
    if (l->idx == 0) nl_range(l);
    int i = l->idx++;
    int u = nl_unit(l, i);
    if (u < l->first || u > l->last) return -1 - i;
    return i;
}
/* the room of the rows left out above the first row made (px, 0 after the first call) and below the last one (at the end) */
long nv_lst_gap_above(long s, long idx) {
    NvList *l = nl_get(s); if (!l) return 0;
    int u = nl_unit(l, (int)idx);
    long gone = 0;
    if (l->emitted == 0 && u > 0) gone = (long)u * (l->kind == 3 ? l->cellh + l->gap : l->rh);
    l->emitted++; l->last_unit = u;
    return gone;
}
long nv_lst_gap_below(long s) {
    NvList *l = nl_get(s); if (!l) return 0;
    int units = nl_unit(l, l->idx > 0 ? l->idx - 1 : 0) + 1;
    if (l->idx == 0) return 0;
    int from = l->emitted ? l->last_unit + 1 : 0;
    if (units <= from) return 0;
    return (long)(units - from) * (l->kind == 3 ? l->cellh + l->gap : l->rh);
}
/* the length of all the rows in px (also the ones that are not made): the Scroll is as long as that */
long nv_lst_content(long s) {
    NvList *l = nl_get(s); if (!l) return 0;
    if (l->kind == 3) { int cols = l->cols < 1 ? 1 : l->cols; return (long)((l->idx + cols - 1) / cols) * (l->cellh + l->gap); }
    return (long)(l->idx + (l->kind == 2 ? 1 : 0)) * l->rh;
}
long nv_lst_depth(long s) { NvList *l = nl_get(s); return l ? l->depth : nl_gdepth; }
long nv_lst_count(long s) { NvList *l = nl_get(s); return l ? l->idx : 0; }
long nv_lst_rowpx(long s) { NvList *l = nl_get(s); return l ? (l->kind == 3 ? l->cellh : l->rh) : 28; }
long nv_lst_info(long s, long key) {
    NvList *l = nl_get(s); if (!l) return 0;
    switch (key) {
    case 0: return l->selmode; case 1: return l->renamable; case 2: return l->reorder; case 3: return l->cols; case 4: return l->cellw; case 5: return l->cellh;
    case 6: return l->gap; case 7: return l->ncol; case 8: return l->sortable; case 9: return l->resizable; case 10: return l->kind; case 11: return l->nmenu;
    case 12: return l->sortcol; case 13: return l->sortdown; case 14: return l->drag_from >= 0;
    }
    return 0;
}

/* ---------------------------------------------------------------- what a row reports */
long nv_lst_is_sel(long s, long idx) { NvList *l = nl_get(s); return l ? nl_is_sel(l, (int)idx) : 0; }
/* the row was clicked (left): the select rules, the menu closes.  double: a double click (a renamable list starts renaming) */
long nv_lst_clicked(long s, long idx, long dbl) {
    NvList *l = nl_get(s); if (!l) return 0;
    nl_click(l, (int)idx);
    l->active = 1; l->menu_open = 0;
    if (l->rename_idx >= 0 && l->rename_idx != (int)idx) l->rename_idx = -1;
    l->clicked_row = (int)idx; l->clicked_frame = nl_frame;
    if (dbl && l->renamable) l->rename_want = (int)idx;
    return 0;
}
/* the row was clicked with the right button: the menu opens at the pointer (panel coordinates), the row becomes the selection if it was not */
long nv_lst_rclicked(long s, long idx) {
    NvList *l = nl_get(s); if (!l) return 0;
    if (!nl_is_sel(l, (int)idx)) nl_click(l, (int)idx);
    l->active = 1;
    if (l->nmenu == 0 && !l->renamable) return 0;
    NvPRect r[NVP_MAX]; double ww, wh; nvb_get_win(&ww, &wh); nvp_layout(ww, wh, r);
    int p = nvb_current_panel(); double px = 0, py = 0;
    if (p >= 0 && p < NVP_MAX) { px = r[p].x; py = r[p].y; }
    l->menu_open = 1; l->menu_row = (int)idx;
    l->menu_x = (int)(nv_mouse_pos(0) / 100 - px); l->menu_y = (int)(nv_mouse_pos(1) / 100 - py);
    if (l->menu_x < 0) l->menu_x = 0;
    if (l->menu_y < 0) l->menu_y = 0;
    return 0;
}
/* a row asks: am I the one that is renamed?  (name = its text now).  1 = yes, make a TextBox of it */
long nv_lst_renaming(long s, long idx, const char *name) {
    NvList *l = nl_get(s); if (!l) return 0;
    if (l->rename_want == idx && l->rename_idx != idx) { l->rename_idx = (int)idx; l->rename_want = -1; snprintf(l->rename_text, sizeof l->rename_text, "%s", name); }
    return l->rename_idx == idx;
}
long nv_lst_rename_text(long s, const char *t) { NvList *l = nl_get(s); if (l) snprintf(l->rename_text, sizeof l->rename_text, "%s", t); return 0; }
/* how it ended: ok 1 = Enter (the new name is kept for the program), 0 = Esc */
long nv_lst_rename_end(long s, long ok) {
    NvList *l = nl_get(s); if (!l) return 0;
    if (ok) { snprintf(l->rename_new, sizeof l->rename_new, "%s", l->rename_text); l->rename_done = l->rename_idx; l->rename_new_ok = nl_frame; }
    l->rename_idx = -1;
    return 0;
}
const char *nv_lst_str(long s, long which) {
    NvList *l = nl_get(s);
    if (!l) return strdup("");
    switch (which) {
    case 0: return strdup(l->rename_text);
    case 1: return strdup(l->rename_new);
    case 2: return strdup(l->menu_choice ? l->menu_choice : "");
    }
    return strdup("");
}
const char *nv_lst_menu_text(long s, long i) { NvList *l = nl_get(s); return strdup(l && i >= 0 && i < l->nmenu ? l->menu[i] : ""); }
const char *nv_lst_col_text(long s, long i) { NvList *l = nl_get(s); return strdup(l && i >= 0 && i < l->ncol ? l->coltitle[i] : ""); }
long nv_lst_menu_state(long s, long key) {              /* 0 open  1 row  2 x  3 y */
    NvList *l = nl_get(s); if (!l) return 0;
    return key == 0 ? l->menu_open : key == 1 ? l->menu_row : key == 2 ? l->menu_x : l->menu_y;
}
/* a menu item was clicked: i = its number (the built-in "Rename" is item -2).  The menu closes, the choice is kept for this frame and the next */
long nv_lst_menu_pick(long s, long i) {
    NvList *l = nl_get(s); if (!l) return 0;
    free(l->menu_choice); l->menu_choice = nl_dup(i >= 0 && i < l->nmenu ? l->menu[i] : "Rename");
    l->menu_choice_idx = l->menu_row; l->menu_choice_frame = nl_frame;
    if (i == -2) l->rename_want = l->menu_row;
    l->menu_open = 0;
    return 0;
}

/* ---------------------------------------------------------------- Fold / Tree: open folders by path */
static long nl_fold_slot(unsigned long key, int make) {
    unsigned long h = key % NL_FOLDS;
    for (int n = 0; n < NL_FOLDS; n++) {
        unsigned long i = (h + n) % NL_FOLDS;
        if (nl_fold_val[i] == 0) { if (!make) return -1; nl_fold_key[i] = (long)key; return (long)i; }
        if ((unsigned long)nl_fold_key[i] == key) return (long)i;
    }
    return -1;
}
/* the path of a Fold: the folds around it + its title (in a list: of the list; outside: -1) */
long nv_fold_path(long s, const char *title) {
    NvList *l = nl_get(s);
    unsigned long base = l ? nl_hash(l->id, 7) : 1;
    if (l && l->depth > 0 && l->depth <= NL_DEPTH) base = l->path[l->depth - 1];
    if (!l && nl_gdepth > 0 && nl_gdepth <= NL_DEPTH) base = nl_gpath[nl_gdepth - 1];
    unsigned long h = nl_hash(title, base * 31 + 17);
    return (long)(h & 0x3fffffffffffffffUL);
}
long nv_fold_get(long path, long dflt) {
    long i = nl_fold_slot((unsigned long)path, 0);
    if (i < 0) return dflt;
    return nl_fold_val[i] == 2;
}
long nv_fold_set(long path, long open) {
    long i = nl_fold_slot((unsigned long)path, 1);
    if (i >= 0) nl_fold_val[i] = open ? 2 : 1;
    return 0;
}
long nv_fold_enter(long s, long path) {
    NvList *l = nl_get(s);
    if (!l) { if (nl_gdepth < NL_DEPTH) nl_gpath[nl_gdepth] = (unsigned long)path; nl_gdepth++; return 0; }
    if (l->depth < NL_DEPTH) l->path[l->depth] = (unsigned long)path;
    l->depth++;
    return 0;
}
long nv_fold_leave(long s) { NvList *l = nl_get(s); if (!l) { if (nl_gdepth > 0) nl_gdepth--; return 0; } if (l->depth > 0) l->depth--; return 0; }

/* Grid: a row of cells is open (a Layout is begun) between its first and last cell: set < 0 asks, 0 / 1 sets */
long nv_lst_gridopen(long s, long set) { NvList *l = nl_get(s); if (!l) return 0; if (set >= 0) l->open_cols = (int)set; return l->open_cols; }
extern long nvi_esc_raw(void);
long nv_lst_esc(void) { return nvi_esc_raw(); }

/* ---------------------------------------------------------------- Table: sort and column widths */
long nv_tbl_align(long s, long c) { NvList *l = nl_get(s); return l && c >= 0 && c < l->ncol ? l->colalign[c] : 0; }
long nv_tbl_colw(long s, long c) { NvList *l = nl_get(s); return l && c >= 0 && c < l->ncol ? (l->colw[c] > 0 ? l->colw[c] : l->coldecl[c]) : 100; }
long nv_tbl_head_click(long s, long c) {
    NvList *l = nl_get(s); if (!l || c < 0 || c >= l->ncol) return 0;
    if (l->sortcol == c) { if (!l->sortdown) l->sortdown = 1; else { l->sortcol = -1; l->sortdown = 0; } }
    else { l->sortcol = (int)c; l->sortdown = 0; }
    return 0;
}
long nv_tbl_set_sort(long s, long c, long down) { NvList *l = nl_get(s); if (l) { l->sortcol = (int)c; l->sortdown = down ? 1 : 0; } return 0; }
/* a handle between two columns is dragged: dx x100 */
long nv_tbl_resize(long s, long c, long dx100) {
    NvList *l = nl_get(s); if (!l || c < 0 || c >= l->ncol) return 0;
    int w = (int)nv_tbl_colw(s, c) + (int)(dx100 / 100);
    if (w < l->colmin[c]) w = l->colmin[c];
    l->colw[c] = w;
    return 0;
}

/* ---------------------------------------------------------------- reorder by dragging a row */
long nv_lst_drag_step(long s, long idx, long dy100) {
    NvList *l = nl_get(s); if (!l || !l->reorder) return 0;
    if (l->drag_from < 0) { l->drag_from = (int)idx; l->drag_acc = 0; }
    if (l->drag_from == idx) l->drag_acc += dy100 / 100.0;
    l->active = 1;
    return 0;
}
long nv_lst_dragging(long s) { NvList *l = nl_get(s); return l ? l->drag_from : -1; }
long nv_lst_drag_to(long s) {
    NvList *l = nl_get(s); if (!l || l->drag_from < 0) return -1;
    int uh = l->rh < 1 ? 1 : l->rh;
    double d = l->drag_acc / uh;
    int t = l->drag_from + (int)(d < 0 ? d - 0.5 : d + 0.5);
    if (t < 0) t = 0;
    if (l->total > 0 && t > l->total - 1) t = l->total - 1;
    return t;
}

/* ---------------------------------------------------------------- the end of the list in a frame: keys, the end of a drag, the menu keys */
long nv_lst_close(long s) {
    NvList *l = nl_get(s); if (!l) return 0;
    l->total = l->idx;
    if (l->drag_from >= 0 && !nv_mouse_down(0)) {                                   /* the drag ended: the program reads  moved from / to */
        int t = (int)nv_lst_drag_to(s);
        if (t >= 0 && t != l->drag_from) { l->moved_from = l->drag_from; l->moved_to = t; l->moved_frame = nl_frame; }
        l->drag_from = -1; l->drag_acc = 0;
    }
    if (l->menu_open && nv_key_event(0, NVK_Escape, 0, 0, 0)) l->menu_open = 0;
    if (l->active && l->rename_idx < 0) {
        int dir = 0, ext = 0;
        if (nv_key_event(0, NVK_Down, 0, 0, 3)) dir = 1;
        else if (nv_key_event(0, NVK_Up, 0, 0, 3)) dir = -1;
        else if (nv_key_event(NVK_SHIFT, NVK_Down, 0, 0, 3)) { dir = 1; ext = 1; }
        else if (nv_key_event(NVK_SHIFT, NVK_Up, 0, 0, 3)) { dir = -1; ext = 1; }
        if (dir && l->total > 0 && l->selmode > 0) {
            int c = l->cursor < 0 ? (dir > 0 ? -1 : l->total) : l->cursor;
            c += dir; if (c < 0) c = 0; if (c > l->total - 1) c = l->total - 1;
            if (ext && l->selmode == 2) {
                int a = l->anchor < 0 ? c : l->anchor, lo = a < c ? a : c, hi = a < c ? c : a;
                nl_sel_clear(l); for (int i = lo; i <= hi; i++) nl_sel_set(l, i, 1);
            } else { nl_sel_clear(l); nl_sel_set(l, c, 1); l->anchor = c; }
            l->cursor = c;
        }
        if (l->selmode == 2 && nv_key_event(NVK_CMD, NVK_A, 0, 0, 0)) { for (int i = 0; i < l->total; i++) nl_sel_set(l, i, 1); }
        if (l->renamable && l->nsel == 1 && (nv_key_event(0, NVK_F2, 0, 0, 0))) l->rename_want = nl_first_sel(l);
    }
    nl_cur = -1;
    return l->total;
}

/* ---------------------------------------------------------------- what the program asks (by the id of the list) */
static NvList *nl_find(const char *id) { for (int i = 0; i < NL_MAX; i++) if (nl_lists[i].used && !strcmp(nl_lists[i].id, id)) return &nl_lists[i]; return NULL; }
/* which: 0 first selected row (-1 none)  1 how many selected  2 the row clicked in this frame (-1)  3 rows in the list  4 menu row (-1)  5 renamed row in this frame (-1)
          6 moved from (this frame, -1)  7 moved to  8 sort column (-1 none)  9 sort down  10 the row of the last menu choice in this frame (-1)  11 rows selected = 1 when row `a` is selected */
long nv_lst_ask(const char *id, long which, long a) {
    NvList *l = nl_find(id);
    if (!l) return which == 1 || which == 3 || which == 9 || which == 11 ? 0 : -1;
    switch (which) {
    case 0: return nl_first_sel(l);
    case 1: return l->nsel;
    case 2: return l->clicked_frame == nl_frame ? l->clicked_row : -1;
    case 3: return l->total;
    case 4: return l->menu_open ? l->menu_row : -1;
    case 5: return l->rename_new_ok == nl_frame ? l->rename_done : -1;
    case 6: return l->moved_frame == nl_frame || l->moved_frame == nl_frame - 1 ? l->moved_from : -1;
    case 7: return l->moved_frame == nl_frame || l->moved_frame == nl_frame - 1 ? l->moved_to : -1;
    case 8: return l->sortcol;
    case 9: return l->sortdown;
    case 10: return l->menu_choice_frame == nl_frame ? l->menu_choice_idx : -1;
    case 11: return nl_is_sel(l, (int)a);
    }
    return -1;
}
long nv_lst_select(const char *id, long idx, long on) {
    NvList *l = nl_find(id); if (!l) return 0;
    if (on && l->selmode < 2) nl_sel_clear(l);
    nl_sel_set(l, (int)idx, on ? 1 : 0);
    if (on) { l->anchor = l->cursor = (int)idx; }
    return 0;
}
long nv_lst_select_none(const char *id) { NvList *l = nl_find(id); if (l) { nl_sel_clear(l); l->anchor = l->cursor = -1; } return 0; }
const char *nv_lst_ask_str(const char *id, long which) {
    NvList *l = nl_find(id);
    if (!l) return strdup("");
    if (which == 0) return strdup(l->menu_choice_frame == nl_frame ? l->menu_choice : "");
    if (which == 1) return strdup(l->rename_new_ok == nl_frame ? l->rename_new : "");
    return strdup("");
}
long nv_fold_ask(const char *title_path_id, long open_it, long a) { (void)title_path_id; (void)open_it; (void)a; return 0; }

/* the frame counter: nvbtn.c calls this at the start of every frame */
void nvl_begin_frame(int frame) { nl_frame = frame; nl_cur = -1; nl_gdepth = 0; for (int i = 0; i < NL_MAX; i++) if (nl_lists[i].used) { nl_lists[i].open_cols = 0; nl_lists[i].idx = 0; } }
