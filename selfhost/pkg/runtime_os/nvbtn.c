/* nvbtn.c - the buttons of  panel(..).show { Button(..) }  (B3): the calls that nivc writes (libs/ui/button.niv), the frame list, the placing and the
   NV_WIN_DUMP text.  Plain C, no system header besides libc.                                                                                   */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include "nvbtn.h"
#include "nvpanel.h"

NvBtn nvb_btns[NVB_MAX];
int   nvb_n;
char  nvb_clicked[NVB_MAX];
char  nvb_hovered[NVB_MAX];
int   nvb_has_widgets;
NvLay nvb_lays[NVL_MAX];
int   nvb_nl;
static long nvb_cur_lay = -1;
/* B6: Hold(..) / Scroll(..) */
NvScr nvb_scrs[NVS_MAX];
int   nvb_ns;
static NvHold nvb_holds[NVH_MAX];
static int    nvb_nh;
static long   nvb_cur_scr = -1;
static double nvb_scr_keep[NVS_MAX];            /* the offset of the n-th Scroll of the frame, kept between frames */
/* B13 (containers): the boxes of the frame before (Popover anchors, ScrollTo a widget), what Scroll(.., to ..) saw last, the Scroll numbers of the last placed frame, 256 Int cells for Alert / Tabs */
static double nvb_pbox[NVB_MAX][5];             /* the frame before: x y w h and the y inside its Scroll's content (y + offset - area top) */
static int    nvb_pn;
static double nvb_scr_lastto[NVS_MAX]; static char nvb_scr_hasto[NVS_MAX];
static double nvb_scr_info[NVS_MAX][4];         /* last placed frame: offset, most, content, area height */
static long   nvb_cells[256];
static int  nvb_seq;                    /* the next number of a block (plain Button, Layout / group) written in a panel, BOARD cp */
static double nvb_ww = 800, nvb_wh = 600;
double nvb_scr_off_cur(void) { return (nvb_cur_scr >= 0 && nvb_cur_scr < NVS_MAX) ? nvb_scr_keep[nvb_cur_scr] : 0; }   /* B12: the offset the running Scroll keeps (nvlist.c: which rows are in view) */
void nvb_set_win(double w, double h) { nvb_ww = w; nvb_wh = h; }
void nvb_get_win(double *w, double *h) { *w = nvb_ww; *h = nvb_wh; }
static long nvb_cur_panel = -1;
int nvb_current_panel(void) { return (int)nvb_cur_panel; }
static int  nvb_warned;
static void nvb_fatal(const char *msg) { fflush(stdout); fprintf(stderr, "nivui: %s\n", msg); exit(1); }

static char *nvb_dup(const char *s) {
    size_t n = s ? strlen(s) : 0;
    char *p = (char *)malloc(n + 1);
    if (!p) return NULL;
    if (n) memcpy(p, s, n);
    p[n] = 0;
    return p;
}
static void nvb_free(NvBtn *b) {
    for (int i = 0; i < b->nimg; i++) { free(b->img[i].l); free(b->img[i].d); }
    for (int i = 0; i < b->ntxt; i++) free(b->txt[i].s);
    free(b->hover_text);
    free(b->tb_hint);
    free(b->tb_id);
    free(b->tm_id); free(b->tm.cmd); free(b->tm.shell); free(b->tm.folder);        /* B39: Terminal */
    free(b->tb_find); free(b->tb_repl); free(b->tb_spans); free(b->url);
}
/* the image / the text a call writes into (BOARD cw): make_new starts the next one (image(..) / text(..) written again); a call that finds none makes the first */
static NvImg *nvb_img_cur(NvBtn *b, int make_new) {
    if (make_new || b->nimg == 0) {
        if (b->nimg >= NVB_IMGS) nvb_fatal("a Button holds at most 8 image(..) - put the others in another Button");
        NvImg *im = &b->img[b->nimg++];
        memset(im, 0, sizeof *im);
        im->w = im->h = -1; im->pl[0] = im->pl[1] = -1;
        return im;
    }
    return &b->img[b->nimg - 1];
}
static NvTxt *nvb_txt_cur(NvBtn *b, int make_new) {
    if (make_new || b->ntxt == 0) {
        if (b->ntxt >= NVB_TXTS) nvb_fatal("a Button holds at most 8 text(..) - put the others in another Button");
        NvTxt *t = &b->txt[b->ntxt++];
        memset(t, 0, sizeof *t);
        t->size = -1; t->bold = -1; t->pl[0] = t->pl[1] = -1; t->align = -1;
        return t;
    }
    return &b->txt[b->ntxt - 1];
}

/* the list of one frame starts empty.  In a test run (NV_WIN_DUMP) NV_WIN_CLICK="2,3" says "the user clicked button 2 and 3 of the frame before"
   (numbers as in the dump, from 1); it is applied for frame 2 only.  NV_WIN_HOVER the same for hover. */
char nvb_env_sfx[16];                  /* B9: "" for window 1, "_2" for window 2 .. : NV_WIN_CLICK_2 is the click of window 2 */
static void nvb_env_flags(const char *name0, char *flags) {
    char name[64]; snprintf(name, sizeof name, "%s%s", name0, nvb_env_sfx);
    const char *e = getenv(name);
    while (e && *e) {
        char *end; long k = strtol(e, &end, 10);
        if (end == e) break;
        if (k >= 1 && k <= NVB_MAX) flags[k - 1] = 1;
        e = *end == ',' ? end + 1 : end;
    }
}
static int nvb_nlabels;
/* B11: a click on a Button / Text / Rect does not take the keyboard from a TextBox (the toolbar keeps the selection) */
static int nvb_keeps_focus(double x, double y) {
    for (int i = nvb_n - 1; i >= 0; i--) {
        const NvBtn *b = &nvb_btns[i];
        if (b->kind == 2) continue;
        if (x >= b->x && x < b->x + b->rw && y >= b->y && y < b->y + b->rh) return 1;
    }
    return 0;
}
/* B11: a Link opens its page.  The Mac part sets nvb_url_hook (NSWorkspace); without it (a Linux test run) the line  link opened: <url>  is printed */
void (*nvb_url_hook)(const char *url) = NULL;
void nvb_open_url(const char *url) {
    if (!url || !*url) return;
    if (nvb_url_hook) { nvb_url_hook(url); return; }
    printf("link opened: %s\n", url); fflush(stdout);
}
static void nvb_test_open_links(void) {            /* NV_WIN_CLICK="3" in a test run: the links among them are opened */
    char name[64]; snprintf(name, sizeof name, "NV_WIN_CLICK%s", nvb_env_sfx);
    const char *e = getenv(name);
    while (e && *e) {
        char *end; long k = strtol(e, &end, 10);
        if (end == e) break;
        if (k >= 1 && k <= nvb_n && nvb_btns[k - 1].kind == 1 && nvb_btns[k - 1].url) nvb_open_url(nvb_btns[k - 1].url);
        e = *end == ',' ? end + 1 : end;
    }
}
void nvb_begin_frame(int frame) {
    /* test run: the keys / mouse of NV_WIN_TEXT (frame 2), NV_WIN_TEXT3 (frame 3) .. are applied to the boxes of the frame that just ended; so are NV_WIN_KEYS / NV_WIN_MOUSE (B16, nvinput.c) */
    int dump = getenv("NV_WIN_DUMP") != NULL;
    nvt_set_keep_hook(nvb_keeps_focus);
    nvb_nlabels = 0;
    if (dump && frame == 2) nvb_test_open_links();
    if (dump) { nvi_clear_flags(); memset(nvb_hovered, 0, sizeof nvb_hovered); }
    if (dump && frame >= 2) { nvb_place(nvb_ww, nvb_wh); nvt_script_apply(frame); }
    nvi_begin_frame(frame);
    nvl_begin_frame(frame);
    nvt_begin_frame();
    nvterm_clear_events(); nvterm_begin_frame(); nvterm_pump();          /* B39: the terminals of the last frame are over, the programs in them may have printed more */
    nvb_pn = nvb_n;                                      /* B13: keep where every widget of the frame that just ended was placed */
    for (int i = 0; i < nvb_n && i < NVB_MAX; i++) {
        const NvBtn *q = &nvb_btns[i];
        nvb_pbox[i][0] = q->x; nvb_pbox[i][1] = q->y; nvb_pbox[i][2] = q->rw; nvb_pbox[i][3] = q->rh;
        nvb_pbox[i][4] = q->y;
        if (q->scr1 > 0 && q->scr1 <= NVS_MAX) nvb_pbox[i][4] = q->y + nvb_scr_info[q->scr1 - 1][0] - nvb_scrs[q->scr1 - 1].ay;
    }
    for (int i = 0; i < nvb_n; i++) nvb_free(&nvb_btns[i]);
    memset(nvb_btns, 0, sizeof nvb_btns);
    nvb_n = 0; nvb_cur_panel = -1; nvb_nl = 0; nvb_cur_lay = -1; nvb_seq = 0;
    nvb_ns = 0; nvb_nh = 0; nvb_cur_scr = -1; memset(nvb_scrs, 0, sizeof nvb_scrs);
    if (getenv("NV_WIN_DUMP") && frame == 2) {          /* test run: NV_WIN_SCROLL=120 (the 1st Scroll) or 1:30,2:60 says where the Scrolls are scrolled to in frame 2 */
        const char *e = getenv("NV_WIN_SCROLL");
        int idx = 0;
        while (e && *e) {
            char *end; double v = strtod(e, &end);
            if (end == e) break;
            int which = idx;
            if (*end == ':') { which = (int)v - 1; v = strtod(end + 1, &end); }
            if (which >= 0 && which < NVS_MAX) nvb_scr_keep[which] = v;
            idx++;
            e = *end == ',' ? end + 1 : end;
        }
    }
    if (getenv("NV_WIN_DUMP") && frame == 2) { nvb_env_flags("NV_WIN_CLICK", nvb_clicked); nvb_env_flags("NV_WIN_HOVER", nvb_hovered); }
}

/* ---- the calls of button.niv ---- */
long nv_pnl_begin(long panel) { nvb_cur_panel = panel; nvb_has_widgets = 1; return panel; }

long nv_btn_new(void) {
    if (nvb_cur_panel < 0) {
        fflush(stdout);
        fprintf(stderr, "nivui: Button(..) / SButton(..) / Text(..) is used outside panel(..).show { }  - a button sits in a panel: call the fn that makes it from inside a show { } (BOARD cf)\n");
        exit(1);
    }
    /* Panel(.., visible false): its buttons are not made (the show body runs, the widgets are skipped; -1 = no widget) */
    if (nvb_cur_panel < NVP_MAX && !nvp_shown((int)nvb_cur_panel)) return -1;
    if (nvb_n >= NVB_MAX) {
        if (!nvb_warned) { nvb_warned = 1; fprintf(stderr, "nivui: too many buttons in one frame (%d)\n", NVB_MAX); }
        return -1;
    }
    NvBtn *b = &nvb_btns[nvb_n];
    memset(b, 0, sizeof *b);
    if (nvb_cur_lay >= 0 && nvb_cur_lay < nvb_nl) {
        NvLay *ol = &nvb_lays[nvb_cur_lay];
        if (ol->nkids > 0 && ol->dir != 4) nvb_fatal("a Layout that holds Layouts cannot also hold a Button / Text of its own - Karan will say how they mix (put the Button in a Layout of its own)");
        ol->nbtn++;
    }
    b->used = 1; b->panel = (int)nvb_cur_panel; b->lay = (int)nvb_cur_lay;
    b->scr1 = nvb_cur_scr >= 0 ? (int)nvb_cur_scr + 1 : 0;
    b->seq = nvb_cur_lay >= 0 ? -1 : nvb_seq++;
    b->w = b->h = -1; b->opacity = -1; b->blur = b->hblur = -1; b->hopacity = -1; b->ppush = -1; b->popacity = -1;
    for (int k = 0; k < 4; k++) b->stroke[k] = -1;
    b->salign = -1;
    return nvb_n++;
}

