/* nvpanel.h - the panels of  nivui { panel(..) }  (B2a): the spec of each panel as the program wrote it, and where it goes in the window.
   nvpanel.c      keeps the specs, answers the nv_pnl_* calls, lays the panels out (the same C everywhere) and prints them for NV_WIN_DUMP
   nvpanel_mac.m  draws them in the real window (Cocoa)          - Mac
   Numbers from Niv arrive times 100 (120 -> 12000).  -1 = not written.  Colours: r g b = 0..255, a = 0..100.            */
#ifndef NVPANEL_H
#define NVPANEL_H
#include <stdio.h>

#define NVP_MAX 64
enum { NVP_LEFT = 0, NVP_RIGHT = 1, NVP_TOP = 2, NVP_BOTTOM = 3, NVP_CENTER = 4 };

typedef struct NvPanel {
    int  used;
    int  kind;                 /* 0 = panel, 1 = outpanel: sits OUTSIDE the content - when open the window is that much bigger, the content keeps its size */
    int  visible;              /* Panel(.., visible x).show { }: 1 = shown (default), 0 = gone: takes no room, draws nothing, its buttons are not made; the dragged size (cur) is kept */
    int  parent;               /* Panel(..) written inside another panel's show { } (BOARD cq): the number of that panel, -1 = a top-level panel.  It sits in what is LEFT of the parent's rect, not of the window */
    int  open;                 /* outpanel: 1 = open (default), 0 = closed (takes no room) */
    int  side;                 /* NVP_LEFT .. NVP_CENTER */
    int  free_mode;            /* 1 = free: measured from the whole area, takes no room.  0 = claim (the default) */
    long fixed;                /* x100: width (left/right) or height (top/bottom); -1 = not written */
    long rmin, rmax;           /* x100: range (min, max); -1 = not written */
    long cur;                  /* x100: the size the person dragged it to (inside range); -1 = not dragged yet (then fixed size / the start of the range) */
    int  frame;                /* -1 = not written, 0 = !frame / frame(false), 1 = frame(true)  (what it shows is not decided yet: only kept) */
    int  color_mode;           /* 0 = not written (no fill: transparent), 1 = one colour, 4 = light + dark */
    long col_l[4], col_d[4];
    long opacity;              /* x100 0..10000, -1 = not written (100) */
    long stroke[4];            /* x100 widths: top, left, bottom, right; -1 = not written (0) */
    int  scol_mode;            /* the colour of the stroke, like color_mode */
    long scol_l[4], scol_d[4];
    int  has_radius;
    long radius[4];            /* x100: top-left, top-right, bottom-left, bottom-right (Karan's order, not clockwise) */
    long pad[4];               /* x100: left, right, top, bottom; -1 = not written */
} NvPanel;

extern NvPanel nvp_panels[NVP_MAX];

typedef struct NvPRect { double x, y, w, h; } NvPRect;

void nvp_outer(double *l, double *r, double *t, double *b);   /* the room the OPEN outpanels want on each side (x pt) - the window is that much bigger than the content */
int  nvp_count(void);                                          /* how many panels the program wrote */
void nvp_layout(double w, double h, NvPRect *out);             /* out[i] for every used panel i (NVP_MAX entries): where it goes in an area of w x h */
void nvp_dump(FILE *out, double w, double h);                  /* the panels as text (nothing when there is none) - used by NV_WIN_DUMP */
/* range panels are resized by dragging their INNER edge (Karan 26 Nov (bv)): left panel from its right edge, right from its left, top from its bottom,
   bottom from its top.  It works with no content in the panel (the handle belongs to the panel, not to what is inside).  A center panel has no range. */
int    nvp_resizable(const NvPanel *p);                        /* 1 = range (min, max) with min < max, and not a center panel */
void   nvp_edge(int i, const NvPRect *r, NvPRect *out);       /* the grab strip (8 pt wide, centred on the inner edge) of panel i drawn in r */
double nvp_size_of(int i);                                    /* the size panel i has now (width of left/right, height of top/bottom) */
int    nvp_set_size(int i, double s);                         /* a new size, clamped into range; 1 = it changed */
int    nvp_drag_by(int i, double dx, double dy);              /* dragging the edge by dx / dy (pointer movement, y down) from the size it had: grows the right way for its side */
int  nvp_shown(int i);                                         /* 1 = panel i is shown: its own visible AND every parent's (a hidden parent hides what is inside it) */
int  nvp_take_changed(void);                                  /* 1 = a panel's visible changed since the last call (the Mac part then draws the panels again) */
void nvp_test_drags(const char *envname);                      /* test only: like NV_PNL_DRAG, but read from this variable, now (NV_WIN_DUMP runs call it in frame 1) */
int  nvp_system_dark(void);                                    /* 1 = the system is in dark mode (NV_WIN_DARK=1 forces it on a machine without a window system) */
void nvp_pick(const NvPanel *p, int dark, long fill[4], long line[4]);   /* the colour of the fill / the stroke for light (0) or dark (1): a = -1 when not written */

/* the Mac part (nvpanel_mac.m); the other systems have no window, so these are never called there */
#ifdef __APPLE__
void nvp_mac_attach(void *nswindow);                           /* puts the panels into a new window */
void nvp_mac_theme(void *nswindow);
void nvp_mac_refresh(void);                                    /* after a frame: when a panel's visible changed, every window draws the panels again */                            /* the system light/dark mode changed: new colours */
#endif
#endif
