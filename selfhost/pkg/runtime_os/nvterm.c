/* nvterm.c - the engine of  Terminal(..)  (B39), see nvterm.h.  Plain C, libc only.
   Parts:  1 the grid and the scroll back   2 the ANSI / VT parser (colours, cursor, erase, scroll regions, alternate screen, modes, answers)   3 the pty and the frame
           4 keys -> bytes, paste, mouse (selection, wheel, mouse reporting)   5 the calls of the program (Niv)   6 reading for the drawing part   7 the dump (NV_WIN_DUMP)  */
#define _GNU_SOURCE
#include <ctype.h>
#include <math.h>
#include <time.h>
#include "nvpty.h"            /* the pty calls (static copy: nvos.a is linked after nvrt.a) */
#include "nvbtn.h"
#include "nvterm.h"
#include "nvkeys.h"

void (*nvterm_cell_hook)(double fs, double *cellw, double *cellh) = 0;
void (*nvterm_clip_set_hook)(const char *s) = 0;
const char *(*nvterm_clip_get_hook)(void) = 0;

#define NVA_WRAPPED 1024        /* on the last cell of a row: the line goes on in the next row (a long line that wrapped) */

typedef struct NvLine { NvCell *c; int n; int wrapped; } NvLine;
typedef struct NvSel { int on; long a_line; int a_col; long b_line; int b_col; } NvSel;

typedef struct NvTerm {
    int used, seen, test;
    char id[96]; int auto_id;
    NvTermCfg cfg;                           /* strings are owned copies */
    int pty, started, failed;
    char failmsg[300];
    /* the screens: 0 main (with scroll back), 1 alternate */
    NvCell *scr[2]; int alt;
    int cols, rows;
    NvLine *sb; long sb_max, sb_head, sb_n;
    long vofs;                               /* lines scrolled back from the bottom */
    int cx, cy, wrap_pending;
    int top, bot;                            /* scroll region, rows 0-based, inclusive */
    uint32_t pfg, pbg; uint16_t pattr;       /* the pen */
    int scx, scy; uint32_t sfg, sbg; uint16_t sattr; int swrap, sorigin;      /* saved cursor */
    int autowrap, origin, insert, appcur, appkeypad, bracketed, cur_visible, mouse_mode, mouse_sgr, alt_scroll;
    int app_cursor_style;                    /* DECSCUSR from the program: -1 none, else 0 block 1 bar 2 underline */
    char *tabs;
    int g0_graphics, g1_graphics, gl;        /* DEC line drawing charsets */
    /* parser */
    int ps; int params[24]; int np; int cur_has; int last_semi; int priv; int inter; int sub[24];
    char osc[512]; int oscn; int osc_str;
    unsigned utf; int utf_need; uint32_t last_cp;
    char title[256]; int bell;
    int changed, exited_ev, ended, exit_code, end_noted;
    NvSel sel; int dragging; int drag_clicks; long anchor_line; int anchor_col; int anchor_col2;
    double bx, by, bw, bh, cx0, cy0; int geom;
    double cellw, cellh;
    char reply[256]; int replyn;             /* tests: what the engine answered (no program) */
    int focus_req_done;
    char *screen_text;                       /* buffer for nvterm_text */
    double click_t; int click_n;
} NvTerm;

static NvTerm nvx_t[NVTERM_MAX];
static int nvx_focus = -1;
static int nvx_drag = -1;
static int nvx_registered;
static char *nvx_out;                        /* buffer for the text answers */
static size_t nvx_outcap;

static const char *nvx_out_set(const char *s, size_t n) {
    if (nvx_outcap < n + 1) { nvx_outcap = n + 4096; nvx_out = (char *)realloc(nvx_out, nvx_outcap); }
    memcpy(nvx_out, s, n); nvx_out[n] = 0;
    return nvx_out;
}

/* ================= 1: the grid ================= */
static NvCell nvx_blank(const NvTerm *t) { NvCell c; c.cp = 0; c.fg = 0; c.bg = t->pbg; c.attr = 0; return c; }
static void nvx_fill(NvCell *p, int n, NvCell c) { for (int i = 0; i < n; i++) p[i] = c; }
static NvCell *nvx_row(NvTerm *t, int r) { return t->scr[t->alt] + (size_t)r * t->cols; }

static void nvx_cell_metrics(NvTerm *t, double fs) {
    if (nvterm_cell_hook) nvterm_cell_hook(fs, &t->cellw, &t->cellh);
    else { t->cellw = floor(fs * 0.6 + 0.5); t->cellh = floor(fs * 1.25 + 0.5); }
    if (t->cellw < 1) t->cellw = 1;
    if (t->cellh < 1) t->cellh = 1;
}

static void nvx_sb_push(NvTerm *t, const NvCell *row) {
    if (t->sb_max <= 0) return;
    if (!t->sb) t->sb = (NvLine *)calloc((size_t)t->sb_max, sizeof(NvLine));
    long idx;
    if (t->sb_n < t->sb_max) { idx = (t->sb_head + t->sb_n) % t->sb_max; t->sb_n++; }
    else { idx = t->sb_head; free(t->sb[idx].c); t->sb_head = (t->sb_head + 1) % t->sb_max; }
    NvLine *l = &t->sb[idx];
    int n = t->cols;
    while (n > 0 && row[n - 1].cp == 0 && row[n - 1].bg == 0 && !(row[n - 1].attr & NVA_WRAPPED)) n--;      /* the blank end of a row is not kept */
    l->c = n ? (NvCell *)malloc((size_t)n * sizeof(NvCell)) : NULL;
    if (n) memcpy(l->c, row, (size_t)n * sizeof(NvCell));
    l->n = n;
    l->wrapped = t->cols > 0 && (row[t->cols - 1].attr & NVA_WRAPPED) != 0;
    if (t->vofs > 0) { t->vofs++; if (t->vofs > t->sb_n) t->vofs = t->sb_n; }
    if (t->sel.on && t->sb_n == t->sb_max) { t->sel.a_line--; t->sel.b_line--; if (t->sel.a_line < 0 && t->sel.b_line < 0) t->sel.on = 0; }
}
static NvLine *nvx_sb_at(NvTerm *t, long i) { return &t->sb[(t->sb_head + i) % t->sb_max]; }

static void nvx_scroll_up(NvTerm *t, int top, int bot, int n) {
    if (n < 1) return;
    int h = bot - top + 1;
    if (n > h) n = h;
    if (!t->alt && top == 0) for (int i = 0; i < n; i++) nvx_sb_push(t, nvx_row(t, i));
    else if (t->sel.on && !t->alt) { /* a selection in the part that scrolls keeps its place on the screen; fine */ }
    NvCell *base = nvx_row(t, top);
    memmove(base, base + (size_t)n * t->cols, (size_t)(h - n) * t->cols * sizeof(NvCell));
    NvCell b = nvx_blank(t);
    nvx_fill(base + (size_t)(h - n) * t->cols, n * t->cols, b);
}
static void nvx_scroll_down(NvTerm *t, int top, int bot, int n) {
    if (n < 1) return;
    int h = bot - top + 1;
    if (n > h) n = h;
    NvCell *base = nvx_row(t, top);
    memmove(base + (size_t)n * t->cols, base, (size_t)(h - n) * t->cols * sizeof(NvCell));
    NvCell b = nvx_blank(t);
    nvx_fill(base, n * t->cols, b);
}

static void nvx_set_tabs(NvTerm *t) {
    free(t->tabs);
    t->tabs = (char *)calloc((size_t)t->cols + 1, 1);
    for (int i = 8; i < t->cols; i += 8) t->tabs[i] = 1;
}

/* a new size (also the first one) */
static void nvx_resize(NvTerm *t, int cols, int rows) {
    if (cols < 2) cols = 2;
    if (rows < 1) rows = 1;
    if (cols > 1000) cols = 1000;
    if (rows > 1000) rows = 1000;
    if (t->scr[0] && cols == t->cols && rows == t->rows) return;
    int oc = t->cols, orr = t->rows;
    int shift = 0;
    if (t->scr[0] && !t->alt && t->cy >= rows) shift = t->cy - rows + 1;       /* the cursor would fall off: the top rows go to the scroll back */
    for (int s = 0; s < 2; s++) {
        NvCell *ng = (NvCell *)malloc((size_t)cols * rows * sizeof(NvCell));
        NvCell b; b.cp = 0; b.fg = 0; b.bg = 0; b.attr = 0;
        nvx_fill(ng, cols * rows, b);
        if (t->scr[s]) {
            int sh = (s == 0) ? shift : 0;
            if (s == 0 && sh > 0 && t->alt == 0) for (int r = 0; r < sh && r < orr; r++) nvx_sb_push(t, t->scr[0] + (size_t)r * oc);
            for (int r = 0; r + sh < orr && r < rows; r++) {
                int nc = oc < cols ? oc : cols;
                memcpy(ng + (size_t)r * cols, t->scr[s] + (size_t)(r + sh) * oc, (size_t)nc * sizeof(NvCell));
                ng[(size_t)r * cols + nc - 1].attr &= (uint16_t)~NVA_WRAPPED;
            }
            free(t->scr[s]);
        }
        t->scr[s] = ng;
    }
    t->cols = cols; t->rows = rows;
    t->cy -= shift; if (t->cy < 0) t->cy = 0; if (t->cy >= rows) t->cy = rows - 1;
    if (t->cx >= cols) t->cx = cols - 1;
    t->top = 0; t->bot = rows - 1; t->wrap_pending = 0;
    if (t->scx >= cols) t->scx = cols - 1;
    if (t->scy >= rows) t->scy = rows - 1;
    nvx_set_tabs(t);
    if (t->vofs > t->sb_n) t->vofs = t->sb_n;
    t->sel.on = 0;
}

static void nvx_reset(NvTerm *t) {
    t->pfg = t->pbg = 0; t->pattr = 0;
    t->cx = t->cy = 0; t->wrap_pending = 0; t->top = 0; t->bot = t->rows - 1;
    t->autowrap = 1; t->origin = 0; t->insert = 0; t->appcur = 0; t->appkeypad = 0; t->bracketed = 0; t->cur_visible = 1;
    t->mouse_mode = 0; t->mouse_sgr = 0; t->alt_scroll = 1; t->app_cursor_style = -1;
    t->g0_graphics = t->g1_graphics = 0; t->gl = 0;
    t->ps = 0; t->utf_need = 0; t->scx = t->scy = 0; t->sfg = t->sbg = 0; t->sattr = 0; t->swrap = 0; t->sorigin = 0;
    if (t->tabs) nvx_set_tabs(t);
}

/* ================= 2: the parser ================= */
static void nvx_reply(NvTerm *t, const char *s, size_t n) {
    if (t->pty >= 0 && !t->test) nvpty_write(t->pty, s, (long)n);
    else if (t->replyn + (int)n < (int)sizeof t->reply) { memcpy(t->reply + t->replyn, s, n); t->replyn += (int)n; }
}