static NvBtn *nvb_get(long id) { return (id >= 0 && id < nvb_n) ? &nvb_btns[id] : NULL; }

/* B11: Text(.., selectable): this Text becomes a read-only TextBox without a frame (its own name "\001labelN", so the numbers of the real TextBoxes do not move): the engine of nvtext.c
   gives it the mouse selection, Cmd+C and the system's text look; its size is the size of the text (a width word wins) */
static double nvb_eff_size(const NvTxt *t);
static void nvb_make_label(NvBtn *p) {
    if (p->kind != 1 || p->ntxt == 0) return;
    NvTxt *t = &p->txt[0];
    const char *s = t->s ? t->s : "";
    int lines = 1; for (const char *c = s; *c; c++) if (*c == '\n') lines++;
    p->kind = 2; p->tb.lines = lines; p->tb.wrap = 0; p->tb.readonly = 1; p->tb.label = 1; p->tb.mono = (t->style & 4) != 0; p->tb.undo_limit = 0;
    p->tb_frame = 0; p->tb_pad = 0;
    char id[32]; snprintf(id, sizeof id, "\001label%d", nvb_nlabels++);
    p->tb_slot = nvt_new_slot_id(id);
    if (p->tb_slot < 0) nvb_fatal("too many TextBox / selectable Text in one frame (64)");
    p->tb.fs = nvb_eff_size(t); p->tb.pad = 0;
    nvt_cfg(p->tb_slot, &p->tb);
    nvt_put(p->tb_slot, s);
    double w, h; nvt_content_size(p->tb_slot, &w, &h);
    if (p->w < 0) p->w = (long)(w * 100.0 + 400.0);
    if (p->h < 0) p->h = (long)(h * 100.0);
    free(t->s); t->s = NULL;
}
/* key: 0 size (a = width, b = height)  1 opacity  10..13 stroke top left bottom right  14 stroke all  15 stroke align (S40: 0 inside, 1 center, 2 outside)  20..23 radius tl tr bl br  24 radius all (starts all 0 first: 25)
        30 hover pop (a = value, b = 1 px / 0 scale)  31 hover opacity  40 image size (a, b)  50 text size  51 text bold (a = 0..3)
        80 blur (a = x100 0..10000, -200 = material)  81 hover blur (the same)  90 SButton (the system's glass button)
        100 / 101 image place x / y (a = mode 0 center, 1 left / top, 2 right / bottom, b = x100 px)  102 / 103 text place x / y
        110 the next image(..) starts (BOARD cw): 40 / 100 / 101 and the image strings and colour after it are for that image   (a text(..) starts with its text string, which 2) */
long nv_btn_num(long id, long key, long a, long b) {
    NvBtn *p = nvb_get(id);
    if (!p) return id;
    switch (key) {
    case 0:
        if (p->kind == 3 && p->shape == 1 && a >= 0 && b >= 0 && a != b) nvb_fatal("Circle is round: size (w, h) needs the same two numbers - for a width and a height that differ write Ellipse(size (w, h))");
        p->w = a; p->h = b; break;
    case 1: p->opacity = a; break;
    case 10: case 11: case 12: case 13: p->stroke[key - 10] = a; break;
    case 14: for (int k = 0; k < 4; k++) p->stroke[k] = a; break;
    case 15: if (a < 0 || a > 2) nvb_fatal("stroke align is inside, center or outside"); p->salign = (int)a; break;      /* S40: stroke inside (0) | center (1) | outside (2) */
    case 20: case 21: case 22: case 23: p->has_radius = 1; p->radius[key - 20] = a; break;
    case 24: p->has_radius = 1; for (int k = 0; k < 4; k++) p->radius[k] = a; break;
    case 25: p->has_radius = 1; for (int k = 0; k < 4; k++) p->radius[k] = 0; break;
    case 30: p->has_hover = 1; p->pop = a; p->pop_px = b != 0; break;
    case 31: p->has_hover = 1; p->hopacity = a; break;
    case 40: { NvImg *im = nvb_img_cur(p, 0); im->w = a; im->h = b; break; }
    case 50: nvb_txt_cur(p, 0)->size = a; break;
    case 51: nvb_txt_cur(p, 0)->bold = (int)a; break;
    case 60: p->has_hover = 1; break;
    case 90: p->sys = 1; break;
    case 100: case 101: { NvImg *im = nvb_img_cur(p, 0); im->pl[key - 100] = (int)a; im->po[key - 100] = b; break; }      /* image place: x / y */
    case 102: case 103: { NvTxt *t = nvb_txt_cur(p, 0); t->pl[key - 102] = (int)a; t->po[key - 102] = b; break; }      /* text place: x / y */
    case 110: nvb_img_cur(p, 1); break;
    case 32: p->has_press = 1; p->ppush = a; break;
    case 33: p->has_press = 1; p->popacity = a; break;
    case 34: p->has_press = 1; if (!p->ppush) p->ppush = 0; break;
    case 80: p->blur = a; break;
    case 81: p->has_hover = 1; p->hblur = a; break;
    case 70: p->kind = 1; break;
    case 200: {            /* TextBox(..): this record is a text box; its slot in nvtext.c is the n-th TextBox of the frame (B7) */
        p->kind = 2; p->tb.lines = 1; p->tb.wrap = -1; p->tb_frame = -1; p->tb_pad = -1; p->tb.undo_limit = -1;
        p->tb_slot = -1;                                         /* the slot is taken in nv_txt_cfg (the end of TextBox(..)): then the id word, if any, is known (B16) */
        break; }
    case 201: p->tb.lines = (int)a; break;                      /* lines N (a >= 1) / lines fill (a = -1) */
    case 202: p->tb.linenos = (int)a; break;
    case 203: p->tb.mono = (int)a; break;
    case 204: p->tb.password = (int)a; break;
    case 205: p->tb.readonly = (int)a; break;
    case 206: p->tb.charlimit = a; break;
    case 207:                                                   /* frame(true / false): true gives the box a default look where nothing else is written */
        p->tb_frame = (int)a;
        if (a) {
            for (int k = 0; k < 4; k++) if (p->stroke[k] < 0) p->stroke[k] = 100;
            if (!p->has_radius) { p->has_radius = 1; for (int k = 0; k < 4; k++) p->radius[k] = 600; }
            if (!p->scol.mode && !p->sside[0].mode) { p->scol.mode = 4; p->scol.l[0] = p->scol.l[1] = p->scol.l[2] = 0; p->scol.l[3] = 20; p->scol.d[0] = p->scol.d[1] = p->scol.d[2] = 255; p->scol.d[3] = 25; }
        }
        break;
    case 208: p->tb_pad = a; break;
    case 209: p->tb.wrap = (int)a; break;
    case 210: p->tb.focus_req = (int)a; break;
    case 211: p->w = a; break;                                  /* width (one side; size sets both) */
    case 212: p->h = a; break;
    case 400: p->kind = 4; p->tm.login = -1; p->tm.scrollback = -1; p->tm.blink = -1; p->tm.keep_open = 1; p->tm.fs = -1; p->tm.pad = -1; p->tm_slot = -1; break;      /* B39: Terminal(..) */
    /* B11: the editor words (700..719) */
    case 700: p->tb.secret = (int)a; break;                     /* secret */
    case 701: p->tb.eye = (int)a; break;                        /* eye */
    case 702: p->tb.search = (int)a; break;                     /* search field */
    case 703: p->tb.syntax = (int)a; break;                     /* syntax: 1 niv 2 rust 3 c 4 python 5 json 6 markdown */
    case 704: p->tb.find_bar = (int)a; break;
    case 705: p->tb.find_case = (int)a; break;
    case 706: p->tb.find_word = (int)a; break;
    case 707: p->tb.undo_limit = (int)a; break;
    case 708: p->tb.tabw = (int)a; break;
    case 710: { NvTxt *t = nvb_txt_cur(p, 0); t->style |= (int)a; break; }          /* Text styles (bits) */
    case 711: { NvTxt *t = nvb_txt_cur(p, 0); t->align = (int)a; break; }           /* Text align: 0 left 1 center 2 right */
    case 713: nvb_make_label(p); break;                                              /* Text(.., selectable): this Text becomes a read-only label box */
    /* B8: Rect(..) and the shapes (reserved keys 300..349) */
    case 300: p->kind = 3; p->shape = (int)a; p->thick = -1; p->pts = -1; p->inner = -1; break;   /* this record is a Rect (0) / Circle (1) / Ellipse (2) / Line (3) / Triangle (4) / Star (5) */
    case 301: p->angle = a; p->has_angle = 1; break;
    case 302: p->thick = a; break;
    case 303: p->round_ends = (int)a; break;
    case 304: p->has_from = 1; p->fx = a; p->fy = b; break;
    case 305: p->has_to = 1; p->tx = a; p->ty = b; break;
    case 306: p->has_len = 1; p->len = a; break;
    case 307: p->pts = a; break;
    case 308: p->inner = a; break;
    case 310: case 311: p->has_place = 1; p->pax = key == 310 ? 0 : 1; p->pox = a; break;           /* left N / right N */
    case 312: case 313: p->has_place = 1; p->pay = key == 312 ? 0 : 1; p->poy = a; break;           /* top N / bottom N */
    case 350: p->flex = 1; break;                                                                  /* B13: Space(fill): takes what is left of its Layout */
    case 314: p->has_place = 1; if (a != 1) p->pax = 2; if (a != 0) p->pay = 2; break;              /* center (a 2) / center x (0) / center y (1) */           /* Text(..): a text widget */       /* hover(..) written (maybe with nothing in it) */
    }
    return id;
}

/* which: 0 fill colour  1 stroke colour  2 hover colour  3 image colour  4 text colour  5 hover stroke colour  10..13 stroke colour of one side (top left bottom right) */
long nv_btn_col(long id, long which, long mode, long lr, long lg, long lb, long la, long dr, long dg, long db, long da) {
    NvBtn *p = nvb_get(id);
    if (!p) return id;
    NvCol *c = which == 0 ? &p->color : which == 1 ? &p->scol : which == 2 ? &p->hcolor : which == 3 ? &nvb_img_cur(p, 0)->color : which == 5 ? &p->hscol : which == 6 ? &p->tb_hintcol : which == 7 ? &p->pcolor
             : (which >= 10 && which <= 13) ? &p->sside[which - 10] : &nvb_txt_cur(p, 0)->color;
    if (which == 2 || which == 5) p->has_hover = 1;
    if (which == 7) p->has_press = 1;
    c->mode = (int)mode;
    c->l[0] = lr; c->l[1] = lg; c->l[2] = lb; c->l[3] = la;
    c->d[0] = dr; c->d[1] = dg; c->d[2] = db; c->d[3] = da;
    return id;
}

