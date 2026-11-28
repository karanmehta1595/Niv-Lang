/* nvbtn.h - the buttons of  panel(..).show { Button(..) }  (B3): the spec of each button as the program wrote it, in the frame that runs now.
   show { } runs on every redraw (Karan, BOARD bo): the program asks  nv_win_frame  for each frame; a frame starts with an empty list of buttons, every
   Button(..) in the body adds one, and what the user did in the last frame (click / hover) is read back by  .clicked / .hovered.
   nvbtn.c      the list, the placing, the text for NV_WIN_DUMP (the same C everywhere)
   nvbtn_mac.m  draws them in the window and feeds the mouse back (Cocoa) - Mac
   Numbers from Niv arrive times 100.  -1 = not written.  Colours: r g b = 0..255, a = 0..100.                                                    */
#ifndef NVBTN_H
#define NVBTN_H
#include <stdio.h>
#include "nvpanel.h"
#include "nvtext.h"
#include "nvterm.h"
#include "nvinput.h"

#define NVB_MAX 256
typedef struct NvCol { int mode; long l[4], d[4]; } NvCol;      /* mode 0 = not written, 1 = one colour, 4 = light + dark */

#define NVB_IMGS 8
#define NVB_TXTS 8
/* one image(..) of a Button: the file (light / dark), its size, colour and where it sits (BOARD ci, cw): pl / po: [0] = x, [1] = y;  pl -1 = not written (center), 0 center, 1 left / top, 2 right / bottom;  po = x100 distance from that side */
typedef struct NvImg { char *l, *d; long w, h; NvCol color; int pl[2]; long po[2]; } NvImg;
/* one text(..) of a Button (BOARD ci, cw): the letters, colour (mode 0 = default), size x100 (-1 = not written), bold (-1 = not written, 0 low .. 3 extra) and where it sits */
typedef struct NvTxt { char *s; NvCol color; long size; int bold; int pl[2]; long po[2];
    int style;          /* B11 Text styles: 1 heading, 2 small, 4 mono, 8 italic, 16 underline, 32 selectable, 64 strike */
    int align;          /* B11: -1 not written (the middle), 0 left, 1 center, 2 right (inside the width of the Text) */
} NvTxt;

typedef struct NvBtn {
    int    used, panel;                 /* the panel (handle) it sits in */
    long   w, h;                        /* x100, -1 = not written (40 x 40) */
    NvCol  color, scol;                 /* fill, stroke colour (all sides) */
    NvCol  sside[4];                    /* stroke colour of one side (BOARD cl): top, left, bottom, right; mode 0 = not written (scol counts) */
    long   opacity;                     /* x100 0..10000, -1 = not written */
    long   blur, hblur;                 /* blur N: x100 0..10000 (gaussian, radius N * 0.4 pt), -200 = blur without a number (material), -1 = not written; hblur = inside hover(..) */
    long   stroke[4];                   /* x100: top, left, bottom, right; -1 = not written */
    int    salign;                      /* S40: where the stroke line lies: -1 not written (= inside), 0 inside, 1 center, 2 outside (stroke inside|center|outside) */
    int    has_radius;
    long   radius[4];                   /* x100: tl, tr, bl, br */
    int    has_hover;
    long   pop;                         /* x100: hover(pop 1.4 px) = 140 with pop_px 1; hover(pop 1.2) = 120 scale */
    int    pop_px;
    NvCol  hcolor;
    int    has_press;                   /* clicked(..): the look while the mouse button is down on it (B16) */
    long   ppush, popacity;             /* x100: push N px smaller; opacity; -1 = not written */
    NvCol  pcolor;
    NvCol  hscol;                       /* stroke colour while hovered (hover(stroke color ..)) */
    long   hopacity;                    /* x100, -1 = not written */
    int    nimg, ntxt;                  /* how many image(..) / text(..) the Button has (BOARD cw): up to NVB_IMGS / NVB_TXTS, each with its own size, colour and place */
    NvImg  img[NVB_IMGS];
    NvTxt  txt[NVB_TXTS];
    char  *hover_text;
    int    sys;                         /* 1 = SButton(..): the system's glass button (Liquid Glass on a Mac with NSGlassEffectView, else a normal button) */
    int    kind;                        /* 0 = Button, 1 = Text(..) widget (only text: no fill, no click; its size is worked out from the text and the font size), 2 = TextBox(..) (B7: nvtext.c edits it), 4 = Terminal(..) (B39: nvterm.c) */
    NvTbCfg tb;                         /* TextBox (kind 2): lines, line numbers, mono, password, read only, wrap, char limit (px as the engine wants them; nv_txt_in fills fs / pad / hint) */
    int    tb_slot;                     /* its slot in nvtext.c (the n-th TextBox of the frame) */
    char  *tb_id;                       /* id "name": the box is known by this name, not by its place (B16) */
    NvTermCfg tm;                       /* Terminal (kind 4, B39): run / shell / folder / login / scrollback / cursor .. (nv_term_cfg_* fill it) */
    int    tm_slot;                     /* its slot in nvterm.c */
    char  *tm_id;                       /* id "main": the terminal is known by this name */
    char  *tb_hint;                     /* hint "..": shown while the box is empty */
    NvCol  tb_hintcol;                  /* hint color (mode 0 = a softer default) */
    int    tb_frame;                    /* frame(true) = 1, frame(false) = 0, -1 = not written (off) */
    long   tb_pad;                      /* padding x100, -1 = not written (6 with a frame, else 0) */
    char  *tb_find, *tb_repl, *tb_spans;    /* B11 TextBox: find text "..", replace with "..", the program's colours (lines "from to kind") */
    char  *url;                         /* B11 Link(..): the page / file the click opens (Text kind) */
    int    seq;                         /* the order of writing among the blocks of the panel (plain Buttons and Layouts / groups that are not inside a Layout), -1 = inside a Layout (BOARD cp) */
    int    lay;                         /* the Layout (index in nvb_lays) it was written in, -1 = none */
    /* Rect(..) and the shapes (B8): kind 3.  shape 0 Rect, 1 Circle, 2 Ellipse, 3 Line, 4 Triangle, 5 Star.  Same record as a Button: size / color / opacity / stroke / radius / blur / hover / image / text work */
    int    shape;
    long   angle;                       /* x100 degrees: Rect / Circle / Ellipse / Triangle / Star = turned round its middle (clockwise); Line = the direction (0 = right, 90 = down) */
    long   thick;                       /* Line: thickness x100, -1 = not written (2) */
    int    round_ends;                  /* Line: round ends (1) or flat (0) */
    int    has_from, has_to, has_len;   /* Line: from (x, y) / to (x, y) (inside its own box) / length N were written */
    long   fx, fy, tx, ty, len;         /* x100 */
    int    has_angle;
    long   pts, inner;                  /* Star: points N (x100 of N, -1 = 5), inner N percent x100 (-1 = 40) */
    int    has_place, pax, pay;         /* Rect / shapes: place words of their own (left N .. center): pax 0 left, 1 right, 2 center; pay 0 top, 1 bottom, 2 center */
    long   pox, poy;                    /* x100 distance from that side of the free room */
    int    scr1;                        /* B6: the Scroll (index + 1 in nvb_scrs) it was written in, 0 = none */
    int    flex;                        /* B13: Space(fill): takes what is left of its Layout */
    double x, y, rw, rh;                /* where nvb_place put it */
} NvBtn;