static int nvx_wcwidth(uint32_t c) {
    if (c < 0x300) return 1;
    if ((c >= 0x300 && c <= 0x36F) || (c >= 0x200B && c <= 0x200F) || (c >= 0xFE00 && c <= 0xFE0F) || (c >= 0x1AB0 && c <= 0x1AFF) || (c >= 0x20D0 && c <= 0x20FF) || c == 0x200D) return 0;
    if ((c >= 0x1100 && c <= 0x115F) || (c >= 0x2E80 && c <= 0x303E) || (c >= 0x3041 && c <= 0x33FF) || (c >= 0x3400 && c <= 0x4DBF) || (c >= 0x4E00 && c <= 0xA4CF) ||
        (c >= 0xAC00 && c <= 0xD7A3) || (c >= 0xF900 && c <= 0xFAFF) || (c >= 0xFE30 && c <= 0xFE6F) || (c >= 0xFF00 && c <= 0xFF60) || (c >= 0xFFE0 && c <= 0xFFE6) ||
        (c >= 0x1F300 && c <= 0x1F64F) || (c >= 0x1F900 && c <= 0x1F9FF) || (c >= 0x20000 && c <= 0x3FFFD)) return 2;
    return 1;
}

static uint32_t nvx_graphics(uint32_t c) {      /* DEC special graphics: ESC ( 0 */
    switch (c) {
    case 'j': return 0x2518; case 'k': return 0x2510; case 'l': return 0x250C; case 'm': return 0x2514; case 'n': return 0x253C;
    case 'q': return 0x2500; case 't': return 0x251C; case 'u': return 0x2524; case 'v': return 0x2534; case 'w': return 0x252C;
    case 'x': return 0x2502; case 'a': return 0x2592; case '`': return 0x25C6; case 'f': return 0xB0; case 'g': return 0xB1;
    case 'o': return 0x23BA; case 's': return 0x23BD; case '~': return 0xB7; case ',': return 0x2190; case '+': return 0x2192;
    case '.': return 0x2193; case '-': return 0x2191; case 'h': return 0x2592; case '0': return 0x2588;
    }
    return c;
}

static void nvx_linefeed(NvTerm *t) {
    if (t->cy == t->bot) nvx_scroll_up(t, t->top, t->bot, 1);
    else if (t->cy < t->rows - 1) t->cy++;
}
static void nvx_put(NvTerm *t, uint32_t cp) {
    if ((t->gl == 0 && t->g0_graphics) || (t->gl == 1 && t->g1_graphics)) cp = nvx_graphics(cp);
    int w = nvx_wcwidth(cp);
    if (w == 0) return;
    if (t->wrap_pending && t->autowrap) {
        nvx_row(t, t->cy)[t->cols - 1].attr |= NVA_WRAPPED;
        t->cx = 0; nvx_linefeed(t);
    }
    t->wrap_pending = 0;
    if (w == 2 && t->cx == t->cols - 1) {
        if (t->autowrap) { nvx_row(t, t->cy)[t->cx].cp = 0; nvx_row(t, t->cy)[t->cx].attr |= NVA_WRAPPED; t->cx = 0; nvx_linefeed(t); }
        else return;
    }
    NvCell *row = nvx_row(t, t->cy);
    if (t->insert) {
        int n = w;
        memmove(row + t->cx + n, row + t->cx, (size_t)(t->cols - t->cx - n) * sizeof(NvCell));
    }
    if (row[t->cx].attr & NVA_CONT && t->cx > 0) { row[t->cx - 1].cp = 0; row[t->cx - 1].attr &= (uint16_t)~NVA_WIDE; }
    if ((row[t->cx].attr & NVA_WIDE) && t->cx + 1 < t->cols) { row[t->cx + 1].cp = 0; row[t->cx + 1].attr &= (uint16_t)~NVA_CONT; }
    NvCell *c = &row[t->cx];
    c->cp = cp; c->fg = t->pfg; c->bg = t->pbg; c->attr = (uint16_t)(t->pattr & 0xFF) | (w == 2 ? NVA_WIDE : 0);
    if (w == 2) { NvCell *d = &row[t->cx + 1]; d->cp = 0; d->fg = t->pfg; d->bg = t->pbg; d->attr = NVA_CONT; }
    t->last_cp = cp;
    t->cx += w;
    if (t->cx >= t->cols) { t->cx = t->cols - 1; t->wrap_pending = 1; }
}

static int nvx_p(const NvTerm *t, int i, int def) { return (i < t->np && t->params[i] > 0) ? t->params[i] : def; }
static int nvx_p0(const NvTerm *t, int i, int def) { return (i < t->np && t->params[i] >= 0) ? t->params[i] : def; }

static void nvx_move(NvTerm *t, int x, int y) {
    if (x < 0) x = 0; if (x >= t->cols) x = t->cols - 1;
    int lo = t->origin ? t->top : 0, hi = t->origin ? t->bot : t->rows - 1;
    if (y < lo) y = lo; if (y > hi) y = hi;
    t->cx = x; t->cy = y; t->wrap_pending = 0;
}
static void nvx_erase(NvTerm *t, int r0, int c0, int r1, int c1) {      /* inclusive; cells get the background of the pen */
    NvCell b = nvx_blank(t);
    for (int r = r0; r <= r1; r++) {
        int a = (r == r0) ? c0 : 0, e = (r == r1) ? c1 : t->cols - 1;
        if (a < 0) a = 0; if (e >= t->cols) e = t->cols - 1;
        if (e >= a) nvx_fill(nvx_row(t, r) + a, e - a + 1, b);
    }
}

static void nvx_sgr(NvTerm *t) {
    if (t->np == 0) { t->pfg = t->pbg = 0; t->pattr = 0; return; }
    for (int i = 0; i < t->np; i++) {
        int v = t->params[i] < 0 ? 0 : t->params[i];
        if (v == 0) { t->pfg = t->pbg = 0; t->pattr = 0; }
        else if (v == 1) t->pattr |= NVA_BOLD;
        else if (v == 2) t->pattr |= NVA_DIM;
        else if (v == 3) t->pattr |= NVA_ITALIC;
        else if (v == 4) t->pattr |= NVA_UNDER;
        else if (v == 5 || v == 6) t->pattr |= NVA_BLINK;
        else if (v == 7) t->pattr |= NVA_INV;
        else if (v == 8) t->pattr |= NVA_HIDDEN;
        else if (v == 9) t->pattr |= NVA_STRIKE;
        else if (v == 21) t->pattr |= NVA_UNDER;
        else if (v == 22) t->pattr &= (uint16_t)~(NVA_BOLD | NVA_DIM);
        else if (v == 23) t->pattr &= (uint16_t)~NVA_ITALIC;
        else if (v == 24) t->pattr &= (uint16_t)~NVA_UNDER;
        else if (v == 25) t->pattr &= (uint16_t)~NVA_BLINK;
        else if (v == 27) t->pattr &= (uint16_t)~NVA_INV;
        else if (v == 28) t->pattr &= (uint16_t)~NVA_HIDDEN;
        else if (v == 29) t->pattr &= (uint16_t)~NVA_STRIKE;
        else if (v >= 30 && v <= 37) t->pfg = (2u << 24) | (uint32_t)(v - 30);
        else if (v == 39) t->pfg = 0;
        else if (v >= 40 && v <= 47) t->pbg = (2u << 24) | (uint32_t)(v - 40);
        else if (v == 49) t->pbg = 0;
        else if (v >= 90 && v <= 97) t->pfg = (2u << 24) | (uint32_t)(v - 90 + 8);
        else if (v >= 100 && v <= 107) t->pbg = (2u << 24) | (uint32_t)(v - 100 + 8);
        else if (v == 38 || v == 48) {
            uint32_t *dst = v == 38 ? &t->pfg : &t->pbg;
            if (i + 1 < t->np && t->params[i + 1] == 5 && i + 2 < t->np) { int n = t->params[i + 2]; if (n < 0) n = 0; if (n > 255) n = 255; *dst = (2u << 24) | (uint32_t)n; i += 2; }
            else if (i + 1 < t->np && t->params[i + 1] == 2 && i + 4 < t->np) {
                int k = i + 2;
                if (t->sub[i + 2] && t->params[i + 2] == -1 && i + 5 < t->np) { k = i + 3; i += 1; }     /* 38:2::r:g:b (an empty colour space id) */
                int r = t->params[k], g = t->params[k + 1], b = t->params[k + 2];
                if (r < 0) r = 0; if (g < 0) g = 0; if (b < 0) b = 0; if (r > 255) r = 255; if (g > 255) g = 255; if (b > 255) b = 255;
                *dst = (1u << 24) | ((uint32_t)r << 16) | ((uint32_t)g << 8) | (uint32_t)b; i += 4;
            } else i = t->np;
        }
    }
}

static void nvx_alt(NvTerm *t, int on, int save_cursor, int clear) {
    if (on == t->alt) return;
    if (on) {
        if (save_cursor) { t->scx = t->cx; t->scy = t->cy; t->sfg = t->pfg; t->sbg = t->pbg; t->sattr = t->pattr; }
        t->alt = 1;
        if (clear) { uint32_t b = t->pbg; t->pbg = 0; nvx_erase(t, 0, 0, t->rows - 1, t->cols - 1); t->pbg = b; }
        t->vofs = 0; t->sel.on = 0;
    } else {
        t->alt = 0; t->sel.on = 0;
        if (save_cursor) { t->cx = t->scx < t->cols ? t->scx : t->cols - 1; t->cy = t->scy < t->rows ? t->scy : t->rows - 1; t->pfg = t->sfg; t->pbg = t->sbg; t->pattr = t->sattr; }
    }
    t->top = 0; t->bot = t->rows - 1; t->wrap_pending = 0;
}

static void nvx_modes(NvTerm *t, int set) {
    for (int i = 0; i < t->np; i++) {
        int m = t->params[i];
        if (t->priv == '?') {
            switch (m) {
            case 1: t->appcur = set; break;
            case 6: t->origin = set; nvx_move(t, 0, 0); break;
            case 7: t->autowrap = set; break;
            case 25: t->cur_visible = set; break;
            case 47: case 1047: nvx_alt(t, set, 0, set); break;
            case 1048: if (set) { t->scx = t->cx; t->scy = t->cy; t->sfg = t->pfg; t->sbg = t->pbg; t->sattr = t->pattr; } else { t->cx = t->scx; t->cy = t->scy; t->pfg = t->sfg; t->pbg = t->sbg; t->pattr = t->sattr; } break;
            case 1049: nvx_alt(t, set, 1, set); break;
            case 2004: t->bracketed = set; break;
            case 1000: case 1002: case 1003: t->mouse_mode = set ? m : 0; break;
            case 1006: t->mouse_sgr = set; break;
            case 1007: t->alt_scroll = set; break;
            default: break;
            }
        } else {
            if (m == 4) t->insert = set;
        }
    }
}