/* which: 0 image (light), 1 image (dark), 2 text, 3 hover_text.  An image written once (light = dark) is given twice. */
/* the kind of picture a file name says: svg is a vector picture (drawn at any size, thin lines stay sharp); the others are raster (png jpg jpeg webp gif bmp tiff heic).  NULL = not a picture */
static const char *nvb_img_kind(const char *path) {
    const char *dot = strrchr(path, '.');
    if (!dot) return NULL;
    static const char *known[] = {"svg", "png", "jpg", "jpeg", "webp", "gif", "bmp", "tiff", "tif", "heic"};
    for (size_t i = 0; i < sizeof known / sizeof *known; i++) {
        const char *a = dot + 1, *b = known[i];
        while (*a && *b && (*a | 32) == *b) { a++; b++; }
        if (!*a && !*b) return known[i];
    }
    return NULL;
}
static char nvb_img_seen[16][512];
static int  nvb_img_nseen;
static void nvb_check_image(const char *path) {
    if (!nvb_img_kind(path)) {
        fflush(stdout);
        fprintf(stderr, "nivui: image '%s' is not a picture file I know - the file name ends in svg, png, jpg, jpeg, webp, gif, bmp, tiff or heic\n", path);
        exit(1);
    }
    for (int i = 0; i < nvb_img_nseen; i++) if (strcmp(nvb_img_seen[i], path) == 0) return;
    if (nvb_img_nseen < 16 && strlen(path) < 512) strcpy(nvb_img_seen[nvb_img_nseen++], path);
    FILE *f = fopen(path, "rb");
    if (!f) { fflush(stdout); fprintf(stderr, "nivui: image file '%s' is not found (a path is from the folder the program is run in) - the button is drawn without it\n", path); return; }
    fclose(f);
}

long nv_btn_str(long id, long which, const char *s) {
    NvBtn *p = nvb_get(id);
    if (!p) return id;
    if (which <= 1 && s) nvb_check_image(s);
    if (which >= 20 && which <= 23) {                                   /* B11: find text, replace with, colours (appended, one line each), the url of a Link */
        if (which == 22) {
            size_t ol = p->tb_spans ? strlen(p->tb_spans) : 0, sl = s ? strlen(s) : 0;
            p->tb_spans = (char *)realloc(p->tb_spans, ol + sl + 2); memcpy(p->tb_spans + ol, s ? s : "", sl); p->tb_spans[ol + sl] = '\n'; p->tb_spans[ol + sl + 1] = 0;
            return id;
        }
        char **sl2 = which == 20 ? &p->tb_find : which == 21 ? &p->tb_repl : &p->url;
        free(*sl2); *sl2 = nvb_dup(s ? s : "");
        return id;
    }
    char **slot = which == 0 ? &nvb_img_cur(p, 0)->l : which == 1 ? &nvb_img_cur(p, 0)->d : which == 2 ? &nvb_txt_cur(p, 1)->s : which == 4 ? &p->tb_hint : which == 5 ? &p->tb_id : &p->hover_text;     /* which 2 = text(..): always the next text */
    free(*slot); *slot = nvb_dup(s);
    return id;
}

long nv_btn_clicked(long id) { return (id >= 0 && id < NVB_MAX && nvb_clicked[id]) ? 1 : 0; }
long nv_btn_hovered(long id) { return (id >= 0 && id < NVB_MAX && nvb_hovered[id]) ? 1 : 0; }

/* ---- Layout(..) calls (libs/ui/button.niv) ---- */

long nv_lay_new(void) {
    if (nvb_cur_panel < 0) nvb_fatal("Layout(..) is used outside panel(..).show { }  - a Layout sits in a panel: call the fn that makes it from inside a show { }");
    if (nvb_cur_panel < NVP_MAX && !nvp_shown((int)nvb_cur_panel)) return -1;       /* Panel(.., visible false) */
    if (nvb_nl >= NVL_MAX) nvb_fatal("too many Layouts in one frame (64)");
    NvLay *l = &nvb_lays[nvb_nl];
    memset(l, 0, sizeof *l);
    l->used = 1; l->panel = (int)nvb_cur_panel; l->dir = 2; l->parent = -1; l->seq = -1;
    l->scr1 = nvb_cur_scr >= 0 ? (int)nvb_cur_scr + 1 : 0;
    if (nvb_cur_lay >= 0 && nvb_cur_lay < nvb_nl) {              /* a Layout inside a Layout (BOARD cr) */
        NvLay *ol = &nvb_lays[nvb_cur_lay];
        if (ol->nbtn > 0 && ol->dir != 4) nvb_fatal("a Layout that holds a Button / Text cannot also hold a Layout - Karan will say how they mix (put the Buttons in a Layout of their own)");
        ol->nkids++;
        l->parent = nvb_cur_lay;
    } else l->seq = nvb_seq++;
    l->pad = l->radius = l->opacity = l->blur = l->stroke = -1;
    l->fw = l->fh = -1;
    return nvb_nl++;
}
/* key: 6 kind (1 GroupButtons, 2 SGroup)  7 padding  8 radius  9 opacity  10 blur  11 stroke  12 selected (the 1-based button of the group)   (all x100 but kind / selected)
   key: 0 direction (a = 0..3)  1 horizontal place (a = 0 left, 1 right, 2 center)  2 vertical place (0 top, 1 bottom, 2 center)  3 x offset  4 y offset  5 gap */
long nv_lay_num(long id, long key, long a) {
    if (id < 0 || id >= nvb_nl) return id;
    NvLay *l = &nvb_lays[id];
    switch (key) {
    case 0: l->dir = (int)a; break;
    case 1: l->ax = (int)a; break;
    case 2: l->ay = (int)a; break;
    case 3: l->ox = a; break;
    case 4: l->oy = a; break;
    case 5: l->gap = a; break;
    case 6: l->kind = (int)a; break;                 /* 1 GroupButtons, 2 SGroup */
    case 7: l->pad = a; break;
    case 8: l->radius = a; break;
    case 9: l->opacity = a; break;
    case 10: l->blur = a; break;                     /* x100 0..10000, -200 = material */
    case 11: l->stroke = a; break;
    case 12: l->selected = a; break;
    case 13: l->fw = a; break;                        /* size / width: the capsule's width x100 (B8) */
    case 14: l->fh = a; break;                        /* size / height */
    }
    return id;
}
/* which: 0 fill colour  1 stroke colour  (the same colour record as a button's) */
long nv_lay_col(long id, long which, long mode, long lr, long lg, long lb, long la, long dr, long dg, long db, long da) {
    if (id < 0 || id >= nvb_nl) return id;
    NvLay *l = &nvb_lays[id];
    NvCol *c = which == 0 ? &l->color : &l->scol;
    c->mode = (int)mode;
    c->l[0] = lr; c->l[1] = lg; c->l[2] = lb; c->l[3] = la;
    c->d[0] = dr; c->d[1] = dg; c->d[2] = db; c->d[3] = da;
    return id;
}
long nv_lay_begin(long id) { nvb_cur_lay = id; return 1; }
long nv_lay_end(void) { nvb_cur_lay = (nvb_cur_lay >= 0 && nvb_cur_lay < nvb_nl) ? nvb_lays[nvb_cur_lay].parent : -1; return 0; }

/* ---- Hold(..) / Scroll(..) calls (libs/ui/scroll.niv, B6).  nivc turns  Hold("top", top 48, ..).show { .. }  into a Panel inside the panel whose first call is
   scr_hold_here("top");  Scroll(hold "top", release up, ..).show { .. }  becomes  if scr_begin(scr_up(scr_hold(scr_new(), "top"))) { ..  scr_end() } ---- */
long nv_scr_hold_here(const char *id) {
    if (nvb_cur_panel < 0) nvb_fatal("Hold(..) is used outside Panel(..).show { }  - a Hold is a Panel inside the show { } of a panel");
    if (!id || !*id) nvb_fatal("Hold(..) needs an id in quotes first, like  Hold(\"top\", top 48)");
    if (strlen(id) >= 64) nvb_fatal("a Hold id is at most 63 letters");
    for (int i = 0; i < nvb_nh; i++) if (strcmp(nvb_holds[i].id, id) == 0) {
        fflush(stdout); fprintf(stderr, "nivui: two Hold(..) have the id \"%s\" - every Hold of a frame has an id of its own\n", id); exit(1);
    }
    if (nvb_nh >= NVH_MAX) nvb_fatal("too many Hold(..) in one frame (32)");
    strcpy(nvb_holds[nvb_nh].id, id); nvb_holds[nvb_nh].panel = (int)nvb_cur_panel; nvb_nh++;
    return 0;
}
long nv_scr_new(void) {
    if (nvb_cur_panel < 0) nvb_fatal("Scroll(..) is used outside Panel(..).show { }  - a Scroll sits in the show { } of a panel");
    if (nvb_cur_panel < NVP_MAX && !nvp_shown((int)nvb_cur_panel)) return -1;        /* Panel(.., visible false): nothing is made */
    if (nvb_ns >= NVS_MAX) nvb_fatal("too many Scroll(..) in one frame (16)");
    NvScr *s = &nvb_scrs[nvb_ns];
    memset(s, 0, sizeof *s);
    s->used = 1; s->panel = (int)nvb_cur_panel;
    for (int k = 0; k < NVS_HOLDS; k++) s->hpanel[k] = -1;
    s->off = nvb_scr_keep[nvb_ns];
    return nvb_ns++;
}
long nv_scr_hold(long id, const char *hold) {
    if (id < 0 || id >= nvb_ns) return id;
    NvScr *s = &nvb_scrs[id];
    if (!hold || !*hold || strlen(hold) >= 64) nvb_fatal("hold needs the id of a Hold in quotes (at most 63 letters), like  hold \"top\"");
    for (int k = 0; k < s->nhold; k++) if (strcmp(s->hid[k], hold) == 0) { fflush(stdout); fprintf(stderr, "nivui: Scroll(hold \"%s\", ..) names the same Hold twice\n", hold); exit(1); }
    if (s->nhold >= NVS_HOLDS) nvb_fatal("a Scroll runs under at most 8 holds");
    strcpy(s->hid[s->nhold++], hold);
    return id;
}
/* key 0: release up, key 1: release down (a = 1) */
long nv_scr_flag(long id, long key, long a) {
    if (id < 0 || id >= nvb_ns) return id;
    NvScr *s = &nvb_scrs[id];
    if (key == 0) s->up = a != 0; else if (key == 1) s->down = a != 0;
    return id;
}
long nv_scr_cover(long id, const char *name) {
    if (id < 0 || id >= nvb_ns) return id;
    NvScr *s = &nvb_scrs[id];
    if (name && strlen(name) < 64) { strcpy(s->cover, name); s->has_cover = 1; }
    return id;
}
long nv_scr_begin(long id) {
    if (id < 0 || id >= nvb_ns) return 0;
    if (nvb_cur_scr >= 0) nvb_fatal("a Scroll inside a Scroll: Karan will say how they work together");
    nvb_cur_scr = id;
    return 1;
}
long nv_scr_end(void) { nvb_cur_scr = -1; return 0; }


