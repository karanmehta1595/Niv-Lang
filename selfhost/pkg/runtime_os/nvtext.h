/* nvtext.h - the editing engine of  TextBox(..)  (B7): the text, the caret and the selection, the keys, the mouse, undo / redo, the rows (wrapped or not),
   the scroll, the clipboard.  Plain C, no system header besides libc, the same on every machine (the Mac part nvtext_mac.m only draws it and feeds keys and
   the mouse in).  nvbtn.c holds the TextBox as a record of the frame (kind 2); the state that has to live from one frame to the next (text, caret,
   selection, undo, scroll, focus) is kept here, in a slot: the n-th TextBox written in the frame is slot n (so the order of writing is its identity).
   Numbers: px as double here (nvbtn.c converts from x100).                                                                                          */
#ifndef NVTEXT_H
#define NVTEXT_H
#include <stddef.h>
#include <stdio.h>

#define NVT_MAX 64

/* what the program wrote for one TextBox of this frame (nvbtn.c fills it, nvt_cfg copies it) */
typedef struct NvTbCfg {
    int    lines;          /* 1 = one line (the default), N = N rows high, -1 = fill the room that is left */
    int    linenos;        /* line numbers on the left */
    int    mono;           /* monospace font */
    int    password;       /* the letters are shown as dots, copy / cut do nothing */
    int    readonly;       /* no typing; the caret, the selection and copy still work */
    int    wrap;           /* -1 not written (wrap when there are many lines and no line numbers), 0 / 1 */
    int    focus_req;      /* take the focus when the box is first shown */
    long   charlimit;      /* 0 = none; counted in letters */
    double fs;             /* font size px (13 = default) */
    double pad;            /* padding px inside the frame */
    const char *hint;      /* shown while the box is empty (not owned: nvt_cfg copies it) */
    /* B11 (editor) */
    int    secret;         /* a secret field: dots, no copy / cut, no undo history; with `eye` a little eye button shows / hides it */
    int    eye;
    int    search;         /* a search field: magnifier on the left, a clear x on the right (when there is text), Esc clears */
    int    syntax;         /* colours by the kind of the token: 0 none, 1 niv, 2 rust, 3 c, 4 python, 5 json, 6 markdown */
    int    find_bar;       /* Cmd+F opens the find / replace bar inside the box (Cmd+G / Cmd+Shift+G next / previous) */
    int    find_case, find_word;   /* the bar starts with `case sensitive` / `whole word` on */
    int    undo_limit;     /* -1 = 200 (the default), 0 = no undo, N = the last N steps */
    int    tabw;           /* Tab inserts this many spaces in a many-lines box (0 = 4) */
    int    label;          /* Text(.., selectable): a read-only box that is only a label (no frame, its size is the text's) */
    const char *find_text; /* find text "..": the program says what is found (matches are shown); NULL = not written (copied by nvt_cfg) */
    const char *repl_text; /* replace with "..": what Replace puts in */
    const char *spans;     /* the program's colours: lines "from to kind" (kind = a name like keyword or #rrggbb), letters counted in bytes of the utf-8 text (copied by nvt_cfg) */
} NvTbCfg;

/* what the drawing part needs of one slot */
typedef struct NvTbView {
    double bx, by, bw, bh;          /* the box */
    double cx, cy, cw, ch;          /* the room of the text (box minus padding minus the line number gutter) */
    double gutter;                  /* width of the line number column (0 = none) */
    double fs, lh;                  /* font size, line height */
    double sx, sy;                  /* scroll (px) */
    int    mono, password, focused, linenos, readonly, multi;
    const char *text;               /* the real text (utf-8) */
    size_t len, caret, anchor;
    int    nrows, caret_row;
    const char *hint;
    int    changed, entered;        /* what happened in the frame (for the dump) */
    /* B11 */
    double top;                     /* the height of the find bar above the text (0 = no bar) */
    double left_inset, right_inset; /* the magnifier / the clear x and eye take this much of the box (the text room is already smaller by it) */
    int    search, secret, eye, revealed, has_clear;
    int    marked;                  /* a composition (IME) is going on: marked_s .. marked_e is shown underlined */
    size_t marked_s, marked_e;
    int    nmatches, cur_match;     /* find matches (cur_match -1 = none is the current one) */
    int    label;
} NvTbView;

/* the find bar of a box, in window points (the same numbers decide the mouse and the drawing) */
typedef struct NvFindView {
    int    open, replace_row, field;          /* field: 0 = the find field has the keys, 1 = the replace field */
    double x, y, w, h;                        /* the whole bar */
    double qx, qy, qw, qh;                    /* the find field */
    double rx, ry, rw, rh;                    /* the replace field (replace_row only) */
    double bprev[4], bnext[4], bclose[4], bcase[4], bword[4], brepl[4], breplall[4];     /* x y w h of the little buttons */
    const char *query, *with;
    int    f_case, f_word, count, index;      /* index 1-based, 0 = none */
} NvFindView;

/* a font measuring hook (the Mac part sets it): the width in px of text[0..n) */
extern double (*nvt_measure_hook)(const char *s, size_t n, double fs, int mono);
/* the clipboard hooks (the Mac part sets them to NSPasteboard); without them the text box has its own clipboard (a Linux test run) */
extern void        (*nvt_clip_set_hook)(const char *s);
extern const char *(*nvt_clip_get_hook)(void);