static void nvx_csi(NvTerm *t, int f) {
    int p1 = nvx_p(t, 0, 1);
    switch (f) {
    case 'A': nvx_move(t, t->cx, t->cy - p1); if (t->cy < t->top && t->cy + p1 >= t->top) t->cy = t->top; break;
    case 'B': case 'e': nvx_move(t, t->cx, t->cy + p1); break;
    case 'C': case 'a': nvx_move(t, t->cx + p1, t->cy); break;
    case 'D': nvx_move(t, t->cx - p1, t->cy); break;
    case 'E': nvx_move(t, 0, t->cy + p1); break;
    case 'F': nvx_move(t, 0, t->cy - p1); break;
    case 'G': case '`': nvx_move(t, nvx_p(t, 0, 1) - 1, t->cy); break;
    case 'd': nvx_move(t, t->cx, (t->origin ? t->top : 0) + nvx_p(t, 0, 1) - 1); break;
    case 'H': case 'f': nvx_move(t, nvx_p(t, 1, 1) - 1, (t->origin ? t->top : 0) + nvx_p(t, 0, 1) - 1); break;
    case 'I': for (int i = 0; i < p1; i++) { int x = t->cx + 1; while (x < t->cols - 1 && !t->tabs[x]) x++; t->cx = x < t->cols ? x : t->cols - 1; } t->wrap_pending = 0; break;
    case 'Z': for (int i = 0; i < p1; i++) { int x = t->cx - 1; while (x > 0 && !t->tabs[x]) x--; t->cx = x < 0 ? 0 : x; } t->wrap_pending = 0; break;
    case 'J': {
        int m = nvx_p0(t, 0, 0);
        if (m == 0) nvx_erase(t, t->cy, t->cx, t->rows - 1, t->cols - 1);
        else if (m == 1) nvx_erase(t, 0, 0, t->cy, t->cx);
        else if (m == 2) nvx_erase(t, 0, 0, t->rows - 1, t->cols - 1);
        else if (m == 3 && !t->alt) { for (long i = 0; i < t->sb_n; i++) free(nvx_sb_at(t, i)->c); t->sb_n = 0; t->sb_head = 0; t->vofs = 0; }
        break; }
    case 'K': {
        int m = nvx_p0(t, 0, 0);
        if (m == 0) nvx_erase(t, t->cy, t->cx, t->cy, t->cols - 1);
        else if (m == 1) nvx_erase(t, t->cy, 0, t->cy, t->cx);
        else if (m == 2) nvx_erase(t, t->cy, 0, t->cy, t->cols - 1);
        break; }
    case 'L': if (t->cy >= t->top && t->cy <= t->bot) { nvx_scroll_down(t, t->cy, t->bot, p1); t->cx = 0; t->wrap_pending = 0; } break;
    case 'M': if (t->cy >= t->top && t->cy <= t->bot) {
        int h = t->bot - t->cy + 1, n = p1 > h ? h : p1;
        NvCell *base = nvx_row(t, t->cy);
        memmove(base, base + (size_t)n * t->cols, (size_t)(h - n) * t->cols * sizeof(NvCell));
        NvCell b = nvx_blank(t); nvx_fill(base + (size_t)(h - n) * t->cols, n * t->cols, b);
        t->cx = 0; t->wrap_pending = 0; } break;
    case '@': { int n = p1 > t->cols - t->cx ? t->cols - t->cx : p1; NvCell *row = nvx_row(t, t->cy); memmove(row + t->cx + n, row + t->cx, (size_t)(t->cols - t->cx - n) * sizeof(NvCell)); NvCell b = nvx_blank(t); nvx_fill(row + t->cx, n, b); break; }
    case 'P': { int n = p1 > t->cols - t->cx ? t->cols - t->cx : p1; NvCell *row = nvx_row(t, t->cy); memmove(row + t->cx, row + t->cx + n, (size_t)(t->cols - t->cx - n) * sizeof(NvCell)); NvCell b = nvx_blank(t); nvx_fill(row + t->cols - n, n, b); break; }
    case 'X': { int n = p1 > t->cols - t->cx ? t->cols - t->cx : p1; NvCell b = nvx_blank(t); nvx_fill(nvx_row(t, t->cy) + t->cx, n, b); break; }
    case 'S': nvx_scroll_up(t, t->top, t->bot, p1); break;
    case 'T': if (t->priv == 0) nvx_scroll_down(t, t->top, t->bot, p1); break;
    case 'b': for (int i = 0; i < p1 && i < 2000; i++) nvx_put(t, t->last_cp ? t->last_cp : ' '); break;
    case 'g': { int m = nvx_p0(t, 0, 0); if (m == 0 && t->cx < t->cols) t->tabs[t->cx] = 0; else if (m == 3) memset(t->tabs, 0, (size_t)t->cols); break; }
    case 'm': if (t->priv == 0) nvx_sgr(t); break;
    case 'r': if (t->priv == 0) {
        int a = nvx_p(t, 0, 1) - 1, b = nvx_p(t, 1, t->rows) - 1;
        if (a < 0) a = 0; if (b >= t->rows) b = t->rows - 1;
        if (b > a) { t->top = a; t->bot = b; nvx_move(t, 0, 0); } } break;
    case 's': if (t->priv == 0 && t->np == 0) { t->scx = t->cx; t->scy = t->cy; t->sfg = t->pfg; t->sbg = t->pbg; t->sattr = t->pattr; t->swrap = t->wrap_pending; t->sorigin = t->origin; } break;
    case 'u': if (t->priv == 0) { t->cx = t->scx < t->cols ? t->scx : t->cols - 1; t->cy = t->scy < t->rows ? t->scy : t->rows - 1; t->pfg = t->sfg; t->pbg = t->sbg; t->pattr = t->sattr; t->wrap_pending = 0; } break;
    case 'h': nvx_modes(t, 1); break;
    case 'l': nvx_modes(t, 0); break;
    case 'n': {
        int m = nvx_p0(t, 0, 0);
        if (m == 5) nvx_reply(t, "\x1b[0n", 4);
        else if (m == 6) { char b[32]; int y = t->cy + 1 - (t->origin ? t->top : 0); int n = snprintf(b, sizeof b, "\x1b[%d;%dR", y, t->cx + 1); nvx_reply(t, b, (size_t)n); }
        break; }
    case 'c':
        if (t->priv == '>') nvx_reply(t, "\x1b[>0;0;0c", 9);
        else if (t->priv == 0) nvx_reply(t, "\x1b[?1;2c", 7);
        break;
    case 'q': if (t->inter == ' ') { int m = nvx_p0(t, 0, 0); t->app_cursor_style = (m == 0) ? -1 : (m <= 2) ? 0 : (m <= 4) ? 2 : 1; } break;
    case 'p': if (t->inter == '!') { nvx_reset(t); nvx_erase(t, 0, 0, t->rows - 1, t->cols - 1); } break;
    default: break;
    }
}

static void nvx_osc(NvTerm *t) {
    t->osc[t->oscn] = 0;
    int cmd = 0; const char *p = t->osc;
    while (*p >= '0' && *p <= '9') { cmd = cmd * 10 + (*p - '0'); p++; }
    if (*p == ';') p++;
    if (cmd == 0 || cmd == 2) { snprintf(t->title, sizeof t->title, "%s", p); }
}

static void nvx_ground_byte(NvTerm *t, unsigned char b);
static void nvx_byte(NvTerm *t, unsigned char b) {
    switch (t->ps) {
    case 0: nvx_ground_byte(t, b); return;
    case 1:                                                     /* after ESC */
        t->ps = 0;
        switch (b) {
        case '[': t->ps = 2; t->np = 0; t->cur_has = 0; t->last_semi = 0; t->priv = 0; t->inter = 0; memset(t->params, 0, sizeof t->params); memset(t->sub, 0, sizeof t->sub); return;
        case ']': t->ps = 3; t->oscn = 0; return;
        case 'P': case '_': case '^': case 'X': t->ps = 6; return;
        case '(': case ')': case '*': case '+': case '#': case '%': case ' ': t->ps = 5; t->inter = b; return;
        case '7': t->scx = t->cx; t->scy = t->cy; t->sfg = t->pfg; t->sbg = t->pbg; t->sattr = t->pattr; return;
        case '8': t->cx = t->scx < t->cols ? t->scx : t->cols - 1; t->cy = t->scy < t->rows ? t->scy : t->rows - 1; t->pfg = t->sfg; t->pbg = t->sbg; t->pattr = t->sattr; t->wrap_pending = 0; return;
        case 'D': nvx_linefeed(t); return;
        case 'E': t->cx = 0; nvx_linefeed(t); return;
        case 'M': if (t->cy == t->top) nvx_scroll_down(t, t->top, t->bot, 1); else if (t->cy > 0) t->cy--; return;
        case 'H': if (t->cx < t->cols) t->tabs[t->cx] = 1; return;
        case '=': t->appkeypad = 1; return;
        case '>': t->appkeypad = 0; return;
        case 'c': nvx_reset(t); nvx_erase(t, 0, 0, t->rows - 1, t->cols - 1); return;
        default: return;
        }
    case 2:                                                     /* CSI */
        if (b >= '0' && b <= '9') {
            t->last_semi = 0;
            if (!t->cur_has) { if (t->np < 23) { t->params[t->np] = 0; t->np++; } t->cur_has = 1; }
            int i = t->np - 1;
            t->params[i] = t->params[i] * 10 + (b - '0'); if (t->params[i] > 100000) t->params[i] = 100000;
            return;
        }
        if (b == ';' || b == ':') {
            if (!t->cur_has && t->np < 23) { t->params[t->np] = -1; t->np++; }       /* an empty parameter */
            t->cur_has = 0; t->last_semi = 1;
            if (t->np < 23) t->sub[t->np] = (b == ':');                              /* the next parameter came after a colon */
            return;
        }
        if (b == '?' || b == '>' || b == '<' || b == '=') { if (t->np == 0 && !t->cur_has) t->priv = b; return; }
        if (b >= 0x20 && b <= 0x2F) { t->inter = b; return; }
        if (b >= 0x40 && b <= 0x7E) { t->ps = 0; if (t->last_semi && !t->cur_has && t->np < 23) { t->params[t->np] = -1; t->np++; } nvx_csi(t, b); return; }
        if (b == 0x1b) { t->ps = 1; return; }
        if (b == 0x18 || b == 0x1a) { t->ps = 0; return; }
        if (b == '\n' || b == '\r' || b == '\b' || b == '\t') { nvx_ground_byte(t, b); return; }
        return;
    case 3:                                                     /* OSC: until BEL or ESC \ */
        if (b == 7) { nvx_osc(t); t->ps = 0; return; }
        if (b == 0x1b) { t->ps = 4; return; }
        if (t->oscn < (int)sizeof t->osc - 1) t->osc[t->oscn++] = (char)b;
        return;
    case 4:
        if (b == '\\') { nvx_osc(t); t->ps = 0; return; }
        t->ps = 0; nvx_byte(t, b); return;
    case 5: {                                                   /* ESC ( 0 : one more byte */
        int inter = t->inter; t->ps = 0;
        if (inter == '(') t->g0_graphics = (b == '0');
        else if (inter == ')') t->g1_graphics = (b == '0');
        else if (inter == '#' && b == '8') { for (int r = 0; r < t->rows; r++) for (int c = 0; c < t->cols; c++) { NvCell *x = &nvx_row(t, r)[c]; x->cp = 'E'; x->fg = x->bg = 0; x->attr = 0; } }
        return; }
    case 6:                                                     /* DCS / APC / PM: ignored until ST */
        if (b == 7) { t->ps = 0; return; }
        if (b == 0x1b) { t->ps = 4; t->oscn = 0; t->osc[0] = 0; return; }
        return;
    }
}
static void nvx_ground_byte(NvTerm *t, unsigned char b) {
    if (t->utf_need > 0) {
        if ((b & 0xC0) == 0x80) {
            t->utf = (t->utf << 6) | (b & 0x3F);
            if (--t->utf_need == 0) { uint32_t c = t->utf; if (c > 0x10FFFF || (c >= 0xD800 && c <= 0xDFFF)) c = 0xFFFD; nvx_put(t, c); }
            return;
        }
        t->utf_need = 0; nvx_put(t, 0xFFFD);                  /* a broken letter: show a mark, then read this byte again */
    }
    if (b >= 0x80) {
        if ((b & 0xE0) == 0xC0) { t->utf = b & 0x1F; t->utf_need = 1; }
        else if ((b & 0xF0) == 0xE0) { t->utf = b & 0x0F; t->utf_need = 2; }
        else if ((b & 0xF8) == 0xF0) { t->utf = b & 0x07; t->utf_need = 3; }
        else nvx_put(t, 0xFFFD);
        return;
    }
    switch (b) {
    case 0x07: t->bell = 1; return;
    case 0x08: if (t->cx > 0) t->cx--; t->wrap_pending = 0; return;
    case 0x09: { int x = t->cx + 1; while (x < t->cols - 1 && !t->tabs[x]) x++; t->cx = x < t->cols ? x : t->cols - 1; t->wrap_pending = 0; return; }
    case 0x0a: case 0x0b: case 0x0c: nvx_linefeed(t); t->wrap_pending = 0; return;
    case 0x0d: t->cx = 0; t->wrap_pending = 0; return;
    case 0x0e: t->gl = 1; return;
    case 0x0f: t->gl = 0; return;
    case 0x1b: t->ps = 1; return;
    case 0x00: case 0x7f: return;
    default: break;
    }
    if (b < 0x20) return;
    nvx_put(t, b);
}