/* ---- B13 (containers): Scroll(.., to ..), reading the Scrolls, the boxes of the frame before, cells ---- */
/* Scroll(.., to 300): the Scroll goes to that offset (x100 px) when the number is NEW (the first frame, or a different number than the frame before); `to end` = a very big number (clamped), `to top` = 0 */
long nv_scr_to(long id, long v) {
    if (id < 0 || id >= nvb_ns) return id;
    if (!nvb_scr_hasto[id] || nvb_scr_lastto[id] != (double)v) {
        nvb_scr_hasto[id] = 1; nvb_scr_lastto[id] = (double)v;
        nvb_scr_keep[id] = v / 100.0; nvb_scrs[id].off = v / 100.0;
    }
    return id;
}
/* scroll_to(n, px): the n-th Scroll (1 = the first of the frame) goes to px at once (clamped 0 .. most when the frame is placed) */
long nv_scr_goto(long n, long v) { if (n >= 1 && n <= NVS_MAX) nvb_scr_keep[n - 1] = v / 100.0; return n; }
/* scroll_to_widget(n, w, margin): the n-th Scroll shows widget w (its number in the frame before) margin px below the top of the area */
long nv_scr_goto_widget(long n, long w, long margin) {
    if (n < 1 || n > NVS_MAX || w < 0 || w >= nvb_pn || w >= NVB_MAX) return -1;
    nvb_scr_keep[n - 1] = nvb_pbox[w][4] - margin / 100.0;
    return n;
}
/* which: 0 offset  1 most  2 content  3 area height  (x100, of the last placed frame; 0 when there is no such Scroll) */
long nv_scr_get(long n, long which) {
    if (n < 1 || n > NVS_MAX || which < 0 || which > 3) return 0;
    return (long)(nvb_scr_info[n - 1][which] * 100.0 + 0.5);
}
/* the box of widget w in the frame before: which 0 x  1 y  2 width  3 height  (x100); -1 = there was no such widget (the first frame) */
long nv_cn_box(long w, long which) {
    if (w < 0 || w >= nvb_pn || w >= NVB_MAX || which < 0 || which > 3) return -100;
    return (long)(nvb_pbox[w][which] * 100.0 + (nvb_pbox[w][which] < 0 ? -0.5 : 0.5));
}
long nv_cn_set(long slot, long v) { if (slot >= 0 && slot < 256) nvb_cells[slot] = v; return v; }
long nv_cn_get(long slot) { return (slot >= 0 && slot < 256) ? nvb_cells[slot] : 0; }

/* ---- the size of the room: which 0 available_width  1 available_height  2 frame_width  3 frame_height (x100).  frame = the panel the show { } is in; available = frame
   minus what the buttons already written in this panel take (rows count their widths, columns and the plain stack their heights) ---- */
/* the room a Text(..) takes: the real width needs the font (the Mac part), so it is worked out from the letters: 0.55 of the font size for each, a line is 1.3 times the font size (13 = the default font size) */
static double nvb_eff_size(const NvTxt *t) { return t->size >= 0 ? t->size / 100.0 : (t->style & 1) ? 22.0 : (t->style & 2) ? 11.0 : 13.0; }     /* B11: heading = 22, small = 11 where no size is written */
static double nvb_tfs(const NvBtn *b) { return b->ntxt > 0 ? nvb_eff_size(&b->txt[0]) : 13.0; }
static double nvb_tw(const NvBtn *b) {
    double fs = nvb_tfs(b);
    int letters = 0;
    for (const unsigned char *c = (const unsigned char *)((b->ntxt > 0 && b->txt[0].s) ? b->txt[0].s : ""); *c; c++) if ((*c & 0xC0) != 0x80) letters++;
    double f = 0.55;
    if (b->ntxt > 0 && (b->txt[0].style & 4)) f = 0.6;                       /* mono */
     else if (b->ntxt > 0 && (b->txt[0].style & 1)) f = 0.6;       /* a heading is wider */
    return letters * fs * f;
}
/* TextBox (B7): width not written = 280 (a box with many lines takes the whole free width of its row / column when it is placed in the flow); height not written = the lines
   (lines N rows; one line = 1) of 1.3 x the font size, plus the padding on both sides; lines fill takes the free height in the flow (10 rows where there is no flow) */
static double nvb_tbpad(const NvBtn *b) { return b->tb_pad >= 0 ? b->tb_pad / 100.0 : (b->tb_frame == 1 ? 6.0 : 0.0); }
static double nvb_tbh(const NvBtn *b) { int n = b->tb.lines < 0 ? 10 : (b->tb.lines < 1 ? 1 : b->tb.lines); return n * nvb_tfs(b) * 1.3 + 2 * nvb_tbpad(b); }
/* a Line (B8): its box is the box round the two ends + the thickness.  (sx, sy) -> (ex, ey) are the ends inside that box.  from / to: points of the program (only their difference counts);
   length N + angle A (0 = right, 90 = down); nothing written = 40 long, flat to the right.  The box is not turned: a Line's angle is built into its ends. */
static void nvb_line(const NvBtn *b, double *bw, double *bh, double *sx, double *sy, double *ex, double *ey) {
    double t = b->thick >= 0 ? b->thick / 100.0 : 2.0, dx, dy;
    if (b->has_from && b->has_to) { dx = (b->tx - b->fx) / 100.0; dy = (b->ty - b->fy) / 100.0; }
    else {
        double len = b->has_len ? b->len / 100.0 : 40.0, a = (b->has_angle ? b->angle / 100.0 : 0.0) * 3.14159265358979323846 / 180.0;
        dx = len * cos(a); dy = len * sin(a);
        if (fabs(dx) < 1e-9) dx = 0;
        if (fabs(dy) < 1e-9) dy = 0;
    }
    *bw = fabs(dx) + t; *bh = fabs(dy) + t;
    *sx = (dx >= 0 ? 0 : -dx) + t / 2; *sy = (dy >= 0 ? 0 : -dy) + t / 2;
    *ex = *sx + dx; *ey = *sy + dy;
}
void nvb_line_ends(const NvBtn *b, double *bw, double *bh, double *sx, double *sy, double *ex, double *ey) { nvb_line(b, bw, bh, sx, sy, ex, ey); }
/* S40: the Mac part calls this one (a plain function that tests/os/link_check.sh can find); the numbers are in nvstroke.h, tested on Linux by tests/os/stroke_geom_test.c */
void nvb_stroke_geom_of(double W, double H, const double rr[4], const double sw[4], int align, NvStrokeGeom *g) { nvb_stroke_geom(W, H, rr, sw, align, g); }
static double nvb_bw(const NvBtn *b) {
    if (b->kind == 3 && b->shape == 3) { double w, h, a, c2, d, e; nvb_line(b, &w, &h, &a, &c2, &d, &e); return w; }
    return b->w >= 0 ? b->w / 100.0 : b->kind == 1 ? nvb_tw(b) : b->kind == 2 ? 280.0 : b->kind == 4 ? 480.0 : 40.0;
}
static double nvb_bh(const NvBtn *b) {
    if (b->kind == 3 && b->shape == 3) { double w, h, a, c2, d, e; nvb_line(b, &w, &h, &a, &c2, &d, &e); return h; }
    return b->h >= 0 ? b->h / 100.0 : b->kind == 1 ? nvb_tfs(b) * 1.3 : b->kind == 2 ? nvb_tbh(b) : b->kind == 4 ? 240.0 : 40.0;
}
static double nvb_pad(const NvLay *l) { return l->kind ? (l->pad >= 0 ? l->pad / 100.0 : 4.0) : 0.0; }
long nv_ui_space(long which) {
    if (nvb_cur_panel < 0) nvb_fatal("available_width / frame_width .. are used outside panel(..).show { }  - they measure the panel of a show { }");
    NvPRect r[NVP_MAX];
    nvp_layout(nvb_ww, nvb_wh, r);
    double fw = r[nvb_cur_panel].w, fh = r[nvb_cur_panel].h, tw = 0, th = 0;
    int seen_in[NVL_MAX] = {0};
    for (int i = 0; i < nvb_n; i++) {
        const NvBtn *b = &nvb_btns[i];
        if (b->panel != nvb_cur_panel) continue;
        if (b->scr1 != (nvb_cur_scr >= 0 ? (int)nvb_cur_scr + 1 : 0)) continue;       /* a Scroll has its own room: what is outside it does not count inside, and the other way round */
        if (b->lay < 0) { th += nvb_bh(b); continue; }
        const NvLay *l = &nvb_lays[b->lay];
        double gap = seen_in[b->lay]++ ? l->gap / 100.0 : 0;
        double padx = (l->kind && gap == 0 && seen_in[b->lay] == 1) ? 2 * nvb_pad(l) : 0;     /* a group's capsule takes its padding once */
        if (l->kind && ((l->dir < 2 && l->fw >= 0) || (l->dir >= 2 && l->fh >= 0))) {       /* a group with a written size takes that size, once (B8) */
            if (seen_in[b->lay] == 1) { if (l->dir < 2) tw += l->fw / 100.0; else th += l->fh / 100.0; }
            continue;
        }
        if (l->dir < 2) tw += nvb_bw(b) + gap + padx; else th += nvb_bh(b) + gap + padx;
    }
    double v = which == 0 ? fw - tw : which == 1 ? fh - th : which == 2 ? fw : fh;
    if (v < 0) v = 0;
    return (long)(v * 100.0 + 0.5);
}

/* ---- placing (BOARD cp, cu): the blocks of a panel - plain Buttons, Layouts, GroupButtons, SGroups that are not written inside a Layout - take the room they need and
   the next block starts AFTER them, in the order they were written (nothing lies over another).  A block is a row (left to right / right to left; GroupButtons and SGroup
   are rows unless they say top to bottom) or a column (top to bottom / bottom to top; a plain Layout and a plain Button).
   What is free for a block = the panel minus what the blocks before it took along its own way:
     a row after a row           : right of the row before   (its  left N / right N / center  count inside that free room: left N = N px after the block before)
     a column after a column     : under the column before   (top N / bottom N / center the same way)
     a column after a row        : under the row (the row's tallest block)
     a row after a column        : right of the column (the column's widest block)
   The words of the OTHER way (top N for a row, left N for a column) are from the panel's edge.  The first block starts at the panel's edge.
   A block with right N / bottom N sits at the far end of the free room and the free room ends before it.
   A Layout inside a Layout (BOARD cr) is placed in the room of the Layout it was written in, as before. ---- */
typedef struct NvFlow { int axis; double ex, ey, rx, by, rowb, colr; } NvFlow;     /* axis: 0 nothing placed yet, 1 the last block is a row, 2 a column */

/* the size of the box of Layout / group k (its buttons are placed already: rw rh) */
static void nvb_lay_size(int k, double *ow, double *oh) {
    const NvLay *l = &nvb_lays[k];
    int horiz = l->dir < 2;
    double gap = l->gap / 100.0, bw = 0, bh = 0, along = 0;
    int cnt = 0;
    if (l->dir == 4) {            /* B13 Layer: the members lie over each other: the box is the biggest of them */
        for (int i = 0; i < nvb_n; i++) { const NvBtn *b = &nvb_btns[i]; if (b->lay != k) continue; if (b->rw > bw) bw = b->rw; if (b->rh > bh) bh = b->rh; }
        *ow = bw; *oh = bh; return;
    }
    for (int i = 0; i < nvb_n; i++) {
        const NvBtn *b = &nvb_btns[i];
        if (b->lay != k) continue;
        if (horiz) { along += b->rw + (cnt ? gap : 0); if (b->rh > bh) bh = b->rh; }
        else       { along += b->rh + (cnt ? gap : 0); if (b->rw > bw) bw = b->rw; }
        cnt++;
    }
    if (horiz) bw = along; else bh = along;
    double pad = nvb_pad(l);       /* a group: the capsule is the buttons' box and its padding on every side; the buttons start inside it */
    *ow = bw + 2 * pad; *oh = bh + 2 * pad;
}