/* ---- the frame: nvbtn.c ---- */
void nvt_begin_frame(void);                         /* slot counter back to 0 */
int  nvt_new_slot(void);                            /* the next slot, -1 = too many */
int  nvt_new_slot_id(const char *id);               /* B16: a box with an id "name" keeps its state by that name (-2 = the id is used twice in this frame); NULL = by its place among the boxes without an id */
const char *nvt_slot_id(int slot);
int  nvt_focus_next(int dir);                       /* Tab (1) / Shift+Tab (-1): the next TextBox of the frame gets the keyboard; 1 = it moved */
void nvt_cfg(int slot, const NvTbCfg *c);
void nvt_geom(int slot, double x, double y, double w, double h);
void nvt_clear_events(void);                        /* before the events of a new frame are taken: .entered of the old frame goes */
int  nvt_slots(void);                               /* slots used in the last frame */

/* ---- the calls of the program (libs/ui/textbox.niv) ---- */
int         nvt_pending(int slot);                  /* the text changed (typing, paste, undo ..) since the program last took it */
char       *nvt_take(int slot);                     /* a fresh copy of the text; pending = 0.  The caller keeps it (it is handed to Niv) */
void        nvt_put(int slot, const char *s);       /* the program's text: when it differs from ours it is taken (caret kept inside) */
int         nvt_entered(int slot);                  /* Enter was pressed in a one-line box since the last frame (read once) */
int         nvt_focused(int slot);
void        nvt_note(int slot, int changed, int entered);   /* what the program saw in this frame (for the dump) */

/* ---- keys and mouse (the Mac part, and NV_WIN_TEXT in a test) ---- */
int  nvt_key(const char *spec);                     /* "left", "shift+left", "cmd+a", "alt+backspace", "enter" ..: 1 = a text box took it */
void nvt_type(const char *utf8);                    /* letters typed into the focused box */
void nvt_mouse(int phase, double x, double y, int clicks, int shift);    /* phase 0 down, 1 drag, 2 up; x y in window points */
void nvt_scroll(double x, double y, double dx, double dy);               /* the wheel over the point x y */
int  nvt_hit(double x, double y);                   /* the slot under the point, -1 = none */
int  nvt_dragging(void);                            /* a mouse drag that started in a box is going on */
int  nvt_focus_slot(void);                          /* the focused slot, -1 = none */
void nvt_set_focus(int slot);                       /* -1 = no box has the focus */
void nvt_script_apply(int frame);                   /* test only: NV_WIN_TEXT (frame 2), NV_WIN_TEXT3 (frame 3) .. */

/* ---- B11: colours, find bar, composition (IME), commands of the program ---- */
void nvt_kind_color(int kind, int dark, int *r, int *g, int *b);        /* the colour of a token kind (the same in the dump and on the Mac) */
const char *nvt_kind_name(int kind);
int  nvt_kind_id(const char *name);                  /* -1 = no such kind */
int  nvt_style_run(int slot, size_t off, size_t limit, int *kind, int *rgb, size_t *end);   /* the colour of text[off..end) (end <= limit); rgb -1 = the kind's colour; 0 = no text there */
int  nvt_find_match(int slot, int i, size_t *s, size_t *e);    /* the i-th match (0-based) of the find text; 0 = none */
int  nvt_findbar_view(int slot, NvFindView *f);
int  nvt_marked_active(void);                         /* the focused box has marked text (an input method is composing) */
void nvt_marked_set(const char *s, size_t sel_loc, size_t sel_len);    /* the composition now reads s (utf-8; the little selection inside it is in bytes) */
void nvt_marked_commit(const char *s);               /* the composition ends and s is what it became (s may be "") */
void nvt_marked_unmark(void);
int  nvt_marked_range(int slot, size_t *s, size_t *e);
void nvt_caret_rect(int slot, double *x, double *y, double *h);       /* where the caret is, in window points (the input method puts its list there) */
long nvt_cmd(int slot, int code, long a, long b);    /* what the program may do to a box: undo, redo, find, select .. (the codes are in libs/ui/textbox.niv) ; slot -1 = the clipboard */
long nvt_cmds(int slot, int code, const char *s);
char *nvt_get(int slot, int code);                   /* a fresh copy */
int  nvt_slot_of(const char *id);                    /* the slot of the box with id "name" (-1 = none) */
void nvt_content_size(int slot, double *w, double *h);        /* a label: the size of its text */
void nvt_set_keep_hook(int (*hook)(double x, double y));              /* a click on a Button (etc.) does not take the keyboard from the box: the hook says whether the point is such a widget */

/* ---- drawing ---- */
int    nvt_view(int slot, NvTbView *v);
int    nvt_row(int slot, int r, size_t *s, size_t *e);          /* the bytes of visual row r (the newline is not in it) */
double nvt_width(int slot, size_t from, size_t to);             /* the width of text[from..to) in the font of the slot */
double nvt_caret_x(int slot, int *row);                         /* x (px from the room's left, before scroll) and row of the caret */
void   nvt_dump(FILE *o, int slot, int boxno);
#endif
