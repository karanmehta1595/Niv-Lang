/* nvterm.h - the engine of  Terminal(..)  (B39): a real shell (or any program) in a pty, a text grid with ANSI colours / bold / underline / reverse, the cursor, scroll back,
   the alternate screen (vim, less, top), selection + copy, paste, keys -> bytes, many terminals at once.  Plain C, libc only, the same on every machine
   (the Mac part nvterm_mac.m only draws the grid and feeds keys and the mouse in).  nvbtn.c holds the Terminal as a record of the frame (kind 4); what has to live from one
   frame to the next (the pty, the grid, the scroll back, the selection) is kept here, in a slot known by its id ("main") or, without an id, by its place among the terminals.
   A terminal that is not written in a frame (Panel(.., visible false), another tab) is NOT stopped: its program keeps running and its output keeps coming into the grid.            */
#ifndef NVTERM_H
#define NVTERM_H
#include <stdio.h>
#include <stdint.h>

#define NVTERM_MAX 16

/* what the program wrote for one Terminal of this frame (nvbtn.c holds it in the record; nv_term_cfg copies it) */
typedef struct NvTermCfg {
    char   *cmd;            /* run "niv run": a command line (through the shell, -c) - the terminal ends with it;  NULL = an interactive shell */
    char   *shell;          /* shell "zsh": the program of an interactive shell (default: $SHELL, else /bin/sh) */
    char   *folder;         /* folder "~/work" (default: where the program runs) */
    int     login;          /* -1 not written (login shell), 0 / 1 */
    long    scrollback;     /* lines kept above the screen, -1 = not written (2000) */
    int     cursor;         /* 0 block (default), 1 bar, 2 underline */
    int     blink;          /* -1 not written (blinks), 0 / 1 */
    int     read_only;      /* the keys are not sent to the program (the mouse still selects and copies) */
    int     focus_req;      /* take the keyboard when the terminal is first shown */
    int     rows, cols;     /* fixed grid size, 0 = from the size of the box */
    int     keep_open;      /* keep the last screen when the program ends (default 1) ; 0 = the terminal shows nothing about the end */
    double  fs;             /* font size px (13 = default) */
    double  pad;            /* padding px inside the box */
} NvTermCfg;

/* what the drawing part needs of one terminal */
typedef struct NvTermView {
    double bx, by, bw, bh;          /* the box */
    double cx, cy, cw, ch;          /* where the grid starts (box minus padding) and its size */
    double fs, cellw, cellh;        /* font size, one cell */
    int    cols, rows;
    int    focused, running;
    int    curx, cury, cur_visible, cur_style, cur_blink;      /* the cursor in the viewport (cury = -1: scrolled away) */
    int    vofs, sb_n;              /* lines scrolled back, lines kept */
    int    alt;                     /* the alternate screen is shown (vim / less / top) */
    int    has_sel;
} NvTermView;

/* one cell as the drawing part reads it */
typedef struct NvCell { uint32_t cp; uint32_t fg, bg; uint16_t attr; } NvCell;
#define NVA_BOLD   1
#define NVA_DIM    2
#define NVA_ITALIC 4
#define NVA_UNDER  8
#define NVA_BLINK  16
#define NVA_INV    32
#define NVA_HIDDEN 64
#define NVA_STRIKE 128
#define NVA_WIDE   256      /* the first half of a wide letter (the next cell is the second half: cp 0) */
#define NVA_CONT   512      /* the second half of a wide letter */
/* colour of a cell: 0 = the default, (1 << 24) | 0xRRGGBB = true colour, (2 << 24) | n = the n-th of the 256 palette colours */

/* hooks the Mac part sets (without them a Linux test run has its own) */
extern void        (*nvterm_cell_hook)(double fs, double *cellw, double *cellh);
extern void        (*nvterm_clip_set_hook)(const char *s);
extern const char *(*nvterm_clip_get_hook)(void);

/* ---- the frame: nvbtn.c ---- */
void nvterm_begin_frame(void);                      /* the terminals of the frame start again from 0 */
int  nvterm_new_slot(const char *id);               /* the slot of this terminal (made on the first call).  -1 too many, -2 the id is used twice in this frame */
void nvterm_cfg(int slot, const NvTermCfg *c);
void nvterm_geom(int slot, double x, double y, double w, double h);     /* where the box is: the grid gets its size, the program starts (first time) / is told the new size */
int  nvterm_shown(void);                            /* terminals written in the last frame */
int  nvterm_count(void);                            /* terminals that exist (also hidden ones) */
void nvterm_pump(void);                             /* take what every program printed (never waits) and notice programs that ended */
void nvterm_clear_events(void);                     /* after the frame was seen: changed / exited of the old frame go */

/* ---- the calls of the program (libs/ui/terminal.niv) ---- */
long nvterm_info(int slot, int what);               /* 0 changed 1 exited 2 focused 3 running 4 exit code (-1 running) 5 cols 6 rows 7 has selection 8 lines scrolled back 9 bell rang 10 pid */
const char *nvterm_title(int slot);
int  nvterm_find(const char *id);                   /* slot of the terminal with this id, -1 = none */

/* ---- keys and mouse ---- */
int  nvterm_focus_slot(void);                       /* the terminal that has the keyboard, -1 = none */
void nvterm_set_focus(int slot);
int  nvterm_key(int code, int mods, const char *chars);     /* one key (nvkeys.h code, NVK_ mods, the letters it types): 1 = the focused terminal took it */
int  nvterm_type(const char *utf8);                 /* letters typed / pasted without a key: the focused terminal sends them to the program */
int  nvterm_paste(void);                            /* Cmd+V: the clipboard goes to the program (bracketed when the program asked for it) */
int  nvterm_hit(double x, double y);                /* the terminal of this frame under the point, -1 = none */
void nvterm_mouse(int phase, double x, double y, int clicks, int shift);   /* phase 0 down, 1 drag, 2 up */
void nvterm_scroll(double x, double y, double dx, double dy);              /* the wheel over the point */
int  nvterm_dragging(void);
void nvterm_unfocus(void);                          /* a click somewhere that is not a terminal */

/* ---- reading and doing (by id, from Niv) ---- */
long        nvterm_do(const char *id, int what, const char *s);   /* 1 send text 2 clear 3 stop (SIGTERM) 4 focus 5 restart 6 scroll to the end 7 paste 8 copy the selection 9 select all 10 close 11 kill (SIGKILL) 12 unfocus */
const char *nvterm_text(const char *id, int what);  /* 0 screen text 1 selection 2 all text (scrollback + screen) 3 title 4 line of the cursor 5 command */

/* ---- drawing ---- */
int  nvterm_view(int slot, NvTermView *v);
const NvCell *nvterm_cell(int slot, int row, int col);      /* the cell of the viewport (scrolled back or not) */
int  nvterm_selected(int slot, int row, int col);           /* the cell is inside the selection */
void nvterm_rgb(uint32_t spec, int is_fg, int dark, unsigned char rgb[3]);     /* colour spec of a cell -> 0..255 (default = the text colour of the look) */
void nvterm_dump(FILE *o, int slot, int boxno);

/* ---- tests (tests/os/term_test.c): feed bytes as if the program had printed them, read the screen back ---- */
int  nvterm_test_new(int cols, int rows);           /* a terminal without a program */
void nvterm_test_feed(int slot, const char *bytes, int n);
int  nvterm_test_reply(int slot, char *out, int cap);       /* what the engine wrote back to the program (answers to DSR / DA ..), then forgets it */
void nvterm_test_resize(int slot, int cols, int rows);
void nvterm_dump_prepare(void);
#endif