/* put Layout / group k (not a room) in the room base: its place words say where; the buttons go inside */
static void nvb_put_lay(int k, const NvPRect *base) {
    NvLay *l = &nvb_lays[k];
    int horiz = l->dir < 2;
    double gap = l->gap / 100.0, pad = nvb_pad(l), ow, oh, natw, nath;
    nvb_lay_size(k, &natw, &nath);
    /* B13 Space(fill): the members with `flex` share what is left of the room along the Layout (the Layout then is as long as its room: left N / right N are taken off) */
    if (l->dir < 4 && !l->kind) {
        int nflex = 0;
        for (int i = 0; i < nvb_n; i++) if (nvb_btns[i].lay == k && nvb_btns[i].flex) nflex++;
        if (nflex > 0) {
            double room = horiz ? base->w : base->h, off = (horiz ? l->ox : l->oy) / 100.0;
            double avail = room - ((horiz ? l->ax : l->ay) == 2 ? 0 : off);
            double extra = avail - (horiz ? natw : nath);
            if (extra > 0) {
                for (int i = 0; i < nvb_n; i++) if (nvb_btns[i].lay == k && nvb_btns[i].flex) { if (horiz) nvb_btns[i].rw += extra / nflex; else nvb_btns[i].rh += extra / nflex; }
                if (horiz) natw += extra; else nath += extra;
            }
        }
    }
    ow = natw; oh = nath;
    if ((l->kind || l->dir == 4) && l->fw >= 0) ow = l->fw / 100.0;           /* GroupButtons / SGroup size (B8): the capsule has the written size, what is inside sits in the middle of it */
    if ((l->kind || l->dir == 4) && l->fh >= 0) oh = l->fh / 100.0;
    double bw = natw - 2 * pad, bh = nath - 2 * pad;
    const NvPRect *p = base;
    double cx = l->ax == 0 ? p->x + l->ox / 100.0 : l->ax == 1 ? p->x + p->w - l->ox / 100.0 - ow : p->x + (p->w - ow) / 2 + l->ox / 100.0;
    double cy2 = l->ay == 0 ? p->y + l->oy / 100.0 : l->ay == 1 ? p->y + p->h - l->oy / 100.0 - oh : p->y + (p->h - oh) / 2 + l->oy / 100.0;
    l->x = cx; l->y = cy2; l->w = ow; l->h = oh;
    double x0 = cx + pad + (ow - natw) / 2, y0 = cy2 + pad + (oh - nath) / 2;
    double pos = 0;
    (void)horiz;
    if (l->dir == 4) {            /* B13 Layer: every member sits where its own place words say, inside the box of the Layer (no place word = the top left corner) */
        for (int i = 0; i < nvb_n; i++) {
            NvBtn *b = &nvb_btns[i];
            if (b->lay != k) continue;
            b->x = cx; b->y = cy2;
            if (b->has_place) {
                b->x = b->pax == 0 ? cx + b->pox / 100.0 : b->pax == 1 ? cx + ow - b->pox / 100.0 - b->rw : cx + (ow - b->rw) / 2 + b->pox / 100.0;
                b->y = b->pay == 0 ? cy2 + b->poy / 100.0 : b->pay == 1 ? cy2 + oh - b->poy / 100.0 - b->rh : cy2 + (oh - b->rh) / 2 + b->poy / 100.0;
            }
        }
        return;
    }
    for (int i = 0; i < nvb_n; i++) {
        NvBtn *b = &nvb_btns[i];
        if (b->lay != k) continue;
        if (l->dir == 0) { b->x = x0 + pos; b->y = y0; pos += b->rw + gap; }
        else if (l->dir == 1) { b->x = x0 + bw - pos - b->rw; b->y = y0; pos += b->rw + gap; }
        else if (l->dir == 2) { b->x = x0; b->y = y0 + pos; pos += b->rh + gap; }
        else { b->x = x0; b->y = y0 + bh - pos - b->rh; pos += b->rh + gap; }
    }
}

/* the free room for the next block of a panel: a row (horiz) or a column; f starts when nothing is placed */
static void nvb_flow_base(NvFlow *f, const NvPRect *pr, int horiz, NvPRect *base) {
    if (f->axis == 0) { f->ex = pr->x; f->ey = pr->y; f->rx = pr->x + pr->w; f->by = pr->y + pr->h; f->rowb = pr->y; f->colr = pr->x; }
    if (horiz) {
        if (f->axis == 2) { f->ex = f->colr; f->rowb = f->ey; }          /* a row after a column: right of the column's widest block */
        base->x = f->ex; base->y = pr->y; base->w = f->rx - f->ex; base->h = pr->h;
    } else {
        if (f->axis == 1) { f->ey = f->rowb; f->colr = pr->x; }          /* a column after a row: under the row's tallest block */
        base->x = pr->x; base->y = f->ey; base->w = pr->w; base->h = f->by - f->ey;
    }
    if (base->w < 0) base->w = 0;
    if (base->h < 0) base->h = 0;
}


/* ---- Scroll placing (B6): the area, the holds, the room they take (only with release up / down); the blocks written inside a Scroll are placed in the VIEW (the area minus
   that room) with a flow of their own, and after that the whole Scroll is moved up by its offset ---- */
static NvPRect nvb_view[NVS_MAX];
static const NvPRect *nvb_room(int pi, int scr1, const NvPRect *r) { return scr1 > 0 ? &nvb_view[scr1 - 1] : &r[pi]; }

static void nvb_scr_resolve(const NvPRect *r) {
    for (int k = 0; k < nvb_ns; k++) {
        NvScr *s = &nvb_scrs[k];
        s->ax = r[s->panel].x; s->ay = r[s->panel].y; s->aw = r[s->panel].w; s->ah = r[s->panel].h;
        s->pad_t = s->pad_b = 0;
        for (int q = 0; q < s->nhold; q++) {
            s->hpanel[q] = -1; s->hx[q] = s->hy[q] = s->hw[q] = s->hh[q] = 0;
            for (int h = 0; h < nvb_nh; h++) {
                if (strcmp(nvb_holds[h].id, s->hid[q]) != 0) continue;
                int hp = nvb_holds[h].panel;
                if (hp < 0 || hp >= NVP_MAX || !nvp_shown(hp)) break;           /* a Hold that is not shown takes no room */
                s->hpanel[q] = hp;
                s->hx[q] = r[hp].x; s->hy[q] = r[hp].y; s->hw[q] = r[hp].w; s->hh[q] = r[hp].h;
                int side = nvp_panels[hp].side;
                if (side == NVP_TOP && s->up) { double t = r[hp].y + r[hp].h - s->ay; if (t > s->pad_t) s->pad_t = t; }
                if (side == NVP_BOTTOM && s->down) { double b = s->ay + s->ah - r[hp].y; if (b > s->pad_b) s->pad_b = b; }
                break;
            }
        }
        if (s->pad_t < 0) s->pad_t = 0;
        if (s->pad_b < 0) s->pad_b = 0;
        double vh = s->ah - s->pad_t - s->pad_b;
        nvb_view[k].x = s->ax; nvb_view[k].y = s->ay + s->pad_t; nvb_view[k].w = s->aw; nvb_view[k].h = vh > 0 ? vh : 0;
    }
}

/* the blocks are placed (flow done): the content is measured, the offset is clamped (0 .. most) and everything of a Scroll moves up by it */
static void nvb_scr_finish(void) {
    for (int k = 0; k < nvb_ns; k++) {
        NvScr *s = &nvb_scrs[k];
        double bottom = s->ay, any = 0;
        for (int i = 0; i < nvb_n; i++) {
            const NvBtn *b = &nvb_btns[i];
            if (b->scr1 != k + 1) continue;
            any = 1;
            if (b->y + b->rh > bottom) bottom = b->y + b->rh;
        }
        for (int q = 0; q < nvb_nl; q++) {
            const NvLay *l = &nvb_lays[q];
            if (l->scr1 != k + 1 || !l->kind || l->nkids > 0) continue;
            any = 1;
            if (l->y + l->h > bottom) bottom = l->y + l->h;
        }
        s->content = any ? bottom - s->ay + s->pad_b : 0;
        s->maxoff = s->content - s->ah > 0 ? s->content - s->ah : 0;
        double off = nvb_scr_keep[k];
        if (off > s->maxoff) off = s->maxoff;
        if (off < 0) off = 0;
        nvb_scr_keep[k] = off; s->off = off;
        nvb_scr_info[k][0] = off; nvb_scr_info[k][1] = s->maxoff; nvb_scr_info[k][2] = s->content; nvb_scr_info[k][3] = s->ah;
        if (off == 0) continue;
        for (int i = 0; i < nvb_n; i++) if (nvb_btns[i].scr1 == k + 1) nvb_btns[i].y -= off;
        for (int q = 0; q < nvb_nl; q++) if (nvb_lays[q].scr1 == k + 1) nvb_lays[q].y -= off;
    }
}

int nvb_scroll_at(double x, double y) {
    for (int k = nvb_ns - 1; k >= 0; k--) {
        const NvScr *s = &nvb_scrs[k];
        if (x >= s->ax && x < s->ax + s->aw && y >= s->ay && y < s->ay + s->ah) return k;
    }
    return -1;
}
int nvb_scroll_by(double x, double y, double dy) {
    int k = nvb_scroll_at(x, y);
    if (k < 0) return 0;
    NvScr *s = &nvb_scrs[k];
    double n = nvb_scr_keep[k] + dy;
    if (n > s->maxoff) n = s->maxoff;
    if (n < 0) n = 0;
    if (n == nvb_scr_keep[k]) return 0;
    nvb_scr_keep[k] = n; s->off = n;
    return 1;
}
int nvb_visible(int i) {
    if (i < 0 || i >= nvb_n) return 0;
    const NvBtn *b = &nvb_btns[i];
    if (!b->scr1) return 1;
    const NvScr *s = &nvb_scrs[b->scr1 - 1];
    return b->x < s->ax + s->aw && b->x + b->rw > s->ax && b->y < s->ay + s->ah && b->y + b->rh > s->ay;
}
/* the point is under a hold of the Scroll (a Scroll's button is not reached there) */
static int nvb_under_hold(const NvScr *s, double x, double y) {
    for (int q = 0; q < s->nhold; q++) {
        if (s->hpanel[q] < 0) continue;
        if (x >= s->hx[q] && x < s->hx[q] + s->hw[q] && y >= s->hy[q] && y < s->hy[q] + s->hh[q]) return 1;
    }
    return 0;
}

