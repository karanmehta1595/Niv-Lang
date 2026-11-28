/* nvwin.h - the OS layer for windows (B1): the spec of a window as the program wrote it  (window { ... } in main.niv).
   nvwin_core.c   keeps the spec and answers the nv_win_* calls (the same C everywhere: no system header besides libc)
   nvwin_mac.m    opens the real window (Cocoa)          - Mac
   nvwin_none.c   says "needs a Mac"                      - other systems
   Numbers from Niv arrive times 100 (800 -> 80000), so 12.5 pixels is 1250.  -1 = not written.                       */
#ifndef NVWIN_H
#define NVWIN_H

typedef struct NvWinSpec {
    int   used;
    char *title;               /* "" = no title */
    int   titlebar;            /* 1 = shown (default) */
    long  w, h;                /* x100, default 80000 x 60000 */
    long  minw, minh;          /* x100, -1 = not written */
    long  maxw, maxh;
    int   buttons;             /* 1 = the three window buttons are shown (default) */
    int   hide_min, hide_max, hide_close;   /* 1 = that one button is greyed out (!minimise_button ..), 2 = it disappears (!minimise_button_disappear ..) */
    long  btop, bleft;         /* x100, -1 = the system place */
    long  opacity;             /* x100, 0..10000; -1 = not written (fully opaque) */
    long  blur;                /* x100, 0..10000: the N of  blur N  (gaussian); -1 = no blur */
    int   blur_mode;           /* 0 = no blur, 1 = material (written  blur ), 2 = gaussian (written  blur N ) */
    int   opacity_auto;        /* 1 = opacity was not written but blur was: opacity is 80 (set by nv_win_run) */
    int   theme_mode;          /* 0 = not written (the system colour), 1 = one colour, 2 = default, 3 = invert, 4 = light(..) + dark(..) */
    long  theme_l[4], theme_d[4];   /* the colour in light mode / dark mode (mode 1 and 4): r g b = 0..255, a = 0..100 */
    int   has_radius;
    long  radius[4];           /* x100, INSIDE the C code: top-left, top-right, bottom-right, bottom-left (clockwise); the words are tl tr bl br (BOARD ax/ay) and the ui package turns them */
    int   border_mode;         /* 0 = the system border, 1 = no border (!border), 2 = a border of border_w */
    long  border_w;            /* x100 */
    char *border_color;        /* "#RRGGBB" or NULL */
    char *icon_light;          /* picture files of the app icon (.icns / .png), NULL = not written */
    char *icon_dark;
    int   keep_running;
    int   drag_set;            /* 1 = a  drag  word was written (B1c); without a title bar the window moves only by these zones */
    long  drag_t, drag_l, drag_r, drag_b;   /* x100: the width of the zone along that edge, -1 = not written */
    int   drag_all;            /* drag all: the whole window is a grab zone */
    int   remember_size, remember_pos;     /* remember size / remember position: kept between runs (Mac: user defaults of the app) */
    /* B9: many windows.  A KIND is a window as the program wrote it (window { } = kind "main", Window("name", ..) = another kind); a window that is on the screen is an
       INSTANCE of a kind (the first instance is the kind's own handle, more come from New Window / open_window of a `many windows` kind). */
    char *name;                /* "main" or the name written in Window("name", ..) */
    int   kind;                /* the handle of its kind (a kind's own handle = itself) */
    int   instance;            /* 0 = the first window of the kind */
    int   is_open;             /* 1 = open now (the program's view); a kind that is not main starts closed unless `starts open` */
    int   opened;              /* 1 = the system part has made the real window */
    int   close_req, focus_req;/* asked of the system part, done at the end of the frame */
    int   many;                /* open_window makes a NEW window every time (main: New Window works; default 1 for main, 0 for Window(..)) */
    int   floating, modal;     /* float: above the others; modal: the parent takes no input while it is open */
    char *parent_name;         /* child of "name" */
    int   parent;              /* handle of the parent window of this instance, -1 = none */
    int   close_with_parent, quit_on_close, starts_open;
    int   screen;              /* on screen N (1 = first), 0 = not written */
    double ob_l, ob_r, ob_t, ob_b; int ob_init;   /* the outpanel room of the last frame (the window grows by the difference) */
} NvWinSpec;