static void nvx_feed(NvTerm *t, const char *s, long n) {
    for (long i = 0; i < n; i++) nvx_byte(t, (unsigned char)s[i]);
    if (n > 0) t->changed = 1;
}

/* ================= 3: the pty and the frame ================= */
static double nvx_now(void) { struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts); return ts.tv_sec + ts.tv_nsec / 1e9; }
static int nvx_frame_no;
static int nvx_n_auto;

static NvTerm *nvx_get(int slot) { return (slot >= 0 && slot < NVTERM_MAX && nvx_t[slot].used) ? &nvx_t[slot] : NULL; }
static char *nvx_dup(const char *s) { return s ? strdup(s) : NULL; }
static void nvx_set_str(char **dst, const char *s) {
    if (*dst && s && !strcmp(*dst, s)) return;
    if (!*dst && !s) return;
    free(*dst); *dst = nvx_dup(s);
}

static void nvx_shutdown(void) {
    for (int i = 0; i < NVTERM_MAX; i++) if (nvx_t[i].used && nvx_t[i].pty >= 0) nvpty_close(nvx_t[i].pty);
}

static void nvx_failure(NvTerm *t, const char *why) {
    t->failed = 1; t->ended = 1; t->exit_code = 127; t->end_noted = 1; t->exited_ev = 1;
    snprintf(t->failmsg, sizeof t->failmsg, "%s", why);
    char m[400]; int n = snprintf(m, sizeof m, "\x1b[31mterminal: %s\x1b[0m\r\n", why);
    nvx_feed(t, m, n);
}

static void nvx_spawn(NvTerm *t) {
    t->started = 1;
    long flags = (t->cfg.login == 0) ? 0 : 1;
    const char *cmd = "";
    if (t->cfg.cmd && *t->cfg.cmd) { flags |= 2; cmd = t->cfg.cmd; }
    else if (t->cfg.shell && *t->cfg.shell) cmd = t->cfg.shell;
    long h = nvpty_open(cmd, t->cfg.folder, t->cols, t->rows, flags);
    if (h < 0) { t->pty = -1; nvx_failure(t, nvpty_last); return; }
    t->pty = (int)h;
    if (!nvx_registered) { nvx_registered = 1; atexit(nvx_shutdown); }
}

static void nvx_end_note(NvTerm *t) {
    t->ended = 1; t->end_noted = 1; t->exited_ev = 1;
    NvPtyRec *p = nvpty_get(t->pty);
    t->exit_code = p ? p->code : 0;
    if (t->cfg.keep_open != 0) {
        char m[160]; int n = snprintf(m, sizeof m, "\r\n\x1b[2m[Process completed, exit code %d]\x1b[0m\r\n", t->exit_code);
        nvx_feed(t, m, n);
    }
}

static void nvx_pump_one(NvTerm *t) {
    if (t->pty < 0 || t->end_noted) return;
    static char buf[65536];
    for (int round = 0; round < 16; round++) {
        long n = nvpty_read(t->pty, buf, (long)sizeof buf);
        if (n > 0) { nvx_feed(t, buf, n); if (n < (long)sizeof buf) break; }
        else break;
    }
    if (!nvpty_alive(t->pty)) {
        for (int round = 0; round < 16; round++) { long n = nvpty_read(t->pty, buf, (long)sizeof buf); if (n > 0) nvx_feed(t, buf, n); else break; }      /* the last words */
        nvx_end_note(t);
    }
}
static void nvx_settle(void);
/* a test run (NV_WIN_DUMP) lets the programs finish once, in frame 3: the later frames (and what the program prints from them) then see the answers */
void nvterm_pump(void) {
    for (int i = 0; i < NVTERM_MAX; i++) if (nvx_t[i].used && !nvx_t[i].test) nvx_pump_one(&nvx_t[i]);
    if (nvx_frame_no == 3 && getenv("NV_WIN_DUMP")) nvx_settle();
}

void nvterm_begin_frame(void) { nvx_frame_no++; nvx_n_auto = 0; }
void nvterm_clear_events(void) {
    for (int i = 0; i < NVTERM_MAX; i++) if (nvx_t[i].used) { nvx_t[i].changed = 0; nvx_t[i].exited_ev = 0; nvx_t[i].bell = 0; }
}
int nvterm_shown(void) { int n = 0; for (int i = 0; i < NVTERM_MAX; i++) if (nvx_t[i].used && nvx_t[i].seen == nvx_frame_no) n++; return n; }
int nvterm_count(void) { int n = 0; for (int i = 0; i < NVTERM_MAX; i++) if (nvx_t[i].used) n++; return n; }

int nvterm_find(const char *id) {
    for (int i = 0; i < NVTERM_MAX; i++) if (nvx_t[i].used && !strcmp(nvx_t[i].id, id)) return i;
    return -1;
}

int nvterm_new_slot(const char *id) {
    char key[96];
    int named = id && *id;
    if (named) snprintf(key, sizeof key, "%s", id); else snprintf(key, sizeof key, "#%d", ++nvx_n_auto);
    int s = nvterm_find(key);
    if (s >= 0) {
        if (nvx_t[s].seen == nvx_frame_no) return -2;          /* the same id twice in one frame */
        nvx_t[s].seen = nvx_frame_no;
        return s;
    }
    for (int i = 0; i < NVTERM_MAX; i++) if (!nvx_t[i].used) {
        NvTerm *t = &nvx_t[i];
        memset(t, 0, sizeof *t);
        t->used = 1; t->seen = nvx_frame_no; t->pty = -1;
        snprintf(t->id, sizeof t->id, "%s", key); t->auto_id = !named;
        t->cfg.login = -1; t->cfg.scrollback = -1; t->cfg.blink = -1; t->cfg.keep_open = 1;
        return i;
    }
    return -1;
}

void nvterm_cfg(int slot, const NvTermCfg *c) {
    NvTerm *t = nvx_get(slot);
    if (!t) return;
    nvx_set_str(&t->cfg.cmd, c->cmd); nvx_set_str(&t->cfg.shell, c->shell); nvx_set_str(&t->cfg.folder, c->folder);
    t->cfg.login = c->login; t->cfg.scrollback = c->scrollback; t->cfg.cursor = c->cursor; t->cfg.blink = c->blink; t->cfg.read_only = c->read_only;
    t->cfg.focus_req = c->focus_req; t->cfg.rows = c->rows; t->cfg.cols = c->cols; t->cfg.keep_open = c->keep_open; t->cfg.fs = c->fs; t->cfg.pad = c->pad;
    if (c->focus_req && !t->focus_req_done) { t->focus_req_done = 1; nvx_focus = slot; nvt_set_focus(-1); }
}

static void nvx_new_screen(NvTerm *t, int cols, int rows) {
    t->sb_max = t->cfg.scrollback >= 0 ? t->cfg.scrollback : 2000;
    if (t->sb_max > 100000) t->sb_max = 100000;
    nvx_resize(t, cols, rows);
    nvx_reset(t);
    nvx_set_tabs(t);
}

void nvterm_geom(int slot, double x, double y, double w, double h) {
    NvTerm *t = nvx_get(slot);
    if (!t) return;
    t->bx = x; t->by = y; t->bw = w; t->bh = h;
    double fs = t->cfg.fs > 0 ? t->cfg.fs : 13.0, pad = t->cfg.pad >= 0 ? t->cfg.pad : 4.0;
    nvx_cell_metrics(t, fs);
    t->cx0 = x + pad; t->cy0 = y + pad;
    int cols = t->cfg.cols > 0 ? t->cfg.cols : (int)((w - 2 * pad) / t->cellw);
    int rows = t->cfg.rows > 0 ? t->cfg.rows : (int)((h - 2 * pad) / t->cellh);
    if (cols < 2) cols = 2;
    if (rows < 1) rows = 1;
    t->geom = 1;
    if (!t->scr[0]) { nvx_new_screen(t, cols, rows); nvx_spawn(t); }
    else if (cols != t->cols || rows != t->rows) { nvx_resize(t, cols, rows); if (t->pty >= 0 && !t->ended) nvpty_resize(t->pty, cols, rows); }
}