#define NVL_MAX 64
/* Layout(..).show { } (BOARD bm, bn): the buttons written inside are one row (horizontal) or one column (vertical) put at a place of the panel.
   dir: 0 left to right, 1 right to left, 2 top to bottom, 3 bottom to top.  ax: 0 left, 1 right, 2 center;  ay: 0 top, 1 bottom, 2 center.  ox, oy, gap: x100. */
typedef struct NvLay {
    int used, panel, dir, ax, ay; long ox, oy, gap;
    /* Layout inside a Layout (BOARD cr): parent = the Layout it was written in (-1 = none).  A Layout that holds Layouts (nkids > 0) is a ROOM, not a row: it takes the
       panel (or its parent's room) minus what its place words say (left N / top N .. = N from that side), and its Layouts are placed in it.  It holds Layouts OR buttons, not both (nbtn). */
    int parent, nkids, nbtn;
    int seq;                            /* the order of writing among the blocks of the panel (BOARD cp), -1 = inside a Layout */
    /* GroupButtons(..) / SGroup(..) (BOARD cj, ck): a Layout whose buttons sit in ONE capsule.  kind 0 = plain Layout, 1 = GroupButtons (Niv's own glass), 2 = SGroup (the system's Liquid Glass) */
    int    kind;
    long   pad;                         /* x100, -1 = not written (4) */
    long   radius;                      /* x100, -1 = not written (a full capsule: half of the smaller side) */
    NvCol  color, scol;                 /* fill, stroke colour (mode 0 = not written: GroupButtons then uses  color default  at opacity 30) */
    long   opacity, blur, stroke;       /* x100, -1 = not written (opacity 30, blur 40); blur -200 = material */
    long   selected;                    /* the 1-based number of the button of the group that looks selected, 0 = none */
    long   fw, fh;                      /* GroupButtons / SGroup size (B8) x100, -1 = not written (the size of what is inside + padding); the buttons sit in the middle of the capsule */
    int    scr1;                        /* B6: the Scroll (index + 1 in nvb_scrs) it was written in, 0 = none */
    double x, y, w, h;                  /* where nvb_place put the capsule */
} NvLay;
extern NvLay nvb_lays[NVL_MAX];
extern int   nvb_nl;