void nvb_text_geom(void);
void nvb_place(double w, double h) {
    NvPRect r[NVP_MAX];
    NvFlow fl[NVP_MAX + NVS_MAX];
    nvp_layout(w, h, r);
    memset(fl, 0, sizeof fl);
    nvb_scr_resolve(r);
    for (int i = 0; i < nvb_n; i++) {
        NvBtn *b = &nvb_btns[i];
        if (b->panel < 0 || b->panel >= NVP_MAX) continue;
        b->rw = nvb_bw(b); b->rh = nvb_bh(b);
        if (b->has_place && b->lay >= 0 && nvb_lays[b->lay].dir != 4) nvb_fatal("a Rect / shape written inside a Layout / GroupButtons / SGroup is placed by it: take its left / right / top / bottom / center words away (or put it outside the Layout)");
    }
    /* Layouts inside a Layout, and rooms (a Layout that holds Layouts): placed in the room of their parent / the panel, outside the flow (BOARD cr) */
    for (int k = 0; k < nvb_nl; k++) {
        NvLay *l = &nvb_lays[k];
        int pi = l->panel;
        if (pi < 0 || pi >= NVP_MAX) continue;
        if (l->parent < 0 && l->nkids == 0) continue;                 /* a block of the flow: below */
        NvPRect base = *nvb_room(pi, l->scr1, r);
        if (l->parent >= 0 && l->parent < k) { const NvLay *pl = &nvb_lays[l->parent]; base.x = pl->x; base.y = pl->y; base.w = pl->w; base.h = pl->h; }
        if (l->nkids > 0) {          /* a room = the room it is in, minus its place words (left N / right N / top N / bottom N = N from that side; center = all, moved by its offset) */
            double x0 = l->ax == 1 ? base.x : base.x + l->ox / 100.0, x1 = l->ax == 0 ? base.x + base.w : l->ax == 1 ? base.x + base.w - l->ox / 100.0 : base.x + base.w + l->ox / 100.0;
            double y0 = l->ay == 1 ? base.y : base.y + l->oy / 100.0, y1 = l->ay == 0 ? base.y + base.h : l->ay == 1 ? base.y + base.h - l->oy / 100.0 : base.y + base.h + l->oy / 100.0;
            l->x = x0; l->y = y0; l->w = x1 > x0 ? x1 - x0 : 0; l->h = y1 > y0 ? y1 - y0 : 0;
            continue;
        }
        nvb_put_lay(k, &base);
    }
    /* the flow: every block in the order it was written */
    for (int sq = 0; sq < nvb_seq; sq++) {
        int bi = -1, lk = -1;
        for (int i = 0; i < nvb_n; i++) if (nvb_btns[i].seq == sq) { bi = i; break; }
        if (bi < 0) for (int k = 0; k < nvb_nl; k++) if (nvb_lays[k].seq == sq && nvb_lays[k].parent < 0 && nvb_lays[k].nkids == 0) { lk = k; break; }
        if (bi < 0 && lk < 0) continue;
        int pi = bi >= 0 ? nvb_btns[bi].panel : nvb_lays[lk].panel;
        if (pi < 0 || pi >= NVP_MAX) continue;
        int sc1 = bi >= 0 ? nvb_btns[bi].scr1 : nvb_lays[lk].scr1;
        NvFlow *f = &fl[sc1 ? NVP_MAX + sc1 - 1 : pi];
        const NvPRect *room = nvb_room(pi, sc1, r);
        NvPRect base;
        if (bi >= 0) {                                                /* a plain Button: a column of one */
            NvBtn *b = &nvb_btns[bi];
            nvb_flow_base(f, room, 0, &base);
            if (b->kind == 2) {                  /* a TextBox with many lines (or lines fill) takes the free room that is left, where its size is not written */
                if (b->w < 0 && b->tb.lines != 1 && base.w > 0) b->rw = base.w;
                if (b->h < 0 && b->tb.lines < 0) { double mh = 2 * nvb_tfs(b) * 1.3 + 2 * nvb_tbpad(b); b->rh = base.h > mh ? base.h : mh; }
            }
            if (b->kind == 4) {                  /* B39: a Terminal without a size takes the free room that is left (like a TextBox with lines fill) */
                if (b->w < 0 && base.w > 0) b->rw = base.w;
                if (b->h < 0) { double mh = 80.0; b->rh = base.h > mh ? base.h : mh; }
            }
            b->x = base.x; b->y = base.y;
            if (b->has_place) {          /* a Rect / shape with place words (B8) is a column of one: left / right / center from the panel's edge, top / bottom / center in the free room under the block before */
                b->x = b->pax == 0 ? base.x + b->pox / 100.0 : b->pax == 1 ? base.x + base.w - b->pox / 100.0 - b->rw : base.x + (base.w - b->rw) / 2 + b->pox / 100.0;
                b->y = b->pay == 0 ? base.y + b->poy / 100.0 : b->pay == 1 ? base.y + base.h - b->poy / 100.0 - b->rh : base.y + (base.h - b->rh) / 2 + b->poy / 100.0;
            }
            if (b->has_place && b->pay == 1) f->by = b->y; else f->ey = b->y + b->rh;
            if (b->x + b->rw > f->colr) f->colr = b->x + b->rw;
            f->axis = 2;
        } else {
            NvLay *l = &nvb_lays[lk];
            int horiz = l->dir < 2;
            nvb_flow_base(f, room, horiz, &base);
            nvb_put_lay(lk, &base);
            if (horiz) {
                if (l->ax == 1) f->rx = l->x; else f->ex = l->x + l->w;
                if (l->y + l->h > f->rowb) f->rowb = l->y + l->h;
                f->axis = 1;
            } else {
                if (l->ay == 1) f->by = l->y; else f->ey = l->y + l->h;
                if (l->x + l->w > f->colr) f->colr = l->x + l->w;
                f->axis = 2;
            }
        }
    }
    nvb_scr_finish();
    nvb_text_geom();
}

/* the engine of a TextBox needs where its box is (mouse, wrap, scroll) */
void nvb_text_geom(void) {
    for (int i = 0; i < nvb_n; i++) { const NvBtn *b = &nvb_btns[i]; if (b->kind == 2 && b->tb_slot >= 0) nvt_geom(b->tb_slot, b->x, b->y, b->rw, b->rh); if (b->kind == 4 && b->tm_slot >= 0) nvterm_geom(b->tm_slot, b->x, b->y, b->rw, b->rh); }
}

int nvb_group_member(int group, int nth) {
    int c = 0;
    for (int i = 0; i < nvb_n; i++) if (nvb_btns[i].lay == group) { if (c == nth) return i; c++; }
    return -1;
}

/* is the point inside the widget?  The whole box counts, also the transparent part (BOARD dn).  A Rect / Circle / Ellipse / Triangle / Star turned by `angle` is hit where it is
   drawn: the point is turned back round the middle of the box (B8 note 8).  A Line's box is already the box round its two ends. */
static int nvb_inside(const NvBtn *b, double x, double y) {
    if (b->kind == 3 && b->shape != 3 && b->has_angle && b->angle != 0) {
        double cx = b->x + b->rw / 2, cy = b->y + b->rh / 2, a = b->angle / 100.0 * 3.14159265358979323846 / 180.0;
        double dx = x - cx, dy = y - cy, c = cos(a), sn = sin(a);
        double px = dx * c + dy * sn, py = -dx * sn + dy * c;
        return px >= -b->rw / 2 && px < b->rw / 2 && py >= -b->rh / 2 && py < b->rh / 2;
    }
    return x >= b->x && x < b->x + b->rw && y >= b->y && y < b->y + b->rh;
}
int nvb_hit(double x, double y) {
    for (int i = nvb_n - 1; i >= 0; i--) {
        const NvBtn *b = &nvb_btns[i];
        if (b->kind == 1) continue;
        if (b->scr1) {                      /* a Scroll's button is reached only inside the area and never under a hold */
            const NvScr *s = &nvb_scrs[b->scr1 - 1];
            if (x < s->ax || x >= s->ax + s->aw || y < s->ay || y >= s->ay + s->ah || nvb_under_hold(s, x, y)) continue;
        }
        if (nvb_inside(b, x, y)) return i;
    }
    return -1;
}
int nvb_hit_events(double x, double y) {
    for (int i = nvb_n - 1; i >= 0; i--) {
        const NvBtn *b = &nvb_btns[i];
        if (b->scr1) {                      /* B6: a widget inside a Scroll hears the mouse only inside the area and never under a hold */
            const NvScr *s = &nvb_scrs[b->scr1 - 1];
            if (x < s->ax || x >= s->ax + s->aw || y < s->ay || y >= s->ay + s->ah || nvb_under_hold(s, x, y)) continue;
        }
        if (nvb_inside(b, x, y)) return i;
    }
    return -1;
}

/* ---- the text for NV_WIN_DUMP ---- */
static void nvb_num(FILE *o, long x100) {
    if (x100 % 100 == 0) fprintf(o, "%ld", x100 / 100);
    else fprintf(o, "%ld.%02ld", x100 / 100, (x100 < 0 ? -x100 : x100) % 100);
}
static void nvb_blurv(FILE *o, long v) { if (v == -200) fprintf(o, "material"); else nvb_num(o, v); }
static void nvb_dnum(FILE *o, double v) { nvb_num(o, (long)(v * 100.0 + (v < 0 ? -0.5 : 0.5))); }
static void nvb_hex(FILE *o, const long c[4]) {
    fprintf(o, "#%02lX%02lX%02lX", c[0], c[1], c[2]);
    if (c[3] < 100) fprintf(o, " alpha %ld", c[3]);
}
static void nvb_colour(FILE *o, const NvCol *c, const char *none) {
    if (c->mode == 0) { fprintf(o, "%s", none); return; }
    if (c->mode == 1) { nvb_hex(o, c->l); return; }
    fprintf(o, "light "); nvb_hex(o, c->l); fprintf(o, ", dark "); nvb_hex(o, c->d);
}

/* "x left 10, y center" - only the ways that were written */
static void nvb_place_desc(FILE *o, const char *what, const int pl[2], const long po[2]) {
    if (pl[0] < 0 && pl[1] < 0) return;
    fprintf(o, "  %s place:", what);
    int first = 1;
    for (int ax = 0; ax < 2; ax++) {
        if (pl[ax] < 0) continue;
        fprintf(o, "%s %s ", first ? "" : ",", ax == 0 ? "x" : "y");
        first = 0;
        if (pl[ax] == 0) fprintf(o, "center");
        else { fprintf(o, "%s ", ax == 0 ? (pl[ax] == 1 ? "left" : "right") : (pl[ax] == 1 ? "top" : "bottom")); nvb_num(o, po[ax]); }
    }
    fprintf(o, "\n");
}

static void nvb_img_desc(FILE *o, const char *path, const char *none) {
    if (!path) { fprintf(o, "%s", none); return; }
    const char *k = nvb_img_kind(path);
    fprintf(o, "%s (%s%s)", path, k ? k : "?", (k && strcmp(k, "svg") == 0) ? ", vector" : ", raster");
}