/* ================= 4: selection, keys, paste, mouse ================= */
static const NvCell nvx_none = { 0, 0, 0, 0 };
static long nvx_abs_of_row(const NvTerm *t, int r) { return t->alt ? r : t->sb_n - t->vofs + r; }
static const NvCell *nvx_cell_abs(NvTerm *t, long abs, int col) {
    if (abs < 0 || col < 0) return &nvx_none;
    if (!t->alt && abs < t->sb_n) { NvLine *l = nvx_sb_at(t, abs); return (col < l->n) ? &l->c[col] : &nvx_none; }
    long r = t->alt ? abs : abs - t->sb_n;
    if (r < 0 || r >= t->rows || col >= t->cols) return &nvx_none;
    return &t->scr[t->alt][(size_t)r * t->cols + col];
}
static int nvx_line_wrapped(NvTerm *t, long abs) {
    if (!t->alt && abs < t->sb_n) return nvx_sb_at(t, abs)->wrapped;
    long r = t->alt ? abs : abs - t->sb_n;
    if (r < 0 || r >= t->rows) return 0;
    return (t->scr[t->alt][(size_t)r * t->cols + t->cols - 1].attr & NVA_WRAPPED) != 0;
}
static long nvx_total_lines(const NvTerm *t) { return t->alt ? t->rows : t->sb_n + t->rows; }

static void nvx_sel_order(const NvTerm *t, long *l0, int *c0, long *l1, int *c1) {
    if (t->sel.a_line < t->sel.b_line || (t->sel.a_line == t->sel.b_line && t->sel.a_col <= t->sel.b_col)) { *l0 = t->sel.a_line; *c0 = t->sel.a_col; *l1 = t->sel.b_line; *c1 = t->sel.b_col; }
    else { *l0 = t->sel.b_line; *c0 = t->sel.b_col; *l1 = t->sel.a_line; *c1 = t->sel.a_col; }
}
static void nvx_utf8(char **b, size_t *n, size_t *cap, uint32_t c) {
    if (*n + 5 > *cap) { *cap = *cap * 2 + 64; *b = (char *)realloc(*b, *cap); }
    char *p = *b + *n;
    if (c < 0x80) { *p = (char)c; *n += 1; }
    else if (c < 0x800) { p[0] = (char)(0xC0 | (c >> 6)); p[1] = (char)(0x80 | (c & 0x3F)); *n += 2; }
    else if (c < 0x10000) { p[0] = (char)(0xE0 | (c >> 12)); p[1] = (char)(0x80 | ((c >> 6) & 0x3F)); p[2] = (char)(0x80 | (c & 0x3F)); *n += 3; }
    else { p[0] = (char)(0xF0 | (c >> 18)); p[1] = (char)(0x80 | ((c >> 12) & 0x3F)); p[2] = (char)(0x80 | ((c >> 6) & 0x3F)); p[3] = (char)(0x80 | (c & 0x3F)); *n += 4; }
}
/* the text of lines l0..l1 (columns c0 of the first, c1 of the last, inclusive; c1 < 0 = to the end); blank ends are cut unless the line goes on in the next one */
static char *nvx_range_text(NvTerm *t, long l0, int c0, long l1, int c1, size_t *outn) {
    char *b = NULL; size_t n = 0, cap = 0;
    for (long l = l0; l <= l1; l++) {
        int a = (l == l0) ? c0 : 0;
        int e = (l == l1 && c1 >= 0) ? c1 : t->cols - 1;
        if (!t->alt && l < t->sb_n) { int ln = nvx_sb_at(t, l)->n; if (l != l1 || c1 < 0) { if (e > ln - 1 && !nvx_line_wrapped(t, l)) e = ln - 1; } }
        size_t start = n; size_t lastnb = n;
        for (int c = a; c <= e; c++) {
            const NvCell *x = nvx_cell_abs(t, l, c);
            if (x->attr & NVA_CONT) continue;
            uint32_t cp = x->cp ? x->cp : ' ';
            nvx_utf8(&b, &n, &cap, cp);
            if (x->cp && x->cp != ' ') lastnb = n;
        }
        if (!nvx_line_wrapped(t, l)) { n = lastnb > start ? lastnb : start; if (l < l1) nvx_utf8(&b, &n, &cap, '\n'); }
    }
    if (!b) { b = (char *)malloc(1); }
    b = (char *)realloc(b, n + 1); b[n] = 0;
    *outn = n;
    return b;
}
static char *nvx_sel_text(NvTerm *t, size_t *n) {
    if (!t->sel.on) { char *e = (char *)malloc(1); e[0] = 0; *n = 0; return e; }
    long l0, l1; int c0, c1;
    nvx_sel_order(t, &l0, &c0, &l1, &c1);
    return nvx_range_text(t, l0, c0, l1, c1, n);
}

static int nvx_is_word(uint32_t c) { return c >= 128 || isalnum((int)c) || strchr("_-./~:+@%#=?&,", (int)c) != NULL; }
static void nvx_sel_word(NvTerm *t, long line, int col) {
    int a = col, b = col;
    const NvCell *x = nvx_cell_abs(t, line, col);
    uint32_t c0 = x->cp ? x->cp : ' ';
    int kind = nvx_is_word(c0) && c0 != ' ';
    while (a > 0) { const NvCell *y = nvx_cell_abs(t, line, a - 1); uint32_t c = y->cp ? y->cp : ' '; if ((nvx_is_word(c) && c != ' ') != kind) break; a--; }
    while (b < t->cols - 1) { const NvCell *y = nvx_cell_abs(t, line, b + 1); uint32_t c = y->cp ? y->cp : ' '; if ((nvx_is_word(c) && c != ' ') != kind) break; b++; }
    t->sel.on = 1; t->sel.a_line = t->sel.b_line = line; t->sel.a_col = a; t->sel.b_col = b;
}

static const char *nvx_clip_get(void) {
    if (nvterm_clip_get_hook) return nvterm_clip_get_hook();
    return NULL;
}
static char *nvx_own_clip;     /* a Linux test run without a system clipboard */
static void nvx_copy_sel(NvTerm *t) {
    size_t n; char *s = nvx_sel_text(t, &n);
    if (n > 0) {
        if (nvterm_clip_set_hook) nvterm_clip_set_hook(s);
        else { free(nvx_own_clip); nvx_own_clip = strdup(s); }
    }
    free(s);
}

static void nvx_send(NvTerm *t, const char *s, size_t n) {
    if (t->pty < 0 || t->ended || t->cfg.read_only) return;
    nvpty_write(t->pty, s, (long)n);
    t->vofs = 0;
}
static void nvx_user_input(NvTerm *t) { t->vofs = 0; t->sel.on = 0; }

static int nvx_base_char(int code, int shift, char *out) {
    if (code >= NVK_A && code <= NVK_Z) { *out = (char)((shift ? 'A' : 'a') + (code - NVK_A)); return 1; }
    if (code >= NVK_Num0 && code <= NVK_Num9) { const char *sh = ")!@#$%^&*("; int d = code - NVK_Num0; *out = shift ? sh[d] : (char)('0' + d); return 1; }
    switch (code) {
    case NVK_Minus: *out = shift ? '_' : '-'; return 1; case NVK_Equals: *out = shift ? '+' : '='; return 1;
    case NVK_LeftBracket: *out = shift ? '{' : '['; return 1; case NVK_RightBracket: *out = shift ? '}' : ']'; return 1;
    case NVK_Backslash: *out = shift ? '|' : '\\'; return 1; case NVK_Semicolon: *out = shift ? ':' : ';'; return 1;
    case NVK_Quote: *out = shift ? '"' : '\''; return 1; case NVK_Comma: *out = shift ? '<' : ','; return 1;
    case NVK_Dot: *out = shift ? '>' : '.'; return 1; case NVK_Slash: *out = shift ? '?' : '/'; return 1;
    case NVK_Backtick: *out = shift ? '~' : '`'; return 1; case NVK_Space: *out = ' '; return 1;
    }
    return 0;
}

int nvterm_focus_slot(void) { return (nvx_focus >= 0 && nvx_get(nvx_focus)) ? nvx_focus : -1; }
void nvterm_set_focus(int slot) { nvx_focus = nvx_get(slot) ? slot : -1; if (nvx_focus >= 0) nvt_set_focus(-1); }
void nvterm_unfocus(void) { nvx_focus = -1; }