/* Hold(..) and Scroll(..) (B6, BOARD cx).  A Hold is a Panel inside a panel: its first call is nv_scr_hold_here("id") - the id belongs to that panel for this frame.
   A Scroll(hold "top", "status", release up, release down, coverage "main").show { } lives in the show { } of a panel; its AREA is the whole room of that panel (also under the holds).
   What is written inside it scrolls (vertical), the offset is kept between frames (the n-th Scroll of the frame) and clamped every frame to 0 .. most, with the content of the SAME frame.
   release up = the content starts below the holds above (room = their height) and may go under them; release down = the same below.  No release word = no room, the holds are only drawn on top. */
#define NVS_MAX 16
#define NVS_HOLDS 8
#define NVH_MAX 32
typedef struct NvHold { char id[64]; int panel; } NvHold;
typedef struct NvScr {
    int    used, panel;                 /* the panel (handle) whose show { } it is written in */
    int    nhold;                       /* the hold ids it runs under (hold "a", "b") */
    char   hid[NVS_HOLDS][64];
    int    hpanel[NVS_HOLDS];           /* the panel of that hold in this frame, -1 = nobody wrote that id (room 0) */
    double hx[NVS_HOLDS], hy[NVS_HOLDS], hw[NVS_HOLDS], hh[NVS_HOLDS];   /* where the hold is */
    int    up, down;                    /* release up / release down */
    char   cover[64]; int has_cover;    /* coverage "name" (kept and shown in the dump; no word reads it back yet) */
    double ax, ay, aw, ah;              /* the area */
    double pad_t, pad_b;                /* the room the content leaves for the holds above / below (only with release up / down) */
    double content, maxoff, off;        /* content: from the top of the area to the end of the last thing + pad_b;  maxoff = most the offset can be;  off = now (0 .. maxoff) */
} NvScr;
extern NvScr nvb_scrs[NVS_MAX];
extern int   nvb_ns;
int  nvb_scroll_at(double x, double y);              /* the Scroll whose area has the point (the later one when two do), -1 = none */
int  nvb_scroll_by(double x, double y, double dy);   /* the wheel: moves the Scroll under the point by dy px (dy > 0: the content goes up), stops at both ends; 1 = it moved */
int  nvb_visible(int i);                             /* 1 = button i is (partly) in the area of its Scroll, or is in no Scroll */

extern NvBtn nvb_btns[NVB_MAX];
extern int   nvb_n;                     /* buttons of this frame */
extern char  nvb_clicked[NVB_MAX];      /* what the user did in the frame before (set by the Mac part, or by NV_WIN_CLICK in a test) */
extern char  nvb_hovered[NVB_MAX];
extern char  nvb_rclicked[NVB_MAX], nvb_mclicked[NVB_MAX], nvb_dclicked[NVB_MAX], nvb_pressed[NVB_MAX], nvb_released[NVB_MAX], nvb_dragged[NVB_MAX];   /* B16: what the user did to a widget in the frame before */
extern int   nvb_has_widgets;           /* the program has at least one  .show { }  : it uses nv_win_frame */

void nvb_line_ends(const NvBtn *b, double *bw, double *bh, double *sx, double *sy, double *ex, double *ey);   /* a Line (B8): its box and its two ends inside the box */
#include "nvstroke.h"          /* S40: nvb_stroke_geom, the numbers of a stroke on a frame (header only, plain C) */
void nvb_stroke_geom_of(double W, double H, const double rr[4], const double sw[4], int align, NvStrokeGeom *g);   /* = nvb_stroke_geom, for nvbtn_mac.m */
extern char nvb_env_sfx[16];            /* B9: test env suffix of the window that runs now ("" = window 1) */
void nvb_set_win(double w, double h);   /* the size of the window now (available_width .. need it while the frame runs) */
void nvb_begin_frame(int frame);        /* clear the list; in a dump run, apply NV_WIN_CLICK / NV_WIN_HOVER from frame 2 on */
void nvb_place(double w, double h);     /* the place of every button of this frame (the panels' places come from nvp_layout) */
int  nvb_group_member(int group, int nth);   /* the index in nvb_btns of the nth (0-based) button of a Layout / group, -1 = none */
void nvb_dump(FILE *out, double w, double h);   /* the buttons as text (nothing when there is none) */
int  nvb_hit_events(double x, double y); /* B16: like nvb_hit, but a Text widget counts too (it hears clicks; it does not stop a window drag) */
void nvb_get_win(double *w, double *h);
double nvb_scr_off_cur(void);           /* B12: the offset of the Scroll that runs now (nvlist.c) */
void nvl_begin_frame(int frame);        /* B12: nvlist.c, the frame counter of the lists */
int  nvb_current_panel(void);           /* the panel whose show { } runs now, -1 = none */
int  nvb_hit(double x, double y);       /* the button under the point (window coordinates, y down), -1 = none (last placed frame) */

#ifdef __APPLE__
void nvb_mac_sync(void *nswindow);      /* after a frame: draw the buttons of the frame */
#endif
/* B11: a Link opens its page (the Mac part sets the hook; without it the line `link opened: <url>` is printed) */
void nvb_open_url(const char *url);
extern void (*nvb_url_hook)(const char *url);
#endif