void nvb_dump(FILE *o, double w, double h) {
    if (nvb_n == 0 && nvb_ns == 0) return;
    static const char *corner[] = { "tl", "tr", "bl", "br" };
    static const char *stk[] = { "top", "left", "bottom", "right" };
    static const char *bold[] = { "low", "medium", "high", "extra" };
    nvb_place(w, h);
    nvb_text_geom();
    int ntext = 0, nbox = 0, nrect = 0, nshape = 0, nterm = 0;
    for (int i = 0; i < nvb_n; i++) { if (nvb_btns[i].kind == 4) nterm++; if (nvb_btns[i].kind == 1) ntext++; if (nvb_btns[i].kind == 2) nbox++; if (nvb_btns[i].kind == 3) { if (nvb_btns[i].shape == 0) nrect++; else nshape++; } }
    if (nterm) nvterm_dump_prepare();                  /* B39: wait until what the programs print has settled */
    fprintf(o, "widgets: %d buttons", nvb_n - ntext - nbox - nrect - nshape - nterm);
    if (ntext) fprintf(o, ", %d texts", ntext);
    if (nbox) fprintf(o, ", %d textboxes", nbox);
    if (nrect) fprintf(o, ", %d rects", nrect);
    if (nshape) fprintf(o, ", %d shapes", nshape);
    if (nterm) fprintf(o, ", %d terminals", nterm);
    fprintf(o, "\n");
    for (int i = 0; i < nvb_n; i++) {
        const NvBtn *b = &nvb_btns[i];
        static const char *shname[] = { "Rect", "Circle", "Ellipse", "Line", "Triangle", "Star" };
        fprintf(o, "%s %d in panel %d: rect ", b->kind == 1 ? "text" : b->kind == 2 ? "textbox" : b->kind == 3 ? shname[b->shape >= 0 && b->shape < 6 ? b->shape : 0] : b->kind == 4 ? "terminal" : b->sys ? "SButton" : "button", i + 1, b->panel + 1);
        nvb_dnum(o, b->x); fprintf(o, " "); nvb_dnum(o, b->y); fprintf(o, " "); nvb_dnum(o, b->rw); fprintf(o, " "); nvb_dnum(o, b->rh); fprintf(o, "\n");
        if (b->sys) {
            fprintf(o, "  system glass (Liquid Glass on a Mac with macOS 26 or newer, a normal button on an older one)\n");
            if (b->color.mode) { fprintf(o, "  tint: "); nvb_colour(o, &b->color, ""); fprintf(o, "\n"); }
            if (b->lay >= 0 && b->lay < nvb_nl && nvb_lays[b->lay].kind) fprintf(o, "  in a group: no glass of its own (the capsule of the group is the only one, the button has its icon and hover)\n");
        }
        if (b->kind != 1 && !b->sys) { fprintf(o, "  color: "); nvb_colour(o, &b->color, b->kind == 3 && b->shape != 0 ? "default (like text: light #121213, dark #FFFFFF)" : "none (transparent)"); fprintf(o, "\n"); }
        if (b->kind == 3) {         /* Rect / shapes (B8) */
            if (b->shape == 1) { fprintf(o, "  circle: radius "); nvb_dnum(o, b->rw / 2); fprintf(o, "\n"); }
            if (b->shape == 2) { fprintf(o, "  ellipse: radius "); nvb_dnum(o, b->rw / 2); fprintf(o, " "); nvb_dnum(o, b->rh / 2); fprintf(o, "\n"); }
            if (b->shape == 3) {
                double bw, bh, sx, sy, ex, ey; nvb_line(b, &bw, &bh, &sx, &sy, &ex, &ey);
                fprintf(o, "  line: from "); nvb_dnum(o, sx); fprintf(o, " "); nvb_dnum(o, sy); fprintf(o, " to "); nvb_dnum(o, ex); fprintf(o, " "); nvb_dnum(o, ey);
                fprintf(o, ", thickness "); nvb_num(o, b->thick >= 0 ? b->thick : 200); fprintf(o, ", %s ends\n", b->round_ends ? "round" : "flat");
            }
            if (b->shape >= 1 && !b->color.mode) { int dk = nvp_system_dark(); fprintf(o, "  look now: %s, the shape is drawn in %s\n", dk ? "dark" : "light", dk ? "#FFFFFF" : "#121213"); }
            if (b->shape == 4) fprintf(o, "  triangle: corner up in the middle of the top, base at the bottom\n");
            if (b->shape == 5) { fprintf(o, "  star: points "); nvb_num(o, b->pts >= 0 ? b->pts : 500); fprintf(o, ", inner "); nvb_num(o, b->inner >= 0 ? b->inner : 4000); fprintf(o, " percent\n"); }
            if (b->has_angle && b->shape != 3) { fprintf(o, "  angle: "); nvb_num(o, b->angle); fprintf(o, " (turned round its middle, clockwise)\n"); }
            if (b->has_angle && b->shape == 3) { fprintf(o, "  angle: "); nvb_num(o, b->angle); fprintf(o, " (direction: 0 = right, 90 = down)\n"); }
            if (b->has_place) {
                fprintf(o, "  place: x ");
                if (b->pax == 2) fprintf(o, "center"); else { fprintf(o, "%s ", b->pax == 0 ? "left" : "right"); nvb_num(o, b->pox); }
                fprintf(o, ", y ");
                if (b->pay == 2) fprintf(o, "center"); else { fprintf(o, "%s ", b->pay == 0 ? "top" : "bottom"); nvb_num(o, b->poy); }
                fprintf(o, "\n");
            }
        }
        if (b->kind == 2) {
            fprintf(o, "  frame: %s\n", b->tb_frame == 1 ? "on" : "off");
            if (b->ntxt > 0) { fprintf(o, "  text color: "); nvb_colour(o, &b->txt[0].color, "default"); fprintf(o, "\n"); } else fprintf(o, "  text color: default\n");
            fprintf(o, "  hint color: "); nvb_colour(o, &b->tb_hintcol, "default (softer)"); fprintf(o, "\n");
            { int dk = nvp_system_dark(); const NvCol *sc = &b->scol;   /* the look of this run: light or dark (NV_WIN_DARK) */
              fprintf(o, "  look now: %s, default text %s, hint %s", dk ? "dark" : "light", dk ? "#FFFFFF" : "#121213", dk ? "#FFFFFF@45" : "#121213@45");
              if (b->tb_frame == 1 && sc->mode == 4) fprintf(o, ", frame line %s@%ld", dk ? "#FFFFFF" : "#000000", (long)(dk ? sc->d[3] : sc->l[3]));
              fprintf(o, "\n"); }
            nvt_dump(o, b->tb_slot, i + 1);
        }
        if (b->kind == 4) nvterm_dump(o, b->tm_slot, i + 1);        /* B39 */
        if (b->opacity >= 0) { fprintf(o, "  opacity: "); nvb_num(o, b->opacity); fprintf(o, "\n"); }
        if (b->blur != -1) { fprintf(o, "  blur: "); nvb_blurv(o, b->blur); fprintf(o, "\n"); }
        int any = 0;
        for (int k = 0; k < 4; k++) if (b->stroke[k] >= 0) any = 1;
        if (any) {
            fprintf(o, "  stroke:");
            for (int k = 0; k < 4; k++) { fprintf(o, " %s ", stk[k]); nvb_num(o, b->stroke[k] >= 0 ? b->stroke[k] : 0); }
            fprintf(o, "\n");
        }
        if (b->salign >= 0) fprintf(o, "  stroke align: %s\n", b->salign == 0 ? "inside" : b->salign == 1 ? "center" : "outside");      /* S40 */
        if (b->scol.mode) { fprintf(o, "  stroke color: "); nvb_colour(o, &b->scol, ""); fprintf(o, "\n"); }
        if (b->scol.mode == 4) { fprintf(o, "  stroke drawn now: %s ", nvp_system_dark() ? "dark" : "light"); nvb_hex(o, nvp_system_dark() ? b->scol.d : b->scol.l); fprintf(o, "\n"); }      /* S39: default / invert = a pair; the one this run draws */
        for (int k = 0; k < 4; k++) if (b->sside[k].mode) { fprintf(o, "  stroke color %s: ", stk[k]); nvb_colour(o, &b->sside[k], ""); fprintf(o, "\n"); }
        if (b->has_radius) {
            fprintf(o, "  radius:");
            for (int k = 0; k < 4; k++) { fprintf(o, " %s ", corner[k]); nvb_num(o, b->radius[k]); }
            fprintf(o, "\n");
        }
        if (b->has_hover) {
            fprintf(o, "  hover:");
            if (b->pop > 0) { fprintf(o, " pop "); nvb_num(o, b->pop); fprintf(o, b->pop_px ? " px" : " (scale)"); }
            if (b->hcolor.mode) { fprintf(o, " color "); nvb_colour(o, &b->hcolor, ""); }
            if (b->hscol.mode) { fprintf(o, " stroke color "); nvb_colour(o, &b->hscol, ""); }
            if (b->hopacity >= 0) { fprintf(o, " opacity "); nvb_num(o, b->hopacity); }
            if (b->hblur != -1) { fprintf(o, " blur "); nvb_blurv(o, b->hblur); }
            fprintf(o, "\n");
        }
        if (b->has_press) {
            fprintf(o, "  clicked:");
            if (b->ppush > 0) { fprintf(o, " push "); nvb_num(o, b->ppush); fprintf(o, " px"); }
            if (b->pcolor.mode) { fprintf(o, " color "); nvb_colour(o, &b->pcolor, ""); }
            if (b->popacity >= 0) { fprintf(o, " opacity "); nvb_num(o, b->popacity); }
            fprintf(o, "\n");
        }
        /* every image(..) and text(..) of the Button has its own line (BOARD cw): "image:" when there is one, "image 1:" "image 2:" .. when there are several */
        for (int q = 0; q < b->nimg; q++) {
            const NvImg *im = &b->img[q];
            char nm[24]; if (b->nimg > 1) snprintf(nm, sizeof nm, "image %d", q + 1); else snprintf(nm, sizeof nm, "image");
            fprintf(o, "  %s: light ", nm); nvb_img_desc(o, im->l, "(the dark one)"); fprintf(o, ", dark "); nvb_img_desc(o, im->d, "(the light one)");
            if (im->w >= 0) { fprintf(o, ", size "); nvb_num(o, im->w); fprintf(o, " "); nvb_num(o, im->h); }
            if (im->color.mode) { fprintf(o, ", color "); nvb_colour(o, &im->color, ""); }
            fprintf(o, "\n");
            nvb_place_desc(o, nm, im->pl, im->po);
        }
        for (int q = 0; q < b->ntxt && b->kind != 2; q++) {
            const NvTxt *t = &b->txt[q];
            char nm[24]; if (b->ntxt > 1) snprintf(nm, sizeof nm, "text %d", q + 1); else snprintf(nm, sizeof nm, "text");
            fprintf(o, "  %s: \"%s\"", nm, t->s ? t->s : "");
            fprintf(o, ", color "); nvb_colour(o, &t->color, "default");
            if (t->size >= 0) { fprintf(o, ", size "); nvb_num(o, t->size); }
            if (t->bold >= 0 && t->bold < 4) fprintf(o, ", bold %s", bold[t->bold]);
            fprintf(o, "\n");
            nvb_place_desc(o, nm, t->pl, t->po);
        }
        if (b->kind == 1 && b->ntxt > 0) {                                                  /* B11: the Text styles and a Link, only when written */
            const NvTxt *t = &b->txt[0];
            if (t->style || t->align >= 0 || b->w >= 0 || b->url) {
                fprintf(o, "  style:");
                if (t->style & 1) fprintf(o, " heading (size %s)", t->size >= 0 ? "as written" : "22, semibold");
                if (t->style & 2) fprintf(o, " small (size %s)", t->size >= 0 ? "as written" : "11");
                if (t->style & 4) fprintf(o, " mono");
                if (t->style & 8) fprintf(o, " italic");
                if ((t->style & 16) || b->url) fprintf(o, " underline");
                if (t->style & 64) fprintf(o, " strike");
                if (t->align >= 0) fprintf(o, " align %s", t->align == 0 ? "left" : t->align == 1 ? "center" : "right");
                if (b->w >= 0) { fprintf(o, " width "); nvb_num(o, b->w); }
                fprintf(o, "\n");
            }
            if (b->url) {
                int dk = nvp_system_dark();
                fprintf(o, "  link: \"%s\"%s, look now: %s, %s", b->url, nvb_clicked[i] ? " (clicked: the page is opened)" : "", dk ? "dark" : "light", t->color.mode ? "your color" : (dk ? "link color #6CB6FF" : "link color #0A5FFF"));
                fprintf(o, ", underlined\n");
            }
        }
        if (b->hover_text) fprintf(o, "  hover_text: \"%s\"\n", b->hover_text);
        if (nvb_clicked[i]) fprintf(o, "  clicked: yes\n");
        if (nvb_rclicked[i]) fprintf(o, "  right_clicked: yes\n");
        if (nvb_mclicked[i]) fprintf(o, "  middle_clicked: yes\n");
        if (nvb_dclicked[i]) fprintf(o, "  double_clicked: yes\n");
        if (nvb_pressed[i]) fprintf(o, "  pressed: yes\n");
        if (nvb_released[i]) fprintf(o, "  released: yes\n");
        if (nvb_dragged[i]) fprintf(o, "  dragged: yes\n");
        if (nvb_hovered[i]) fprintf(o, "  hovered: yes\n");
        if (b->scr1) fprintf(o, "  in scroll %d: %s\n", b->scr1, nvb_visible(i) ? "in view" : "out of view");
    }
    /* the Scrolls (B6): the area, the holds they run under (and where they are), the room taken, the content and the offset */
    for (int k = 0; k < nvb_ns; k++) {
        const NvScr *sc = &nvb_scrs[k];
        fprintf(o, "scroll %d in panel %d: area ", k + 1, sc->panel + 1);
        nvb_dnum(o, sc->ax); fprintf(o, " "); nvb_dnum(o, sc->ay); fprintf(o, " "); nvb_dnum(o, sc->aw); fprintf(o, " "); nvb_dnum(o, sc->ah); fprintf(o, "\n");
        if (sc->nhold > 0) {
            fprintf(o, "  holds:");
            for (int q = 0; q < sc->nhold; q++) {
                fprintf(o, "%s %s", q ? "," : "", sc->hid[q]);
                if (sc->hpanel[q] < 0) fprintf(o, " (found: 0)");
                else { fprintf(o, " (panel %d, rect ", sc->hpanel[q] + 1); nvb_dnum(o, sc->hx[q]); fprintf(o, " "); nvb_dnum(o, sc->hy[q]); fprintf(o, " "); nvb_dnum(o, sc->hw[q]); fprintf(o, " "); nvb_dnum(o, sc->hh[q]); fprintf(o, ")"); }
            }
            fprintf(o, "\n");
        }
        fprintf(o, "  release:%s%s%s\n", sc->up ? " up" : "", sc->down ? " down" : "", (!sc->up && !sc->down) ? " none (the holds are only drawn on top)" : "");
        fprintf(o, "  room: top "); nvb_dnum(o, sc->pad_t); fprintf(o, ", bottom "); nvb_dnum(o, sc->pad_b); fprintf(o, "\n");
        if (sc->has_cover) { fprintf(o, "  coverage: \"%s\" (the whole area, also under the holds)\n", sc->cover); }
        fprintf(o, "  content: "); nvb_dnum(o, sc->content); fprintf(o, " high, offset "); nvb_dnum(o, sc->off); fprintf(o, " (most "); nvb_dnum(o, sc->maxoff); fprintf(o, ")\n");
    }
    /* the groups: GroupButtons(..) / SGroup(..) - a plain Layout is not listed */
    int gno = 0;
    for (int k = 0; k < nvb_nl; k++) {
        const NvLay *l = &nvb_lays[k];
        if (!l->kind) continue;
        gno++;
        fprintf(o, "%s %d in panel %d: rect ", l->kind == 2 ? "SGroup" : "GroupButtons", gno, l->panel + 1);
        nvb_dnum(o, l->x); fprintf(o, " "); nvb_dnum(o, l->y); fprintf(o, " "); nvb_dnum(o, l->w); fprintf(o, " "); nvb_dnum(o, l->h); fprintf(o, "\n");
        fprintf(o, "  buttons:");
        int nm = 0, hov = -1, sel = -1;
        for (int i = 0; i < nvb_n; i++) {
            if (nvb_btns[i].lay != k) continue;
            fprintf(o, " %d", i + 1);
            nm++;
            if (nvb_hovered[i]) hov = i;
            if (l->selected == nm) sel = i;
        }
        fprintf(o, "\n");
        fprintf(o, "  padding: "); nvb_num(o, l->pad >= 0 ? l->pad : 400); fprintf(o, "\n");
        if (l->fw >= 0 || l->fh >= 0) {
            fprintf(o, "  size:");
            if (l->fw >= 0) { fprintf(o, " width "); nvb_num(o, l->fw); }
            if (l->fh >= 0) { fprintf(o, " height "); nvb_num(o, l->fh); }
            fprintf(o, " (what is inside sits in the middle)\n");
        }
        fprintf(o, "  radius: ");
        if (l->radius >= 0) nvb_num(o, l->radius); else fprintf(o, "capsule");
        fprintf(o, "\n");
        if (l->kind == 2) {
            fprintf(o, "  system glass group (Liquid Glass: NSGlassEffectView on a Mac with macOS 26 or newer, a plain capsule on an older one)\n");
            if (l->color.mode) { fprintf(o, "  tint: "); nvb_colour(o, &l->color, ""); fprintf(o, "\n"); }
            if (l->opacity >= 0) { fprintf(o, "  tint opacity: "); nvb_num(o, l->opacity); fprintf(o, "\n"); }
        } else {
            fprintf(o, "  color: "); nvb_colour(o, &l->color, "default"); fprintf(o, "\n");
            fprintf(o, "  opacity: "); nvb_num(o, l->opacity >= 0 ? l->opacity : 3000); fprintf(o, "\n");
            fprintf(o, "  blur: "); nvb_blurv(o, l->blur != -1 ? l->blur : 4000); fprintf(o, "\n");
            if (l->stroke >= 0) { fprintf(o, "  stroke: "); nvb_num(o, l->stroke); fprintf(o, "\n"); }
            if (l->scol.mode) { fprintf(o, "  stroke color: "); nvb_colour(o, &l->scol, ""); fprintf(o, "\n"); }
        }
        if (sel >= 0) fprintf(o, "  selected: button %d (a light fill behind it)\n", sel + 1);
        if (hov >= 0) fprintf(o, "  hover pill: button %d (a round highlight behind it)\n", hov + 1);
    }
}