/* the bytes a program expects for a key: arrows (application mode), F-keys, Ctrl letters, Alt = Escape first ..  0 = this is not a terminal key */
static int nvx_key_bytes(NvTerm *t, int code, int mods, const char *chars, char *o) {
    int shift = (mods & NVK_SHIFT) != 0, alt = (mods & NVK_ALT) != 0, ctrl = (mods & NVK_CTRL) != 0;
    int m = 1 + (shift ? 1 : 0) + (alt ? 2 : 0) + (ctrl ? 4 : 0);
    int n = 0;
    const char *arrow = NULL;
    switch (code) {
    case NVK_Up: arrow = "A"; break; case NVK_Down: arrow = "B"; break; case NVK_Right: arrow = "C"; break; case NVK_Left: arrow = "D"; break;
    case NVK_Home: arrow = "H"; break; case NVK_End: arrow = "F"; break;
    default: break;
    }
    if (arrow) {
        if (alt && !shift && !ctrl && (code == NVK_Left)) { memcpy(o, "\x1b" "b", 2); return 2; }
        if (alt && !shift && !ctrl && (code == NVK_Right)) { memcpy(o, "\x1b" "f", 2); return 2; }
        if (m > 1) return snprintf(o, 32, "\x1b[1;%d%s", m, arrow);
        return snprintf(o, 32, t->appcur ? "\x1bO%s" : "\x1b[%s", arrow);
    }
    switch (code) {
    case NVK_Enter: case NVK_PadEnter: if (ctrl) { o[0] = '\n'; return 1; } o[0] = '\r'; return 1;
    case NVK_Tab: if (shift) return snprintf(o, 32, "\x1b[Z"); o[0] = '\t'; return 1;
    case NVK_Escape: o[0] = 27; return 1;
    case NVK_Backspace: if (alt) { o[0] = 27; o[1] = 127; return 2; } if (ctrl) { o[0] = 8; return 1; } o[0] = 127; return 1;
    case NVK_Delete: if (alt) return snprintf(o, 32, "\x1b" "d"); if (m > 1) return snprintf(o, 32, "\x1b[3;%d~", m); return snprintf(o, 32, "\x1b[3~");
    case NVK_PageUp: return m > 1 ? snprintf(o, 32, "\x1b[5;%d~", m) : snprintf(o, 32, "\x1b[5~");
    case NVK_PageDown: return m > 1 ? snprintf(o, 32, "\x1b[6;%d~", m) : snprintf(o, 32, "\x1b[6~");
    case NVK_F1: case NVK_F2: case NVK_F3: case NVK_F4: { const char *c = "PQRS"; return m > 1 ? snprintf(o, 32, "\x1b[1;%d%c", m, c[code - NVK_F1]) : snprintf(o, 32, "\x1bO%c", c[code - NVK_F1]); }
    case NVK_F5: case NVK_F6: case NVK_F7: case NVK_F8: case NVK_F9: case NVK_F10: case NVK_F11: case NVK_F12: {
        static const int num[] = { 15, 17, 18, 19, 20, 21, 23, 24 };
        int v = num[code - NVK_F5];
        return m > 1 ? snprintf(o, 32, "\x1b[%d;%d~", v, m) : snprintf(o, 32, "\x1b[%d~", v); }
    default: break;
    }
    char ch;
    if (ctrl) {                                             /* Ctrl + letter = the control letter */
        if (code >= NVK_A && code <= NVK_Z) { o[0] = (char)(1 + code - NVK_A); return 1; }
        if (code == NVK_Space || code == NVK_Num2) { o[0] = 0; return 1; }
        if (code == NVK_LeftBracket) { o[0] = 27; return 1; }
        if (code == NVK_Backslash) { o[0] = 28; return 1; }
        if (code == NVK_RightBracket) { o[0] = 29; return 1; }
        if (code == NVK_Num6) { o[0] = 30; return 1; }
        if (code == NVK_Minus || code == NVK_Slash) { o[0] = 31; return 1; }
        return 0;
    }
    if (alt) {                                              /* Alt + key = Escape, then the key (the base letter, not the composed one) */
        if (nvx_base_char(code, shift, &ch)) { o[0] = 27; o[1] = ch; return 2; }
        return 0;
    }
    if (chars && *chars && (unsigned char)chars[0] >= 32 && chars[0] != 127 && (unsigned char)chars[0] != 0xEF) {      /* a letter of the keyboard (also a Hindi one) */
        n = (int)strlen(chars); if (n > 30) n = 30; memcpy(o, chars, (size_t)n); return n;
    }
    if (nvx_base_char(code, shift, &ch)) { o[0] = ch; return 1; }
    return 0;
}

int nvterm_paste(void) {
    NvTerm *t = nvx_get(nvterm_focus_slot());
    if (!t) return 0;
    const char *s = nvx_clip_get();
    if (!s) s = nvx_own_clip;
    if (!s || !*s) return 1;
    nvx_user_input(t);
    if (t->bracketed) nvx_send(t, "\x1b[200~", 6);
    nvx_send(t, s, strlen(s));
    if (t->bracketed) nvx_send(t, "\x1b[201~", 6);
    return 1;
}

int nvterm_key(int code, int mods, const char *chars) {
    NvTerm *t = nvx_get(nvx_focus);
    if (!t) return 0;
    if (nvt_focus_slot() >= 0) { nvx_focus = -1; return 0; }          /* a TextBox has the keyboard now (a later click) */
    if (!t->scr[0]) return 0;
    if (code <= 0 || code >= NVK_COUNT) return 0;
    if (mods & NVK_CMD) {                                              /* the Mac's own shortcuts of a terminal; other Cmd keys belong to the program (Key(Cmd and T)) */
        if (code == NVK_C) { if (t->sel.on) nvx_copy_sel(t); return 1; }
        if (code == NVK_V) return nvterm_paste();
        if (code == NVK_A) { t->sel.on = 1; t->sel.a_line = 0; t->sel.a_col = 0; t->sel.b_line = nvx_total_lines(t) - 1; t->sel.b_col = t->cols - 1; return 1; }
        if (code == NVK_K) { nvterm_do(t->id, 2, ""); return 1; }
        if (code == NVK_Left) { nvx_user_input(t); nvx_send(t, "\x01", 1); return 1; }
        if (code == NVK_Right) { nvx_user_input(t); nvx_send(t, "\x05", 1); return 1; }
        if (code == NVK_Backspace) { nvx_user_input(t); nvx_send(t, "\x15", 1); return 1; }
        return 0;
    }
    if ((mods & NVK_SHIFT) && !(mods & (NVK_ALT | NVK_CTRL)) && !t->alt && (code == NVK_PageUp || code == NVK_PageDown || code == NVK_Home || code == NVK_End)) {
        if (code == NVK_PageUp) t->vofs += t->rows - 1;
        else if (code == NVK_PageDown) t->vofs -= t->rows - 1;
        else if (code == NVK_Home) t->vofs = t->sb_n;
        else t->vofs = 0;
        if (t->vofs < 0) t->vofs = 0; if (t->vofs > t->sb_n) t->vofs = t->sb_n;
        return 1;
    }
    char o[40];
    int n = nvx_key_bytes(t, code, mods, chars, o);
    if (n <= 0) return 0;
    nvx_user_input(t);
    nvx_send(t, o, (size_t)n);
    return 1;
}

int nvterm_type(const char *s) {
    NvTerm *t = nvx_get(nvterm_focus_slot());
    if (!t || !s || !*s) return 0;
    if (nvt_focus_slot() >= 0) { nvx_focus = -1; return 0; }
    nvx_user_input(t);
    nvx_send(t, s, strlen(s));
    return 1;
}

int nvterm_hit(double x, double y) {
    for (int i = NVTERM_MAX - 1; i >= 0; i--) {
        const NvTerm *t = &nvx_t[i];
        if (t->used && t->seen == nvx_frame_no && t->geom && x >= t->bx && x < t->bx + t->bw && y >= t->by && y < t->by + t->bh) return i;
    }
    return -1;
}
int nvterm_dragging(void) { return nvx_drag >= 0; }

static void nvx_cell_at(const NvTerm *t, double x, double y, int *col, int *row) {
    int c = (int)floor((x - t->cx0) / t->cellw), r = (int)floor((y - t->cy0) / t->cellh);
    if (c < 0) c = 0; if (c >= t->cols) c = t->cols - 1;
    if (r < 0) r = 0; if (r >= t->rows) r = t->rows - 1;
    *col = c; *row = r;
}
/* the mouse of a program that asked for it (vim mouse=a, less, tmux): press 0 / 1 / 2, release, motion, wheel 64 / 65 */
static void nvx_mouse_report(NvTerm *t, int button, int col, int row, int press, int motion) {
    char b[40]; int n;
    int cb = button + (motion ? 32 : 0);
    if (t->mouse_sgr) n = snprintf(b, sizeof b, "\x1b[<%d;%d;%d%c", cb, col + 1, row + 1, press ? 'M' : 'm');
    else { if (!press && !motion) cb = 3; if (col > 222 || row > 222) return; n = snprintf(b, sizeof b, "\x1b[M%c%c%c", 32 + cb, 33 + col, 33 + row); }
    nvx_send(t, b, (size_t)n);
}

void nvterm_mouse(int phase, double x, double y, int clicks, int shift) {
    if (phase < 0) return;
    if (phase == 0) {
        int hit = nvterm_hit(x, y);
        if (hit < 0) { nvx_focus = -1; return; }
        NvTerm *t = &nvx_t[hit];
        nvx_focus = hit; nvt_set_focus(-1);
        int col, row; nvx_cell_at(t, x, y, &col, &row);
        nvx_drag = hit;
        if (t->mouse_mode && !shift) { t->drag_clicks = -1; nvx_mouse_report(t, 0, col, row, 1, 0); return; }
        t->drag_clicks = clicks;
        long line = nvx_abs_of_row(t, row);
        t->anchor_line = line; t->anchor_col = col;
        if (clicks >= 3) { t->sel.on = 1; long l0 = line, l1 = line; while (l0 > 0 && nvx_line_wrapped(t, l0 - 1)) l0--; while (l1 < nvx_total_lines(t) - 1 && nvx_line_wrapped(t, l1)) l1++; t->sel.a_line = l0; t->sel.a_col = 0; t->sel.b_line = l1; t->sel.b_col = t->cols - 1; }
        else if (clicks == 2) nvx_sel_word(t, line, col);
        else t->sel.on = 0;
        return;
    }
    if (nvx_drag < 0) return;
    NvTerm *t = nvx_get(nvx_drag);
    if (!t) { nvx_drag = -1; return; }
    int col, row; nvx_cell_at(t, x, y, &col, &row);
    if (phase == 1) {
        if (t->drag_clicks == -1) { if (t->mouse_mode >= 1002) nvx_mouse_report(t, 0, col, row, 1, 1); return; }
        if (t->drag_clicks >= 2) return;
        if (y < t->cy0 && !t->alt && t->vofs < t->sb_n) t->vofs++;                 /* the mouse is above the grid: the text scrolls with it */
        if (y > t->cy0 + t->rows * t->cellh && t->vofs > 0) t->vofs--;
        long line = nvx_abs_of_row(t, row);
        if (line != t->anchor_line || col != t->anchor_col || t->sel.on) {
            t->sel.on = 1; t->sel.a_line = t->anchor_line; t->sel.a_col = t->anchor_col; t->sel.b_line = line; t->sel.b_col = col;
        }
        return;
    }
    if (t->drag_clicks == -1) nvx_mouse_report(t, 0, col, row, 0, 0);
    nvx_drag = -1;
}

void nvterm_scroll(double x, double y, double dx, double dy) {
    (void)dx;
    int hit = nvterm_hit(x, y);
    if (hit < 0) return;
    NvTerm *t = &nvx_t[hit];
    static double acc;
    acc += dy / t->cellh;
    int lines = (int)acc; acc -= lines;
    if (lines == 0 && dy != 0) lines = dy > 0 ? 1 : -1;
    if (lines == 0) return;
    int col, row; nvx_cell_at(t, x, y, &col, &row);
    int n = lines < 0 ? -lines : lines;
    if (t->mouse_mode) { for (int i = 0; i < n; i++) nvx_mouse_report(t, lines > 0 ? 64 : 65, col, row, 1, 0); return; }
    if (t->alt) { if (!t->alt_scroll) return; for (int i = 0; i < n; i++) nvx_send(t, t->appcur ? (lines > 0 ? "\x1bOA" : "\x1bOB") : (lines > 0 ? "\x1b[A" : "\x1b[B"), 3); return; }
    t->vofs += lines;
    if (t->vofs < 0) t->vofs = 0; if (t->vofs > t->sb_n) t->vofs = t->sb_n;
}

/* ================= 5: the calls of the program ================= */
static NvBtn *nvx_btn(long id) { return (id >= 0 && id < nvb_n) ? &nvb_btns[id] : NULL; }