#define NVW_MAX 32
extern NvWinSpec nvw_specs[NVW_MAX];

/* what the system part must give */
int  nvw_backend_run(NvWinSpec *first);          /* opens the window, runs until the app ends; 0 = ok */
int  nvw_backend_grow(NvWinSpec *first, double dl, double dr, double dt, double db);   /* an outpanel opened / closed: the window gets that much bigger (smaller) on each side (negative = smaller); content keeps its place; stays inside the screen */
int  nvw_backend_content_size(double *w, double *h);   /* the window's content size NOW (after a resize / full screen): 1 = given, 0 = no window yet */
int  nvw_backend_frame(NvWinSpec *first, int is_first);   /* B3: one pass of the loop: (first: opens the window), draws the buttons of the frame that ended, waits for an event; 1 = run the next frame, 0 = the app ended */

/* B9: more windows.  The system part makes / closes / raises the real window of a handle (the spec is nvw_specs[h]); nvw_backend_frame draws every open window
   (it calls nvw_enter(h) before it draws the widgets of that window) and waits for one event. */
int  nvw_backend_open(int h, NvWinSpec *s);
int  nvw_backend_close(int h);
int  nvw_backend_focus(int h);
int  nvw_backend_content_size_of(int h, double *w, double *hh);
/* the core: every window has its own panels, widgets and text boxes; nvw_enter(h) makes the state of window h the live one (nvp_*, nvb_*, nvt_*) */
void nvw_enter(int h);
int  nvw_current(void);
int  nvw_is_open_h(int h);              /* 1 = used and open */
#ifdef __APPLE__
void nvw_mac_enter(void *nswindow);     /* the system part: the window an event came from is entered (its handle is in its identifier "nvw.N") */
#endif
/* the colour of the window for the system look (dark = 1 for dark mode): out = r g b (0..255) and a (0..100).  mode 0 gives out[3] = -1 (no colour written).
   default: dark 1C1C1E, light FFFFFF.  invert: the opposite (dark system -> FFFFFF, light system -> 1C1C1E).  Transparency is NEVER part of default/invert (a = 100). */
void nvw_theme_colour(const NvWinSpec *s, int dark, long out[4]);
/* helpers of the core, also used by the Mac part */
int  nvw_parse_hex(const char *s, double *r, double *g, double *b);   /* "#RGB" "#RRGGBB" (the # may be left out); 1 = ok */
void nvw_dump(FILE *out, NvWinSpec *s, int number);
/* B1c: the grab zones.  (x, y) in window coordinates, y DOWN, w x h = the window.  1 = a press here moves the window (a zone of drag; a window with a
   title bar and no drag word is moved by the system).  The top zone of a bare  drag  is 28. */
int  nvw_drag_hit(const NvWinSpec *s, double w, double h, double x, double y);
/* B1c: the position of a remembered window.  scr = n screens, 4 numbers each (x, y, w, h: the visible area, y DOWN, one common origin); the window frame is
   (x, y, w, h) in the same coordinates.  The window is pulled back ONLY when its title bar (bar high, the full width of the window) cannot be grabbed on ANY
   screen (at least 60 wide and 20 high, or the whole bar / window width when smaller, shows on one screen); half outside is fine.  Pulled back = moved
   into the screen it overlaps most (the first one when none), the smallest move.  1 = changed (*ox, *oy are the new place). */
int  nvw_clamp_pos(double x, double y, double w, double h, const double *scr, int n, double bar, double *ox, double *oy);
double nvw_bar(const NvWinSpec *s);              /* the height of the title bar zone: drag top N, else 28 */
#endif