/* ---- TextBox (B7): the calls of libs/ui/textbox.niv.  b = the record of the box (a Button-like record, kind 2); its text lives in nvtext.c ---- */

/* every frame: the settings of the box are handed to the engine; then the program's text comes in (nv_txt_put: taken when it differs from ours) unless the user changed it
   since the program last looked (nv_txt_pending: then the engine's text goes out to the program instead) */
long nv_txt_cfg(long id) {
    NvBtn *p = nvb_get(id);
    if (!p || p->kind != 2) return -1;
    if (p->tb_slot < 0) {
        p->tb_slot = nvt_new_slot_id(p->tb_id);
        if (p->tb_slot == -2) nvb_fatal("two TextBox(..) have the same id in one frame - an id names one box");
        if (p->tb_slot < 0) nvb_fatal("too many TextBox in one frame (64)");
    }
    p->tb.fs = nvb_tfs(p);
    p->tb.pad = nvb_tbpad(p);
    p->tb.hint = p->tb_hint;
    p->tb.find_text = p->tb_find; p->tb.repl_text = p->tb_repl; p->tb.spans = p->tb_spans;
    nvt_cfg(p->tb_slot, &p->tb);
    return p->tb_slot;
}
long nv_txt_put(long id, const char *s) {
    NvBtn *p = nvb_get(id);
    if (!p || p->kind != 2 || p->tb_slot < 0) return -1;
    nvt_put(p->tb_slot, s ? s : "");
    return p->tb_slot;
}
static int nvb_tslot(long id) { NvBtn *p = nvb_get(id); return (p && p->kind == 2) ? p->tb_slot : -1; }
long nv_txt_pending(long id) { return nvt_pending(nvb_tslot(id)); }
const char *nv_txt_text(long id) {
    int s = nvb_tslot(id);
    if (s < 0) return "";
    NvBtn *p = nvb_get(id);
    if (p) p->tb.hint = p->tb_hint;
    return nvt_take(s);
}
long nv_txt_entered(long id) { return nvt_entered(nvb_tslot(id)); }
long nv_txt_focused(long id) { return nvt_focused(nvb_tslot(id)); }
long nv_txt_note(long id, long changed, long entered) { nvt_note(nvb_tslot(id), (int)changed, (int)entered); return id; }

/* B9 (many windows): the widgets of the frame of one window are its own (list, layouts, clicks, the place in the panel).  nvwin_core.c swaps this state when a window is entered. */
typedef struct NvbCtx { NvBtn btns[NVB_MAX]; int n; char clicked[NVB_MAX], hovered[NVB_MAX], rclicked[NVB_MAX], mclicked[NVB_MAX], dclicked[NVB_MAX], pressed[NVB_MAX], released[NVB_MAX], dragged[NVB_MAX]; NvLay lays[NVL_MAX]; int nl; long cur_lay; int seq; double ww, wh; long cur_panel; int warned; } NvbCtx;
size_t nvb_ctx_size(void) { return sizeof(NvbCtx); }
void nvb_ctx_save(void *d) {
    NvbCtx *c = (NvbCtx *)d;
    memcpy(c->btns, nvb_btns, sizeof nvb_btns); c->n = nvb_n; memcpy(c->clicked, nvb_clicked, sizeof nvb_clicked); memcpy(c->hovered, nvb_hovered, sizeof nvb_hovered);
    memcpy(c->rclicked, nvb_rclicked, NVB_MAX); memcpy(c->mclicked, nvb_mclicked, NVB_MAX); memcpy(c->dclicked, nvb_dclicked, NVB_MAX); memcpy(c->pressed, nvb_pressed, NVB_MAX); memcpy(c->released, nvb_released, NVB_MAX); memcpy(c->dragged, nvb_dragged, NVB_MAX);   /* B16 */
    memcpy(c->lays, nvb_lays, sizeof nvb_lays); c->nl = nvb_nl; c->cur_lay = nvb_cur_lay; c->seq = nvb_seq; c->ww = nvb_ww; c->wh = nvb_wh; c->cur_panel = nvb_cur_panel; c->warned = nvb_warned;
}
void nvb_ctx_load(const void *s) {
    const NvbCtx *c = (const NvbCtx *)s;
    memcpy(nvb_btns, c->btns, sizeof nvb_btns); nvb_n = c->n; memcpy(nvb_clicked, c->clicked, sizeof nvb_clicked); memcpy(nvb_hovered, c->hovered, sizeof nvb_hovered);
    memcpy(nvb_rclicked, c->rclicked, NVB_MAX); memcpy(nvb_mclicked, c->mclicked, NVB_MAX); memcpy(nvb_dclicked, c->dclicked, NVB_MAX); memcpy(nvb_pressed, c->pressed, NVB_MAX); memcpy(nvb_released, c->released, NVB_MAX); memcpy(nvb_dragged, c->dragged, NVB_MAX);   /* B16 */
    memcpy(nvb_lays, c->lays, sizeof nvb_lays); nvb_nl = c->nl; nvb_cur_lay = c->cur_lay; nvb_seq = c->seq; nvb_ww = c->ww; nvb_wh = c->wh; nvb_cur_panel = c->cur_panel; nvb_warned = c->warned;
}