/* before Terminal(..) words: which 0 command (run), 1 shell, 2 folder, 3 id */
long nv_term_cfg_str(long id, long which, const char *s) {
    NvBtn *b = nvx_btn(id);
    if (!b) return id;
    char **d = which == 0 ? &b->tm.cmd : which == 1 ? &b->tm.shell : which == 2 ? &b->tm.folder : &b->tm_id;
    free(*d); *d = s ? strdup(s) : NULL;
    return id;
}
/* which: 0 login 1 scrollback 2 cursor style 3 blink 4 read only 5 focus 6 rows 7 cols 8 keep open 9 font size (x100) 10 padding (x100) */
long nv_term_cfg_num(long id, long which, long a) {
    NvBtn *b = nvx_btn(id);
    if (!b) return id;
    switch (which) {
    case 0: b->tm.login = (int)a; break;
    case 1: b->tm.scrollback = a; break;
    case 2: b->tm.cursor = (int)a; break;
    case 3: b->tm.blink = (int)a; break;
    case 4: b->tm.read_only = (int)a; break;
    case 5: b->tm.focus_req = (int)a; break;
    case 6: b->tm.rows = (int)a; break;
    case 7: b->tm.cols = (int)a; break;
    case 8: b->tm.keep_open = (int)a; break;
    case 9: b->tm.fs = a / 100.0; break;
    case 10: b->tm.pad = a / 100.0; break;
    }
    return id;
}
/* the end of Terminal(..): the slot of this terminal (made at its first frame) */
long nv_term_cfg(long id) {
    NvBtn *b = nvx_btn(id);
    if (!b || b->kind != 4) return -1;
    if (b->tm_slot < 0) {
        b->tm_slot = nvterm_new_slot(b->tm_id);
        if (b->tm_slot == -2) { fflush(stdout); fprintf(stderr, "nivui: two Terminal(..) have the same id in one frame - an id names one terminal\n"); exit(1); }
        if (b->tm_slot < 0) { fflush(stdout); fprintf(stderr, "nivui: too many terminals (%d)\n", NVTERM_MAX); exit(1); }
    }
    NvTermCfg c = b->tm;
    if (c.fs <= 0) c.fs = (b->ntxt > 0 && b->txt[0].size >= 0) ? b->txt[0].size / 100.0 : 13.0;
    if (c.pad < 0) c.pad = 4.0;
    nvterm_cfg(b->tm_slot, &c);
    return b->tm_slot;
}
long nvterm_info(int slot, int what) {
    NvTerm *t = nvx_get(slot);
    if (!t) return 0;
    switch (what) {
    case 0: return t->changed;
    case 1: return t->exited_ev;
    case 2: return nvx_focus == slot;
    case 3: return t->started && !t->ended;
    case 4: return t->ended ? t->exit_code : -1;
    case 5: return t->cols;
    case 6: return t->rows;
    case 7: return t->sel.on;
    case 8: return t->vofs;
    case 9: return t->bell;
    case 10: { NvPtyRec *p = nvpty_get(t->pty); return p ? (long)p->pid : -1; }
    }
    return 0;
}
long nv_term_info(long id, long what) { NvBtn *b = nvx_btn(id); return b ? nvterm_info(b->tm_slot, (int)what) : 0; }
const char *nvterm_title(int slot) { NvTerm *t = nvx_get(slot); return nvx_out_set(t ? t->title : "", t ? strlen(t->title) : 0); }
const char *nv_term_title(long id) { NvBtn *b = nvx_btn(id); return nvterm_title(b ? b->tm_slot : -1); }

long nvterm_do(const char *id, int what, const char *s) {
    int slot = nvterm_find(id ? id : "");
    NvTerm *t = nvx_get(slot);
    if (!t) return 0;
    switch (what) {
    case 1: if (!s || !*s || t->ended) return 0; nvx_user_input(t); { int was = t->cfg.read_only; t->cfg.read_only = 0; nvx_send(t, s, strlen(s)); t->cfg.read_only = was; } return 1;
    case 2: {                                               /* clear: the screen, the scroll back, and the program is told (Ctrl+L) */
        nvx_erase(t, 0, 0, t->rows - 1, t->cols - 1);
        for (long i = 0; i < t->sb_n; i++) free(nvx_sb_at(t, i)->c);
        t->sb_n = 0; t->sb_head = 0; t->vofs = 0; t->sel.on = 0; t->cx = t->cy = 0; t->wrap_pending = 0;
        if (t->pty >= 0 && !t->ended && !t->alt) nvpty_write(t->pty, "\x0c", 1);
        return 1; }
    case 3: return t->pty >= 0 && !t->ended && nvpty_kill(t->pty, SIGTERM);
    case 11: return t->pty >= 0 && !t->ended && nvpty_kill(t->pty, SIGKILL);
    case 4: nvx_focus = slot; nvt_set_focus(-1); return 1;
    case 12: if (nvx_focus == slot) nvx_focus = -1; return 1;
    case 5: {                                               /* restart: the same program again, an empty screen */
        if (t->pty >= 0) { nvpty_close(t->pty); t->pty = -1; }
        t->ended = 0; t->end_noted = 0; t->failed = 0; t->exit_code = 0; t->exited_ev = 0;
        nvx_alt(t, 0, 0, 0);
        nvx_reset(t); t->pfg = t->pbg = 0; t->pattr = 0;
        nvx_erase(t, 0, 0, t->rows - 1, t->cols - 1);
        for (long i = 0; i < t->sb_n; i++) free(nvx_sb_at(t, i)->c);
        t->sb_n = 0; t->sb_head = 0; t->vofs = 0; t->sel.on = 0; t->title[0] = 0;
        nvx_spawn(t);
        return 1; }
    case 6: t->vofs = 0; return 1;
    case 7: { int was = nvx_focus; nvx_focus = slot; int r = nvterm_paste(); nvx_focus = was; return r; }
    case 8: if (!t->sel.on) return 0; nvx_copy_sel(t); return 1;
    case 9: t->sel.on = 1; t->sel.a_line = 0; t->sel.a_col = 0; t->sel.b_line = nvx_total_lines(t) - 1; t->sel.b_col = t->cols - 1; return 1;
    case 10: {
        if (t->pty >= 0) nvpty_close(t->pty);
        for (long i = 0; i < t->sb_n; i++) free(nvx_sb_at(t, i)->c);
        free(t->sb); free(t->scr[0]); free(t->scr[1]); free(t->tabs);
        free(t->cfg.cmd); free(t->cfg.shell); free(t->cfg.folder);
        if (nvx_focus == slot) nvx_focus = -1;
        memset(t, 0, sizeof *t);
        return 1; }
    }
    return 0;
}
long nv_term_do(const char *id, long what, const char *s) { return nvterm_do(id, (int)what, s); }

const char *nvterm_text(const char *id, int what) {
    int slot = nvterm_find(id ? id : "");
    NvTerm *t = nvx_get(slot);
    if (!t || !t->scr[0]) return nvx_out_set("", 0);
    size_t n = 0; char *s = NULL;
    if (what == 0) { long base = t->alt ? 0 : t->sb_n; s = nvx_range_text(t, base, 0, base + t->rows - 1, t->cols - 1, &n); }
    else if (what == 1) s = nvx_sel_text(t, &n);
    else if (what == 2) s = nvx_range_text(t, 0, 0, nvx_total_lines(t) - 1, t->cols - 1, &n);
    else if (what == 3) return nvx_out_set(t->title, strlen(t->title));
    else if (what == 4) { long l = (t->alt ? 0 : t->sb_n) + t->cy; s = nvx_range_text(t, l, 0, l, t->cols - 1, &n); }
    else if (what == 5) { const char *c = (t->cfg.cmd && *t->cfg.cmd) ? t->cfg.cmd : (t->cfg.shell && *t->cfg.shell) ? t->cfg.shell : getenv("SHELL"); return nvx_out_set(c ? c : "/bin/sh", strlen(c ? c : "/bin/sh")); }
    if (!s) return nvx_out_set("", 0);
    /* the screen text keeps its blank rows at the end out */
    while (n > 0 && s[n - 1] == '\n') n--;
    const char *r = nvx_out_set(s, n);
    free(s);
    return r;
}
const char *nv_term_text(const char *id, long what) { return nvterm_text(id, (int)what); }

/* ================= 6: reading for the drawing part ================= */
int nvterm_view(int slot, NvTermView *v) {
    NvTerm *t = nvx_get(slot);
    if (!t || t->seen != nvx_frame_no || !t->scr[0] || !t->geom) return 0;
    memset(v, 0, sizeof *v);
    v->bx = t->bx; v->by = t->by; v->bw = t->bw; v->bh = t->bh;
    v->cx = t->cx0; v->cy = t->cy0; v->cw = t->cols * t->cellw; v->ch = t->rows * t->cellh;
    v->fs = t->cfg.fs > 0 ? t->cfg.fs : 13.0; v->cellw = t->cellw; v->cellh = t->cellh;
    v->cols = t->cols; v->rows = t->rows;
    v->focused = nvx_focus == slot; v->running = t->started && !t->ended;
    v->curx = t->cx; v->cury = t->cy + (int)t->vofs;
    if (v->cury >= t->rows) v->cury = -1;
    v->cur_visible = t->cur_visible && !t->ended;
    v->cur_style = t->app_cursor_style >= 0 ? t->app_cursor_style : t->cfg.cursor;
    v->cur_blink = t->cfg.blink != 0;
    v->vofs = (int)t->vofs; v->sb_n = (int)t->sb_n; v->alt = t->alt; v->has_sel = t->sel.on;
    return 1;
}
const NvCell *nvterm_cell(int slot, int row, int col) {
    NvTerm *t = nvx_get(slot);
    if (!t || !t->scr[0] || row < 0 || row >= t->rows) return &nvx_none;
    return nvx_cell_abs(t, nvx_abs_of_row(t, row), col);
}
int nvterm_selected(int slot, int row, int col) {
    NvTerm *t = nvx_get(slot);
    if (!t || !t->sel.on) return 0;
    long l0, l1; int c0, c1;
    nvx_sel_order(t, &l0, &c0, &l1, &c1);
    long l = nvx_abs_of_row(t, row);
    if (l < l0 || l > l1) return 0;
    if (l == l0 && col < c0) return 0;
    if (l == l1 && col > c1) return 0;
    return 1;
}
static const unsigned char nvx_ansi_dark[16][3] = {
    {0x1e,0x1e,0x1e},{0xcd,0x31,0x31},{0x0d,0xbc,0x79},{0xe5,0xe5,0x10},{0x24,0x72,0xc8},{0xbc,0x3f,0xbc},{0x11,0xa8,0xcd},{0xe5,0xe5,0xe5},
    {0x66,0x66,0x66},{0xf1,0x4c,0x4c},{0x23,0xd1,0x8b},{0xf5,0xf5,0x43},{0x3b,0x8e,0xea},{0xd6,0x70,0xd6},{0x29,0xb8,0xdb},{0xff,0xff,0xff} };
static const unsigned char nvx_ansi_light[16][3] = {
    {0x00,0x00,0x00},{0xcd,0x31,0x31},{0x00,0xbc,0x00},{0x94,0x98,0x00},{0x04,0x51,0xa5},{0xbc,0x05,0xbc},{0x05,0x98,0xbc},{0x55,0x55,0x55},
    {0x66,0x66,0x66},{0xcd,0x31,0x31},{0x14,0xce,0x14},{0xb5,0xba,0x00},{0x04,0x51,0xa5},{0xbc,0x05,0xbc},{0x05,0x98,0xbc},{0xa5,0xa5,0xa5} };
void nvterm_rgb(uint32_t spec, int is_fg, int dark, unsigned char rgb[3]) {
    uint32_t kind = spec >> 24;
    if (kind == 1) { rgb[0] = (spec >> 16) & 255; rgb[1] = (spec >> 8) & 255; rgb[2] = spec & 255; return; }
    if (kind == 2) {
        int n = (int)(spec & 255);
        if (n < 16) { const unsigned char *c = dark ? nvx_ansi_dark[n] : nvx_ansi_light[n]; rgb[0] = c[0]; rgb[1] = c[1]; rgb[2] = c[2]; return; }
        if (n < 232) { int k = n - 16; static const int lv[6] = { 0, 95, 135, 175, 215, 255 }; rgb[0] = (unsigned char)lv[k / 36]; rgb[1] = (unsigned char)lv[(k / 6) % 6]; rgb[2] = (unsigned char)lv[k % 6]; return; }
        int g = 8 + (n - 232) * 10; rgb[0] = rgb[1] = rgb[2] = (unsigned char)g; return;
    }
    if (is_fg) { if (dark) { rgb[0] = rgb[1] = rgb[2] = 255; } else { rgb[0] = 0x12; rgb[1] = 0x12; rgb[2] = 0x13; } }
    else { if (dark) { rgb[0] = rgb[1] = rgb[2] = 0x1c; } else { rgb[0] = rgb[1] = rgb[2] = 255; } }
}

/* ================= 7: the dump ================= */
static void nvx_attr_names(char *o, size_t cap, uint16_t a) {
    o[0] = 0;
    if (a & NVA_BOLD) strncat(o, " bold", cap - strlen(o) - 1);
    if (a & NVA_DIM) strncat(o, " dim", cap - strlen(o) - 1);
    if (a & NVA_ITALIC) strncat(o, " italic", cap - strlen(o) - 1);
    if (a & NVA_UNDER) strncat(o, " underline", cap - strlen(o) - 1);
    if (a & NVA_BLINK) strncat(o, " blink", cap - strlen(o) - 1);
    if (a & NVA_INV) strncat(o, " reverse", cap - strlen(o) - 1);
    if (a & NVA_HIDDEN) strncat(o, " hidden", cap - strlen(o) - 1);
    if (a & NVA_STRIKE) strncat(o, " strike", cap - strlen(o) - 1);
}
static void nvx_col_name(char *o, size_t cap, uint32_t c) {
    uint32_t k = c >> 24;
    if (k == 0) snprintf(o, cap, "default");
    else if (k == 1) snprintf(o, cap, "#%06X", c & 0xFFFFFF);
    else snprintf(o, cap, "%u", c & 255);
}

/* a test run waits until the output of the programs has settled (no new bytes for a while), a program that ends is waited for.  NV_WIN_TERM_WAIT = the most milliseconds (default 4000) */
static void nvx_settle(void) {
    const char *e = getenv("NV_WIN_TERM_WAIT");
    double max = (e ? atof(e) : 4000.0) / 1000.0;
    double t0 = nvx_now(), last = t0;
    for (;;) {
        int any = 0, running = 0;
        for (int i = 0; i < NVTERM_MAX; i++) if (nvx_t[i].used && !nvx_t[i].test && nvx_t[i].pty >= 0) {
            NvTerm *t = &nvx_t[i];
            int was = t->changed; t->changed = 0;
            nvx_pump_one(t);
            if (t->changed) any = 1;
            t->changed = was || t->changed;
            if (t->cfg.cmd && *t->cfg.cmd && !t->end_noted) running = 1;
        }
        double now = nvx_now();
        if (any) last = now;
        if (now - t0 > max) break;
        if (!running && now - last > 0.35) break;
        usleep(10000);
    }
}

void nvterm_dump(FILE *o, int slot, int boxno) {
    NvTerm *t = nvx_get(slot);
    if (!t) { fprintf(o, "  (no terminal)\n"); return; }
    if (!t->scr[0]) { fprintf(o, "  not started: the box has no size yet\n"); return; }
    const char *cmd = (t->cfg.cmd && *t->cfg.cmd) ? t->cfg.cmd : NULL;
    fprintf(o, "  id: %s%s\n", t->id, t->auto_id ? " (by place)" : "");
    if (cmd) fprintf(o, "  run: %s\n", cmd); else fprintf(o, "  shell: %s\n", (t->cfg.shell && *t->cfg.shell) ? t->cfg.shell : "your shell ($SHELL)");
    if (t->cfg.folder && *t->cfg.folder) fprintf(o, "  folder: %s\n", t->cfg.folder);
    fprintf(o, "  grid: %d columns x %d rows (cell %gx%g, font size %g)\n", t->cols, t->rows, t->cellw, t->cellh, t->cfg.fs > 0 ? t->cfg.fs : 13.0);
    fprintf(o, "  state: %s", t->failed ? "could not start" : t->ended ? "ended" : "running");
    if (t->ended) fprintf(o, " (exit code %d)", t->exit_code);
    fprintf(o, ", %s keyboard, %s screen, scroll back %ld lines (kept at most %ld)\n", nvx_focus == slot ? "has the" : "no", t->alt ? "alternate" : "main", t->sb_n, t->sb_max);
    const char *cs[] = { "block", "bar", "underline" };
    int cstyle = t->app_cursor_style >= 0 ? t->app_cursor_style : t->cfg.cursor;
    fprintf(o, "  cursor: column %d row %d, %s, %s%s\n", t->cx + 1, t->cy + 1, cs[cstyle < 0 || cstyle > 2 ? 0 : cstyle], t->cur_visible ? "visible" : "hidden", t->cfg.blink == 0 ? ", no blink" : "");
    if (t->title[0]) fprintf(o, "  title: %s\n", t->title);
    fprintf(o, "  modes:%s%s%s%s%s%s\n", t->appcur ? " app-cursor-keys" : "", t->bracketed ? " bracketed-paste" : "", t->mouse_mode ? " mouse-report" : "", t->autowrap ? "" : " no-wrap", t->origin ? " origin" : "", (t->top != 0 || t->bot != t->rows - 1) ? " scroll-region" : "");
    if (t->cfg.read_only) fprintf(o, "  read only: keys are not sent\n");
    if (t->sel.on) { size_t n; char *s = nvx_sel_text(t, &n); fprintf(o, "  selection: \"%s\"\n", s); free(s); }
    int last = -1;
    for (int r = 0; r < t->rows; r++) { for (int c = 0; c < t->cols; c++) { const NvCell *x = nvx_cell_abs(t, nvx_abs_of_row(t, r), c); if ((x->cp && x->cp != ' ') ) { last = r; break; } } }
    fprintf(o, "  screen:%s\n", last < 0 ? " (empty)" : "");
    for (int r = 0; r <= last; r++) {
        size_t n; long l = nvx_abs_of_row(t, r);
        char *s = nvx_range_text(t, l, 0, l, t->cols - 1, &n);
        fprintf(o, "  |%s\n", s);
        free(s);
    }
    if (last >= 0 && last < t->rows - 1) fprintf(o, "  (%d empty rows below)\n", t->rows - 1 - last);
    int printed = 0;
    for (int r = 0; r <= last; r++) {                       /* the runs that are not plain: colour, bold, reverse ... */
        int c = 0;
        while (c < t->cols) {
            const NvCell *x = nvx_cell_abs(t, nvx_abs_of_row(t, r), c);
            if (x->cp == 0 || x->cp == ' ' ? (x->bg == 0 && !(x->attr & NVA_INV)) : 0) { c++; continue; }
            int plain = x->fg == 0 && x->bg == 0 && (x->attr & 0xFF) == 0;
            if (plain) { c++; continue; }
            int e = c + 1;
            while (e < t->cols) { const NvCell *y = nvx_cell_abs(t, nvx_abs_of_row(t, r), e); if (y->fg != x->fg || y->bg != x->bg || (y->attr & 0xFF) != (x->attr & 0xFF)) break; e++; }
            char f[24], b[24], a[96]; nvx_col_name(f, sizeof f, x->fg); nvx_col_name(b, sizeof b, x->bg); nvx_attr_names(a, sizeof a, x->attr);
            if (!printed) { fprintf(o, "  styles:\n"); printed = 1; }
            fprintf(o, "  row %d columns %d-%d: fg %s bg %s%s\n", r + 1, c + 1, e, f, b, a);
            c = e;
        }
    }
    (void)boxno;
}

/* what nvbtn.c calls for the dump */
void nvterm_dump_prepare(void) { nvx_settle(); }

/* ================= tests ================= */
int nvterm_test_new(int cols, int rows) {
    for (int i = 0; i < NVTERM_MAX; i++) if (!nvx_t[i].used) {
        NvTerm *t = &nvx_t[i];
        memset(t, 0, sizeof *t);
        t->used = 1; t->test = 1; t->pty = -1; t->seen = nvx_frame_no; t->geom = 1; t->bw = 800; t->bh = 600;
        snprintf(t->id, sizeof t->id, "test%d", i);
        t->cfg.login = -1; t->cfg.scrollback = -1; t->cfg.blink = -1; t->cfg.keep_open = 1;
        nvx_cell_metrics(t, 13.0);
        nvx_new_screen(t, cols, rows);
        return i;
    }
    return -1;
}
void nvterm_test_feed(int slot, const char *bytes, int n) { NvTerm *t = nvx_get(slot); if (t) nvx_feed(t, bytes, n); }
int nvterm_test_reply(int slot, char *out, int cap) {
    NvTerm *t = nvx_get(slot); if (!t) return 0;
    int n = t->replyn < cap - 1 ? t->replyn : cap - 1;
    memcpy(out, t->reply, (size_t)n); out[n] = 0; t->replyn = 0; return n;
}
void nvterm_test_resize(int slot, int cols, int rows) { NvTerm *t = nvx_get(slot); if (t) nvx_resize(t, cols, rows); }
