/* nvtext.c - the editing engine of  TextBox(..)  (B7).  See nvtext.h.  Plain C (libc only): the same on a Mac, on Linux and in the NV_WIN_DUMP test run.
   The text is utf-8; caret / anchor are byte offsets that always sit on a letter's start.  Rows (the lines as they are drawn, wrapped or not) are worked out
   again when the text, the width or the font changes.  Keys come as words ("shift+left", "cmd+a", "alt+backspace" ..), so the Mac part and the test script
   (NV_WIN_TEXT) feed exactly the same calls.                                                                                                        */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include "nvtext.h"

double (*nvt_measure_hook)(const char *s, size_t n, double fs, int mono) = NULL;
void        (*nvt_clip_set_hook)(const char *s) = NULL;
const char *(*nvt_clip_get_hook)(void) = NULL;

#define NVT_UNDO 200
typedef struct { size_t s, e; } NvRow;
typedef struct { char *t; size_t caret, anchor; } NvSnap;
typedef struct { size_t s, e; int kind, rgb; } NvSpan;

typedef struct NvTb {
    int    used;
    char  *text; size_t len, cap;
    size_t caret, anchor;
    double want_x; int want_ok;                     /* the x the caret keeps while it goes up / down */
    NvSnap undo[NVT_UNDO]; int nundo;
    NvSnap redo[NVT_UNDO]; int nredo;
    int    last_edit;                               /* 1 typing, 2 backspace, 3 delete: the same kind in a row is one undo step; 0 = the next edit is a new step */
    NvTbCfg cfg; char *hint;
    double bx, by, bw, bh;                          /* the box (set by nvt_geom) */
    double sx, sy;                                  /* scroll */
    NvRow *rows; int nrows, rcap; int rows_ok;      /* the visual rows */
    double r_cw; int r_nl; double r_fs; int r_wrap; /* what the rows were made for */
    int    pending, ev_enter, seen_changed, seen_entered;
    int    drag, click_mode; size_t drag_lo, drag_hi;
    int    made;                                    /* the focus request of the program was already used */
    /* B11 */
    int    reveal;                                  /* a secret field shown (the eye) */
    unsigned ver;                                   /* counts the changes of the text (find / colours work again when it moves) */
    char  *fq, *fr;                                 /* the find text and the replace text */
    int    f_open, f_row, f_in, f_field, f_case, f_word, f_prog, f_init;   /* bar open, replace row open, the bar has the keys, which field (0 find, 1 replace), case, whole word, the program gave a find text */
    char  *r_prog_txt;                              /* the replace text the program wrote last */
    char  *f_prog_txt;                              /* the find text the program wrote last (a new one replaces what the person typed) */
    size_t *mS, *mE; int nm, mcap, m_ok; unsigned m_ver; char *m_q; int m_case, m_word;
    NvSpan *tok; int ntok, tcap, tok_ok; unsigned tok_ver; int tok_syn;      /* colours by the kind of the token (built-in languages) */
    NvSpan *usp; int nusp, ucap; char *usp_src;                              /* colours the program gave */
    int    mk; size_t mk_s, mk_e;                   /* marked text (an input method is composing): the bytes mk_s .. mk_e of the text */
} NvTb;

static NvTb  T[NVT_MAX];
static int   nslot_frame, nslots_prev;
static int   fslot[NVT_MAX];             /* frame order -> slot (index in T) */
static char  infr[NVT_MAX];              /* the slot is used by a box of this frame */
static char *tname[NVT_MAX];             /* id "name" of a box (NULL = known by its place among the boxes without an id) */
static int   tord[NVT_MAX], un_count;
static int   focus_slot = -1;
static char *clip_own;
static int  (*keep_hook)(double x, double y);

/* ---------------------------------------------------------------- utf-8 and measuring */
static int u8len(unsigned char c) { return c < 0x80 ? 1 : c >= 0xF0 ? 4 : c >= 0xE0 ? 3 : c >= 0xC0 ? 2 : 1; }
static size_t u8prev(const char *s, size_t i) { if (i == 0) return 0; i--; while (i > 0 && ((unsigned char)s[i] & 0xC0) == 0x80) i--; return i; }
static size_t u8next(const char *s, size_t len, size_t i) { if (i >= len) return len; size_t n = i + (size_t)u8len((unsigned char)s[i]); return n > len ? len : n; }
static long u8cp(const char *s, size_t len, size_t i) {
    unsigned char c = (unsigned char)s[i]; int l = u8len(c);
    if (l == 1 || i + (size_t)l > len) return c;
    long v = l == 2 ? (c & 0x1F) : l == 3 ? (c & 0x0F) : (c & 0x07);
    for (int k = 1; k < l; k++) v = (v << 6) | ((unsigned char)s[i + k] & 0x3F);
    return v;
}
static size_t u8count(const char *s, size_t n) { size_t k = 0; for (size_t i = 0; i < n; i++) if (((unsigned char)s[i] & 0xC0) != 0x80) k++; return k; }

/* ---- B11: what a person sees as ONE letter (a cluster): a base letter with its marks (accents, Hindi matras / nukta / chandrabindu), a virama joining two consonants (क्ष),
   a zero-width joiner chain (emoji families), a skin tone, a flag (two regional indicators).  The caret, the arrows, Delete, the mouse and the wrapping move by clusters. */
static int is_indic_mark(long c) {                           /* the dependent signs of the Indian scripts (matras, virama, nukta, anusvara ..) */
    if (c < 0x900 || c > 0xDFF) return 0;
    long o = c & 0x7F;
    if (o <= 3) return 1;
    if (o >= 0x3A && o <= 0x3C) return 1;
    if (o >= 0x3E && o <= 0x4D) return 1;
    if (c >= 0x900 && c <= 0x97F && (o == 0x4E || o == 0x4F)) return 1;
    if (o >= 0x51 && o <= 0x57) return 1;
    if (o == 0x62 || o == 0x63) return 1;
    return 0;
}
static int is_virama(long c) { if (c < 0x900 || c > 0xDFF) return 0; long o = c & 0x7F; return o == 0x4D || (c >= 0xD80 && o == 0x4A); }
static int is_indic_consonant(long c) { if (c < 0x900 || c > 0xDFF) return 0; long o = c & 0x7F; return (o >= 0x15 && o <= 0x39) || (o >= 0x58 && o <= 0x5F); }
static int is_extend(long c) {
    if (c < 0x300) return 0;
    if (c <= 0x36F) return 1;
    if (c >= 0x483 && c <= 0x489) return 1;
    if ((c >= 0x591 && c <= 0x5BD) || c == 0x5BF || c == 0x5C1 || c == 0x5C2 || c == 0x5C4 || c == 0x5C5 || c == 0x5C7) return 1;
    if ((c >= 0x610 && c <= 0x61A) || (c >= 0x64B && c <= 0x65F) || c == 0x670 || (c >= 0x6D6 && c <= 0x6DC) || (c >= 0x6DF && c <= 0x6E4) || c == 0x6E7 || c == 0x6E8 || (c >= 0x6EA && c <= 0x6ED)) return 1;
    if (is_indic_mark(c)) return 1;
    if (c == 0xE31 || (c >= 0xE34 && c <= 0xE3A) || (c >= 0xE47 && c <= 0xE4E)) return 1;
    if (c == 0xEB1 || (c >= 0xEB4 && c <= 0xEBC) || (c >= 0xEC8 && c <= 0xECD)) return 1;
    if ((c >= 0x102D && c <= 0x1030) || (c >= 0x1032 && c <= 0x103E)) return 1;
    if (c >= 0x1160 && c <= 0x11FF) return 1;
    if ((c >= 0x1AB0 && c <= 0x1AFF) || (c >= 0x1DC0 && c <= 0x1DFF)) return 1;
    if (c == 0x200C || c == 0x200D) return 1;
    if (c >= 0x20D0 && c <= 0x20FF) return 1;
    if ((c >= 0x302A && c <= 0x302F) || c == 0x3099 || c == 0x309A) return 1;
    if ((c >= 0xFE00 && c <= 0xFE0F) || (c >= 0xFE20 && c <= 0xFE2F)) return 1;
    if (c >= 0x1F3FB && c <= 0x1F3FF) return 1;
    if ((c >= 0xE0020 && c <= 0xE007F) || (c >= 0xE0100 && c <= 0xE01EF)) return 1;
    return 0;
}
static int is_ri(long c) { return c >= 0x1F1E6 && c <= 0x1F1FF; }
static size_t cl_next(const char *s, size_t len, size_t i) {
    if (i >= len) return len;
    long first = u8cp(s, len, i);
    size_t j = u8next(s, len, i);
    long prev = first; int ri = is_ri(first) ? 1 : 0;
    while (j < len) {
        long c = u8cp(s, len, j);
        int join = 0;
        if (is_extend(c)) join = 1;
        else if (prev == 0x200D) join = 1;                                   /* a joiner holds the next letter (emoji families, क्‍ष) */
        else if (is_virama(prev) && is_indic_consonant(c)) join = 1;        /* क + ् + ष = one conjunct */
        else if (ri == 1 && is_ri(c)) { join = 1; ri = 2; }
        if (!join) break;
        prev = c; j = u8next(s, len, j);
    }
    return j;
}
static size_t cl_prev(const char *s, size_t len, size_t i) {
    if (i == 0) return 0;
    if (i > len) i = len;
    size_t a = i; int back = 0;
    while (a > 0 && back < 40) { a = u8prev(s, a); back++; if (s[a] == '\n') { a++; break; } }
    size_t last = a;
    while (a < i) { size_t n = cl_next(s, len, a); if (n >= i) { last = a; break; } last = n; a = n; if (a >= i) { last = a; break; } }
    if (last >= i) last = u8prev(s, i);
    return last;
}
/* Backspace: one cluster, but a dependent sign of an Indian script (a matra, the nukta ..) goes alone, so a wrong matra can be mended without retyping the letter */
static size_t bs_start(const char *s, size_t len, size_t i) {
    size_t c = cl_prev(s, len, i), p = u8prev(s, i);
    if (p > c && is_indic_mark(u8cp(s, len, p))) return p;
    return c;
}
static size_t ncl(const char *s, size_t n) { size_t k = 0, i = 0; while (i < n) { i = cl_next(s, n, i); k++; } return k; }

static double nvt_fs(const NvTb *t) { return t->cfg.fs > 0 ? t->cfg.fs : 13.0; }
static int    masked(const NvTb *t) { return t->cfg.password && !t->reveal; }
static double nvt_lh(const NvTb *t) { return nvt_fs(t) * 1.3; }
static int    nvt_multi(const NvTb *t) { return t->cfg.lines != 1; }
static int    nvt_wrap_on(const NvTb *t) { return nvt_multi(t) && (t->cfg.wrap >= 0 ? t->cfg.wrap : !t->cfg.linenos); }

/* the width of text[0..n) in this box's font; a password is shown as dots */
static double M(const NvTb *t, const char *s, size_t n) {
    double fs = nvt_fs(t);
    if (masked(t)) return (double)ncl(s, n) * fs * 0.6;
    if (nvt_measure_hook) return nvt_measure_hook(s, n, fs, t->cfg.mono);
    double w = 0;
    for (size_t i = 0; i < n; i += (size_t)u8len((unsigned char)s[i])) {
        long cp = u8cp(s, n, i);
        if (is_extend(cp)) continue;                          /* a mark sits on its letter: no width of its own */
        w += t->cfg.mono ? fs * 0.6 : (cp >= 0x2E80 ? fs * 1.0 : fs * 0.55);
    }
    return w;
}
/* a quick width of one letter for working out the wrap (the real caret / mouse work uses M on the row) */
static double cwq(const NvTb *t, const char *s, size_t len, size_t i, size_t nx) {      /* nx = the end of the cluster that starts at i */
    double fs = nvt_fs(t);
    if (masked(t) || t->cfg.mono) return fs * 0.6;
    long cp = u8cp(s, len, i);
    if (!nvt_measure_hook) return cp >= 0x2E80 ? fs * 1.0 : fs * 0.55;
    static double cache[128]; static double cfs = -1;
    if (cfs != fs) { for (int k = 0; k < 128; k++) cache[k] = -1; cfs = fs; }
    if (cp < 128 && nx == i + 1) { if (cache[cp] < 0) { char c = (char)cp; cache[cp] = nvt_measure_hook(&c, 1, fs, 0); } return cache[cp]; }
    return nvt_measure_hook(s + i, nx - i, fs, 0);
}

/* ---------------------------------------------------------------- the rows */
static int nlines_of(const NvTb *t) { int n = 1; for (size_t i = 0; i < t->len; i++) if (t->text[i] == '\n') n++; return n; }
static double gutter_of(const NvTb *t) {
    if (!t->cfg.linenos) return 0;
    int n = nlines_of(t), d = 1;
    while (n >= 10) { n /= 10; d++; }
    return d * nvt_fs(t) * 0.6 + 16.0;
}
/* B11: the magnifier of a search field (left), the clear x / the eye (right), the find bar (top) take room from the text */
#define FB_ROW 26.0
static double left_in(const NvTb *t) { return t->cfg.search ? 22.0 : 0.0; }
static double right_in(const NvTb *t) { return t->cfg.search ? 22.0 : (t->cfg.eye ? 24.0 : 0.0); }
static double top_in(const NvTb *t) { return t->f_open && nvt_multi(t) ? (t->f_row ? 2 * FB_ROW + 10 : FB_ROW + 10) : 0.0; }
static double room_w(const NvTb *t) { double w = t->bw - 2 * t->cfg.pad - gutter_of(t) - left_in(t) - right_in(t); return w < 1 ? 1 : w; }
static double room_h(const NvTb *t) { double h = t->bh - 2 * t->cfg.pad - top_in(t); return h < 1 ? 1 : h; }
static void row_add(NvTb *t, size_t s, size_t e) {
    if (t->nrows >= t->rcap) { t->rcap = t->rcap ? t->rcap * 2 : 64; t->rows = (NvRow *)realloc(t->rows, (size_t)t->rcap * sizeof(NvRow)); }
    t->rows[t->nrows].s = s; t->rows[t->nrows].e = e; t->nrows++;
}
static void rows_build(NvTb *t) {
    double cw = room_w(t); int wrap = nvt_wrap_on(t), nl = nlines_of(t);
    if (t->rows_ok && t->r_cw == cw && t->r_nl == nl && t->r_fs == nvt_fs(t) && t->r_wrap == wrap) return;
    t->nrows = 0;
    size_t ls = 0;
    for (;;) {
        size_t le = ls; while (le < t->len && t->text[le] != '\n') le++;
        if (!wrap) row_add(t, ls, le);
        else {
            size_t st = ls;
            for (;;) {
                if (st >= le) { row_add(t, st, st); break; }
                double acc = 0; size_t i = st, brk = 0;
                while (i < le) {
                    size_t nx = cl_next(t->text, t->len, i);
                    double w = cwq(t, t->text, t->len, i, nx);
                    if (acc + w > cw && i > st) break;
                    acc += w;
                    int space = t->text[i] == ' ';
                    i = nx;
                    if (space) brk = i;
                }
                if (i >= le) { row_add(t, st, le); break; }
                size_t end = brk > st ? brk : i;
                row_add(t, st, end); st = end;
            }
        }
        if (le >= t->len) break;
        ls = le + 1;
    }
    t->r_cw = cw; t->r_nl = nl; t->r_fs = nvt_fs(t); t->r_wrap = wrap; t->rows_ok = 1;
}
static void rows_dirty(NvTb *t) { t->rows_ok = 0; }
static int row_of(NvTb *t, size_t off) {
    rows_build(t);
    for (int r = 0; r < t->nrows; r++) {
        if (off < t->rows[r].e) return off >= t->rows[r].s ? r : (r > 0 ? r - 1 : 0);
        if (off == t->rows[r].e && (r == t->nrows - 1 || t->rows[r + 1].s > t->rows[r].e)) return r;
    }
    return t->nrows - 1;
}
static double x_of(NvTb *t, size_t off) { int r = row_of(t, off); return M(t, t->text + t->rows[r].s, off - t->rows[r].s); }
/* the offset in row r for an x measured from the row's left */
static size_t off_in_row(NvTb *t, int r, double x) {
    size_t s = t->rows[r].s, e = t->rows[r].e;
    if (x <= 0) return s;
    size_t i = s; double prev = 0;
    while (i < e) {
        size_t n = cl_next(t->text, t->len, i); if (n > e) n = e;
        double w = M(t, t->text + s, n - s);
        if (x < prev + (w - prev) / 2) return i;
        prev = w; i = n;
    }
    if (r < t->nrows - 1 && t->rows[r + 1].s == e && e > s) return cl_prev(t->text, t->len, e);     /* a soft break: stay on this row */
    return e;
}

/* ---------------------------------------------------------------- the text */
static void sel_range(const NvTb *t, size_t *a, size_t *b) { if (t->caret < t->anchor) { *a = t->caret; *b = t->anchor; } else { *a = t->anchor; *b = t->caret; } }
static int  has_sel(const NvTb *t) { return t->caret != t->anchor; }

static void snap_free(NvSnap *s) { free(s->t); s->t = NULL; }
static void stack_clear(NvSnap *st, int *n) { for (int i = 0; i < *n; i++) snap_free(&st[i]); *n = 0; }
static int undo_cap(const NvTb *t) { if (t->cfg.secret) return 0; int l = t->cfg.undo_limit; return l < 0 || l > NVT_UNDO ? NVT_UNDO : l; }
static void stack_push(NvSnap *st, int *n, const NvTb *t) {
    int cap = undo_cap(t); if (cap <= 0) return;
    while (*n >= cap) { snap_free(&st[0]); memmove(&st[0], &st[1], (size_t)(NVT_UNDO - 1) * sizeof(NvSnap)); (*n)--; }
    if (*n >= NVT_UNDO) { snap_free(&st[0]); memmove(&st[0], &st[1], (size_t)(NVT_UNDO - 1) * sizeof(NvSnap)); (*n)--; }
    char *c = (char *)malloc(t->len + 1); memcpy(c, t->text, t->len); c[t->len] = 0;
    st[*n].t = c; st[*n].caret = t->caret; st[*n].anchor = t->anchor; (*n)++;
}
static void changed(NvTb *t) { t->pending = 1; t->ver++; rows_dirty(t); }
static void set_text(NvTb *t, const char *s, size_t n) {
    t->ver++;
    if (n + 1 > t->cap) { t->cap = (n + 1) * 2; t->text = (char *)realloc(t->text, t->cap); }
    memcpy(t->text, s, n); t->text[n] = 0; t->len = n;
}
/* every edit starts here: kind 1 typing, 2 backspace, 3 delete forward, 0 = a step of its own */
static void edit_begin(NvTb *t, int kind) {
    if (undo_cap(t) <= 0) { t->last_edit = kind; return; }
    if (!(kind && t->last_edit == kind && t->nundo > 0)) { stack_push(t->undo, &t->nundo, t); stack_clear(t->redo, &t->nredo); }
    t->last_edit = kind;
}
static void replace_range(NvTb *t, size_t a, size_t b, const char *s, size_t n) {
    size_t newlen = t->len - (b - a) + n;
    if (newlen + 1 > t->cap) { t->cap = (newlen + 1) * 2; t->text = (char *)realloc(t->text, t->cap); }
    memmove(t->text + a + n, t->text + b, t->len - b);
    if (n) memcpy(t->text + a, s, n);
    t->len = newlen; t->text[t->len] = 0;
    t->caret = t->anchor = a + n;
    changed(t);
}
static void reveal(NvTb *t) {
    rows_build(t);
    double lh = nvt_lh(t), ch = nvt_multi(t) ? room_h(t) : lh, cw = room_w(t);
    int r = row_of(t, t->caret);
    if (nvt_multi(t)) {
        double top = r * lh;
        if (top < t->sy) t->sy = top;
        if (top + lh > t->sy + ch) t->sy = top + lh - ch;
        double maxy = t->nrows * lh - ch; if (maxy < 0) maxy = 0;
        if (t->sy > maxy) t->sy = maxy;
    }
    if (t->sy < 0) t->sy = 0;
    if (nvt_wrap_on(t)) { t->sx = 0; return; }
    double x = x_of(t, t->caret);
    if (x < t->sx) t->sx = x;
    if (x > t->sx + cw - 2) t->sx = x - cw + 2;
    if (t->sx < 0) t->sx = 0;
}
static int is_space(long c) { return c == ' ' || c == '\t' || c == '\n'; }
static int is_word(long c) { return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_' || c >= 0x80; }
static int cls(long c) { return is_space(c) ? 0 : is_word(c) ? 1 : 2; }
static size_t word_left(const NvTb *t, size_t i) {
    while (i > 0 && cls(u8cp(t->text, t->len, u8prev(t->text, i))) == 0) i = u8prev(t->text, i);
    if (i == 0) return 0;
    int c = cls(u8cp(t->text, t->len, u8prev(t->text, i)));
    while (i > 0 && cls(u8cp(t->text, t->len, u8prev(t->text, i))) == c) i = u8prev(t->text, i);
    return i;
}
static size_t word_right(const NvTb *t, size_t i) {
    while (i < t->len && cls(u8cp(t->text, t->len, i)) == 0) i = u8next(t->text, t->len, i);
    if (i >= t->len) return t->len;
    int c = cls(u8cp(t->text, t->len, i));
    while (i < t->len && cls(u8cp(t->text, t->len, i)) == c) i = u8next(t->text, t->len, i);
    return i;
}

/* typed / pasted text goes in: a one-line box turns a newline into a space, the char limit cuts, a selection is replaced */
static void insert_text(NvTb *t, const char *s, size_t n, int kind) {
    if (t->cfg.readonly || !n) return;
    char *tmp = (char *)malloc(n + 1); size_t m = 0;
    for (size_t i = 0; i < n; ) {
        int l = u8len((unsigned char)s[i]); if (i + (size_t)l > n) l = (int)(n - i);
        unsigned char c = (unsigned char)s[i];
        if (c == '\r') { if (i + 1 < n && s[i + 1] == '\n') { i++; continue; } c = '\n'; }
        if (c == '\n' && !nvt_multi(t)) { tmp[m++] = ' '; i += (size_t)l; continue; }
        if (c < 0x20 && c != '\n' && c != '\t') { i += (size_t)l; continue; }
        if (c == 0x7F) { i += (size_t)l; continue; }
        if (l == 1) tmp[m++] = (char)c; else { memcpy(tmp + m, s + i, (size_t)l); m += (size_t)l; }
        i += (size_t)l;
    }
    size_t a, b; sel_range(t, &a, &b);
    if (t->cfg.charlimit > 0) {                       /* letters that may still come in */
        long room = t->cfg.charlimit - (long)(u8count(t->text, t->len) - u8count(t->text + a, b - a));
        if (room <= 0) { free(tmp); return; }
        size_t k = 0; long cnt = 0;
        while (k < m && cnt < room) { k = u8next(tmp, m, k); cnt++; }
        m = k;
    }
    if (m == 0) { free(tmp); return; }
    edit_begin(t, has_sel(t) ? 0 : kind);
    replace_range(t, a, b, tmp, m);
    if (kind == 1 && (tmp[m - 1] == ' ' || tmp[m - 1] == '\n')) t->last_edit = 0;    /* a word ends: the next letters are a new undo step */
    free(tmp);
    t->want_ok = 0; reveal(t);
}

static void clip_set(const char *s) {
    if (nvt_clip_set_hook) nvt_clip_set_hook(s);
    free(clip_own); clip_own = strdup(s);
}
static const char *clip_get(void) { if (nvt_clip_get_hook) { const char *c = nvt_clip_get_hook(); if (c) return c; } return clip_own ? clip_own : ""; }

static void do_copy(NvTb *t, int cut) {
    if (!has_sel(t) || masked(t)) return;
    size_t a, b; sel_range(t, &a, &b);
    char *c = (char *)malloc(b - a + 1); memcpy(c, t->text + a, b - a); c[b - a] = 0;
    clip_set(c); free(c);
    if (cut && !t->cfg.readonly) { edit_begin(t, 0); replace_range(t, a, b, "", 0); t->want_ok = 0; reveal(t); }
}
static void do_undo(NvTb *t, int redo) {
    NvSnap *from = redo ? t->redo : t->undo; int *nf = redo ? &t->nredo : &t->nundo;
    NvSnap *to = redo ? t->undo : t->redo;   int *nt = redo ? &t->nundo : &t->nredo;
    if (*nf == 0 || t->cfg.readonly) return;
    stack_push(to, nt, t);
    NvSnap s = from[*nf - 1]; (*nf)--;
    set_text(t, s.t, strlen(s.t)); t->caret = s.caret > t->len ? t->len : s.caret; t->anchor = s.anchor > t->len ? t->len : s.anchor;
    free(s.t); t->last_edit = 0; t->want_ok = 0; changed(t); reveal(t);
}

/* ================================================================ B11: find / replace, colours, composition, the commands of the program */
static NvTb *FOC(void) { return (focus_slot >= 0 && focus_slot < NVT_MAX && T[focus_slot].used) ? &T[focus_slot] : NULL; }
static int fold(int c) { return (c >= 'A' && c <= 'Z') ? c + 32 : c; }

/* ---- find ---- */
static int find_on(const NvTb *t) { return (t->f_open || t->f_prog) && t->fq && t->fq[0]; }
static int word_ch_before(const NvTb *t, size_t i) { return i > 0 && is_word(u8cp(t->text, t->len, u8prev(t->text, i))); }
static int word_ch_at(const NvTb *t, size_t i) { return i < t->len && is_word(u8cp(t->text, t->len, i)); }
static void find_refresh(NvTb *t) {
    const char *q = find_on(t) ? t->fq : "";
    if (t->m_ok && t->m_ver == t->ver && t->m_case == t->f_case && t->m_word == t->f_word && t->m_q && !strcmp(t->m_q, q)) return;
    free(t->m_q); t->m_q = strdup(q); t->m_ver = t->ver; t->m_case = t->f_case; t->m_word = t->f_word; t->m_ok = 1; t->nm = 0;
    size_t ql = strlen(q); if (!ql) return;
    for (size_t i = 0; i + ql <= t->len; ) {
        if (((unsigned char)t->text[i] & 0xC0) == 0x80) { i++; continue; }
        int ok = 1;
        for (size_t k = 0; k < ql; k++) {
            int a = (unsigned char)t->text[i + k], b = (unsigned char)q[k];
            if (!t->f_case) { a = fold(a); b = fold(b); }
            if (a != b) { ok = 0; break; }
        }
        if (ok && t->f_word && (word_ch_before(t, i) || word_ch_at(t, i + ql))) ok = 0;
        if (ok) {
            if (t->nm >= t->mcap) { t->mcap = t->mcap ? t->mcap * 2 : 64; t->mS = (size_t *)realloc(t->mS, (size_t)t->mcap * sizeof(size_t)); t->mE = (size_t *)realloc(t->mE, (size_t)t->mcap * sizeof(size_t)); }
            t->mS[t->nm] = i; t->mE[t->nm] = i + ql; t->nm++;
            i += ql;
            if (t->nm >= 100000) break;
        } else i++;
    }
}
static int find_cur(NvTb *t) {                            /* which match is the selection (0-based), -1 = none */
    find_refresh(t);
    if (!has_sel(t)) return -1;
    size_t a, b; sel_range(t, &a, &b);
    for (int i = 0; i < t->nm; i++) if (t->mS[i] == a && t->mE[i] == b) return i;
    return -1;
}
static int find_go(NvTb *t, int dir) {                   /* select the next (dir 1) / previous (-1) match; -1 = there is none */
    find_refresh(t);
    if (t->nm == 0) return -1;
    size_t a, b; sel_range(t, &a, &b);
    int pick = -1;
    if (dir > 0) { size_t pos = has_sel(t) ? b : t->caret; for (int i = 0; i < t->nm; i++) if (t->mS[i] >= pos) { pick = i; break; } if (pick < 0) pick = 0; }
    else { size_t pos = has_sel(t) ? a : t->caret; for (int i = t->nm - 1; i >= 0; i--) if (t->mE[i] <= pos) { pick = i; break; } if (pick < 0) pick = t->nm - 1; }
    t->anchor = t->mS[pick]; t->caret = t->mE[pick]; t->last_edit = 0; t->want_ok = 0; reveal(t);
    return pick;
}
static int find_replace_one(NvTb *t) {                   /* 1 = replaced (and the next match is selected) */
    if (t->cfg.readonly) return 0;
    int c = find_cur(t);
    if (c < 0) { find_go(t, 1); return 0; }
    const char *r = t->fr ? t->fr : "";
    edit_begin(t, 0); replace_range(t, t->mS[c], t->mE[c], r, strlen(r)); t->want_ok = 0; reveal(t);
    find_go(t, 1);
    return 1;
}
static long find_replace_all(NvTb *t) {                  /* all matches, ONE undo step; returns how many */
    if (t->cfg.readonly) return 0;
    find_refresh(t);
    if (t->nm == 0) return 0;
    const char *r = t->fr ? t->fr : ""; size_t rl = strlen(r);
    size_t total = t->len; for (int i = 0; i < t->nm; i++) total = total - (t->mE[i] - t->mS[i]) + rl;
    char *nb = (char *)malloc(total + 1); size_t w = 0, from = 0, endpos = 0; int cnt = t->nm;
    for (int i = 0; i < t->nm; i++) {
        memcpy(nb + w, t->text + from, t->mS[i] - from); w += t->mS[i] - from;
        memcpy(nb + w, r, rl); w += rl; from = t->mE[i]; endpos = w;
    }
    memcpy(nb + w, t->text + from, t->len - from); w += t->len - from; nb[w] = 0;
    edit_begin(t, 0);
    set_text(t, nb, w); free(nb);
    t->caret = t->anchor = endpos; t->last_edit = 0; t->want_ok = 0; changed(t); reveal(t);
    return cnt;
}
static void fq_set(NvTb *t, const char *s) { free(t->fq); t->fq = strdup(s ? s : ""); }
static void fr_set(NvTb *t, const char *s) { free(t->fr); t->fr = strdup(s ? s : ""); }
static void fq_from_selection(NvTb *t) {
    if (!has_sel(t)) return;
    size_t a, b; sel_range(t, &a, &b); int nl = 0;
    for (size_t i = a; i < b; i++) if (t->text[i] == '\n') nl = 1;
    if (nl || b - a >= 200) return;
    char *tmp = (char *)malloc(b - a + 1); memcpy(tmp, t->text + a, b - a); tmp[b - a] = 0; fq_set(t, tmp); free(tmp);
}
static void find_open(NvTb *t, int with_replace) {
    if (!nvt_multi(t)) return;
    if (!t->f_init) { t->f_init = 1; t->f_case = t->cfg.find_case; t->f_word = t->cfg.find_word; }
    if (!t->f_open) { t->f_open = 1; fq_from_selection(t); }
    else if (!t->f_in) fq_from_selection(t);
    if (with_replace) t->f_row = 1;
    t->f_in = 1; t->f_field = 0;
    rows_dirty(t); reveal(t);
}
static void find_close(NvTb *t) { t->f_open = 0; t->f_in = 0; t->f_row = 0; rows_dirty(t); reveal(t); }
static void field_append(NvTb *t, const char *s, size_t n) {
    char **f = t->f_field ? &t->fr : &t->fq;
    size_t old = *f ? strlen(*f) : 0;
    char *nb = (char *)malloc(old + n + 1); if (old) memcpy(nb, *f, old);
    size_t w = old;
    for (size_t i = 0; i < n; i++) { unsigned char c = (unsigned char)s[i]; if (c == '\n' || c == '\r') continue; if (c < 0x20 && c != '\t') continue; nb[w++] = (char)c; }
    nb[w] = 0; free(*f); *f = nb;
}
static void field_backspace(NvTb *t, int all) {
    char **f = t->f_field ? &t->fr : &t->fq;
    if (!*f) return;
    size_t n = strlen(*f); if (!n) return;
    if (all) (*f)[0] = 0; else (*f)[bs_start(*f, n, n)] = 0;
}

/* where the bar and its little buttons are (window points): the drawing and the mouse use the same numbers */
static void fb_layout(const NvTb *t, NvFindView *f) {
    memset(f, 0, sizeof *f);
    f->open = t->f_open; f->replace_row = t->f_row; f->field = t->f_field;
    f->x = t->bx + 4; f->y = t->by + 4; f->w = t->bw - 8; f->h = top_in(t) - 6;
    double right = f->x + f->w, y = f->y;
    double *b;
    b = f->bclose; b[0] = right - 24; b[1] = y + 2; b[2] = 22; b[3] = 22;
    b = f->bnext;  b[0] = right - 48; b[1] = y + 2; b[2] = 22; b[3] = 22;
    b = f->bprev;  b[0] = right - 72; b[1] = y + 2; b[2] = 22; b[3] = 22;
    b = f->bword;  b[0] = right - 102; b[1] = y + 2; b[2] = 28; b[3] = 22;
    b = f->bcase;  b[0] = right - 132; b[1] = y + 2; b[2] = 28; b[3] = 22;
    f->qx = f->x + 4; f->qy = y + 2; f->qw = f->bcase[0] - 6 - f->qx; f->qh = 22;
    if (t->f_row) {
        double y2 = y + FB_ROW;
        b = f->breplall; b[0] = right - 44; b[1] = y2 + 2; b[2] = 40; b[3] = 22;
        b = f->brepl;    b[0] = right - 108; b[1] = y2 + 2; b[2] = 60; b[3] = 22;
        f->rx = f->x + 4; f->ry = y2 + 2; f->rw = f->brepl[0] - 6 - f->rx; f->rh = 22;
    }
    f->query = t->fq ? t->fq : ""; f->with = t->fr ? t->fr : "";
    f->f_case = t->f_case; f->f_word = t->f_word;
}
static int in_rect(double x, double y, const double *r) { return x >= r[0] && x < r[0] + r[2] && y >= r[1] && y < r[1] + r[3]; }
/* a click in the bar: always taken */
static int fb_click(NvTb *t, double x, double y) {
    NvFindView f; fb_layout(t, &f);
    if (in_rect(x, y, f.bclose)) { find_close(t); return 1; }
    if (in_rect(x, y, f.bnext)) { find_go(t, 1); return 1; }
    if (in_rect(x, y, f.bprev)) { find_go(t, -1); return 1; }
    if (in_rect(x, y, f.bcase)) { t->f_case = !t->f_case; return 1; }
    if (in_rect(x, y, f.bword)) { t->f_word = !t->f_word; return 1; }
    if (t->f_row) {
        if (in_rect(x, y, f.brepl)) { find_replace_one(t); return 1; }
        if (in_rect(x, y, f.breplall)) { find_replace_all(t); return 1; }
        double rr[4] = { f.rx, f.ry, f.rw, f.rh };
        if (in_rect(x, y, rr)) { t->f_in = 1; t->f_field = 1; return 1; }
    }
    double qq[4] = { f.qx, f.qy, f.qw, f.qh };
    if (in_rect(x, y, qq)) { t->f_in = 1; t->f_field = 0; return 1; }
    return 1;
}

/* ---- colours by the kind of the token ---- */
static const char *kind_names[] = { "plain", "keyword", "type", "string", "number", "comment", "function", "operator", "constant", "attribute", "error", "link", "heading", "emphasis", "code", "property" };
#define NVT_KINDS 16
const char *nvt_kind_name(int k) { return k >= 0 && k < NVT_KINDS ? kind_names[k] : "plain"; }
int nvt_kind_id(const char *n) { if (!n) return -1; for (int i = 0; i < NVT_KINDS; i++) if (!strcmp(n, kind_names[i])) return i; return -1; }
void nvt_kind_color(int k, int dark, int *r, int *g, int *b) {
    static const unsigned light[NVT_KINDS] = { 0x121213, 0x9B2393, 0x0B4F79, 0xC41A16, 0x1C00CF, 0x5D6C79, 0x326D74, 0x3C3C43, 0x6C36A9, 0x643820, 0xC41A16, 0x0A5FFF, 0x6C36A9, 0x9B2393, 0x264F78, 0x0F68A0 };
    static const unsigned drk[NVT_KINDS]   = { 0xFFFFFF, 0xFC5FA3, 0x5DD8FF, 0xFC6A5D, 0xD0BF69, 0x7F8C98, 0x67B7A4, 0xE5E5EA, 0xA167E6, 0xCC9768, 0xFF5C5C, 0x6CB6FF, 0xD0A8FF, 0xFC5FA3, 0x9CDCFE, 0x41A1C0 };
    unsigned c = (k >= 0 && k < NVT_KINDS) ? (dark ? drk[k] : light[k]) : 0;
    *r = (c >> 16) & 255; *g = (c >> 8) & 255; *b = c & 255;
}
static int word_in(const char *list, const char *w, size_t n) {
    if (n == 0 || n > 40) return 0;
    char key[48]; key[0] = ' '; memcpy(key + 1, w, n); key[n + 1] = ' '; key[n + 2] = 0;
    return strstr(list, key) != NULL;
}
static const char *KW_NIV  = " fn Fn struct Struct let var val const Const shadow break continue if elif else while forever unsafe repeat match enum for in return and or not as trait is test of to import pub use window nivui impl self ";
static const char *KW_RUST = " as async await break const continue crate dyn else enum extern fn for if impl in let loop match mod move mut pub ref return self Self static struct super trait type unsafe use where while ";
static const char *KW_C    = " auto break case const continue default do else enum extern for goto if inline register return sizeof static struct switch typedef union volatile while class namespace template typename public private protected virtual new delete using this try catch throw override final constexpr ";
static const char *KW_PY   = " and as assert async await break class continue def del elif else except finally for from global if import in is lambda nonlocal not or pass raise return try while with yield self ";
static const char *TY_C    = " int char float double void long short unsigned signed bool size_t uint8_t uint16_t uint32_t uint64_t int8_t int16_t int32_t int64_t FILE ";
static const char *TY_RS   = " i8 i16 i32 i64 i128 isize u8 u16 u32 u64 u128 usize f32 f64 bool char str ";
static const char *CONSTS  = " true false null nil None True False NULL nullptr none ";
static void tok_add(NvTb *t, size_t s, size_t e, int kind) {
    if (kind == 0 || e <= s) return;
    if (t->ntok >= t->tcap) { t->tcap = t->tcap ? t->tcap * 2 : 256; t->tok = (NvSpan *)realloc(t->tok, (size_t)t->tcap * sizeof(NvSpan)); }
    t->tok[t->ntok].s = s; t->tok[t->ntok].e = e; t->tok[t->ntok].kind = kind; t->tok[t->ntok].rgb = -1; t->ntok++;
}
static int id_start(unsigned char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_' || c >= 0x80; }
static int id_char(unsigned char c) { return id_start(c) || (c >= '0' && c <= '9'); }
static size_t scan_number(const char *x, size_t n, size_t i) {
    size_t j = i;
    if (x[j] == '0' && j + 1 < n && (x[j + 1] == 'x' || x[j + 1] == 'X' || x[j + 1] == 'b' || x[j + 1] == 'B' || x[j + 1] == 'o')) { j += 2; while (j < n && (id_char((unsigned char)x[j]))) j++; return j; }
    while (j < n && ((x[j] >= '0' && x[j] <= '9') || x[j] == '_')) j++;
    if (j + 1 < n && x[j] == '.' && x[j + 1] >= '0' && x[j + 1] <= '9') { j++; while (j < n && ((x[j] >= '0' && x[j] <= '9') || x[j] == '_')) j++; }
    if (j < n && (x[j] == 'e' || x[j] == 'E')) { size_t k = j + 1; if (k < n && (x[k] == '+' || x[k] == '-')) k++; if (k < n && x[k] >= '0' && x[k] <= '9') { j = k; while (j < n && x[j] >= '0' && x[j] <= '9') j++; } }
    while (j < n && id_char((unsigned char)x[j])) j++;                                  /* a suffix: 10px, 1u8, 2.5f */
    return j;
}
static void syn_generic(NvTb *t, int syn) {
    const char *x = t->text; size_t n = t->len, i = 0; int prev_fn = 0;
    const char *kw = syn == 1 ? KW_NIV : syn == 2 ? KW_RUST : syn == 3 ? KW_C : KW_PY;
    while (i < n) {
        unsigned char c = (unsigned char)x[i];
        if (c == ' ' || c == '\t' || c == '\n' || c == '\r') { i++; continue; }
        if ((syn == 1 || syn == 4) && c == '#') { size_t j = i; while (j < n && x[j] != '\n') j++; tok_add(t, i, j, 5); i = j; continue; }
        if (syn == 3 && c == '#') { size_t j = i; while (j < n && x[j] != '\n') j++; tok_add(t, i, j, 9); i = j; continue; }
        if (syn == 2 && c == '#' && i + 1 < n && (x[i + 1] == '[' || x[i + 1] == '!')) { size_t j = i; int d = 0; while (j < n) { if (x[j] == '[') d++; if (x[j] == ']') { d--; if (d <= 0) { j++; break; } } j++; } tok_add(t, i, j, 9); i = j; continue; }
        if (syn != 4 && c == '/' && i + 1 < n && x[i + 1] == '/') { size_t j = i; while (j < n && x[j] != '\n') j++; tok_add(t, i, j, 5); i = j; continue; }
        if (syn != 4 && c == '/' && i + 1 < n && x[i + 1] == '*') { size_t j = i + 2; while (j + 1 < n && !(x[j] == '*' && x[j + 1] == '/')) j++; j = j + 1 < n ? j + 2 : n; tok_add(t, i, j, 5); i = j; continue; }
        if (syn == 4 && (c == '"' || c == '\'') && i + 2 < n && x[i + 1] == (char)c && x[i + 2] == (char)c) {
            size_t j = i + 3; while (j + 2 < n && !(x[j] == (char)c && x[j + 1] == (char)c && x[j + 2] == (char)c)) j++; j = j + 2 < n ? j + 3 : n; tok_add(t, i, j, 3); i = j; continue;
        }
        if (c == '"' || (syn == 4 && c == '\'')) {
            size_t j = i + 1;
            while (j < n && x[j] != (char)c && x[j] != '\n') { if (x[j] == '\\' && j + 1 < n) j++; j++; }
            if (j < n && x[j] == (char)c) j++;
            tok_add(t, i, j, 3); i = j; continue;
        }
        if (c == '\'' && syn != 4) {                                                       /* a character: 'a' or '\n' (a Rust lifetime 'a is not one) */
            size_t j = i + 1;
            if (j < n && x[j] == '\\') j += 2; else if (j < n) j = u8next(x, n, j);
            if (j < n && x[j] == '\'') { tok_add(t, i, j + 1, 3); i = j + 1; continue; }
            i++; continue;
        }
        if (c >= '0' && c <= '9') { size_t j = scan_number(x, n, i); tok_add(t, i, j, 4); i = j; continue; }
        if (c == '@' && i + 1 < n && id_start((unsigned char)x[i + 1])) { size_t j = i + 1; while (j < n && id_char((unsigned char)x[j])) j++; tok_add(t, i, j, 9); i = j; continue; }
        if (id_start(c)) {
            size_t j = i; while (j < n && id_char((unsigned char)x[j])) j++;
            size_t wl = j - i; int kind = 0;
            if (word_in(kw, x + i, wl)) kind = 1;
            else if (word_in(CONSTS, x + i, wl)) kind = 8;
            else if ((syn == 3 && word_in(TY_C, x + i, wl)) || (syn == 2 && word_in(TY_RS, x + i, wl))) kind = 2;
            else if (prev_fn) kind = 6;
            else {
                size_t k = j; while (k < n && (x[k] == ' ' || x[k] == '\t')) k++;
                if (k < n && x[k] == '(') kind = 6;
                else if (syn == 2 && j < n && x[j] == '!') kind = 6;
                else if (x[i] >= 'A' && x[i] <= 'Z') {
                    int allcap = 1, letters = 0; for (size_t q = i; q < j; q++) { char ch = x[q]; if (ch >= 'a' && ch <= 'z') allcap = 0; if ((ch >= 'A' && ch <= 'Z')) letters++; }
                    kind = (allcap && letters > 1) ? 8 : 2;
                }
            }
            prev_fn = (kind == 1) && ((syn == 4 && wl == 3 && !memcmp(x + i, "def", 3)) || ((syn == 1 || syn == 2) && wl == 2 && (!memcmp(x + i, "fn", 2) || !memcmp(x + i, "Fn", 2))));
            tok_add(t, i, j, kind); i = j; continue;
        }
        if (strchr("+-*/%=<>!&|^~?:", (int)c)) { size_t j = i; while (j < n && strchr("+-*/%=<>!&|^~?:", (int)x[j])) j++; tok_add(t, i, j, 7); i = j; continue; }
        i++;
    }
}
static void syn_json(NvTb *t) {
    const char *x = t->text; size_t n = t->len, i = 0;
    while (i < n) {
        unsigned char c = (unsigned char)x[i];
        if (c == '"') {
            size_t j = i + 1; while (j < n && x[j] != '"' && x[j] != '\n') { if (x[j] == '\\' && j + 1 < n) j++; j++; }
            if (j < n && x[j] == '"') j++;
            size_t k = j; while (k < n && (x[k] == ' ' || x[k] == '\t' || x[k] == '\n' || x[k] == '\r')) k++;
            tok_add(t, i, j, (k < n && x[k] == ':') ? 15 : 3); i = j; continue;
        }
        if ((c >= '0' && c <= '9') || (c == '-' && i + 1 < n && x[i + 1] >= '0' && x[i + 1] <= '9')) { size_t j = scan_number(x, n, c == '-' ? i + 1 : i); tok_add(t, i, j, 4); i = j; continue; }
        if (id_start(c)) { size_t j = i; while (j < n && id_char((unsigned char)x[j])) j++; tok_add(t, i, j, word_in(CONSTS, x + i, j - i) ? 8 : 10); i = j; continue; }
        i++;
    }
}
static void syn_markdown(NvTb *t) {
    const char *x = t->text; size_t n = t->len, ls = 0; int fence = 0;
    while (ls < n) {
        size_t le = ls; while (le < n && x[le] != '\n') le++;
        if (le - ls >= 3 && !memcmp(x + ls, "```", 3)) { tok_add(t, ls, le, 14); fence = !fence; }
        else if (fence) tok_add(t, ls, le, 14);
        else {
            size_t h = ls; while (h < le && x[h] == '#') h++;
            if (h > ls && h - ls <= 6 && h < le && x[h] == ' ') tok_add(t, ls, le, 12);
            else if (le > ls && x[ls] == '>') tok_add(t, ls, le, 5);
            else {
                size_t i = ls;
                if (i + 1 < le && (x[i] == '-' || x[i] == '*' || x[i] == '+') && x[i + 1] == ' ') { tok_add(t, i, i + 1, 7); i += 2; }
                else { size_t d = i; while (d < le && x[d] >= '0' && x[d] <= '9') d++; if (d > i && d + 1 < le && x[d] == '.' && x[d + 1] == ' ') { tok_add(t, i, d + 1, 7); i = d + 2; } }
                while (i < le) {
                    if (x[i] == '`') { size_t j = i + 1; while (j < le && x[j] != '`') j++; if (j < le) { tok_add(t, i, j + 1, 14); i = j + 1; continue; } }
                    if (x[i] == '*' && i + 1 < le && x[i + 1] == '*') { size_t j = i + 2; while (j + 1 < le && !(x[j] == '*' && x[j + 1] == '*')) j++; if (j + 1 < le) { tok_add(t, i, j + 2, 13); i = j + 2; continue; } }
                    if ((x[i] == '*' || x[i] == '_') && i + 1 < le && x[i + 1] != ' ' && x[i + 1] != x[i]) { size_t j = i + 1; while (j < le && x[j] != x[i]) j++; if (j < le && j > i + 1 && x[j - 1] != ' ' && (x[i] == '*' || ((i == 0 || x[i - 1] == ' ') && (j + 1 >= le || x[j + 1] == ' ' || x[j + 1] == '.')))) { tok_add(t, i, j + 1, 13); i = j + 1; continue; } }
                    if (x[i] == '[') { size_t j = i + 1; while (j < le && x[j] != ']') j++; if (j + 1 < le && x[j + 1] == '(') { size_t k = j + 2; while (k < le && x[k] != ')') k++; if (k < le) { tok_add(t, i, k + 1, 11); i = k + 1; continue; } } }
                    i++;
                }
            }
        }
        ls = le + 1;
    }
}
static void syn_build(NvTb *t) {
    int syn = t->cfg.syntax;
    if (t->tok_ok && t->tok_ver == t->ver && t->tok_syn == syn) return;
    t->ntok = 0; t->tok_ok = 1; t->tok_ver = t->ver; t->tok_syn = syn;
    if (syn >= 1 && syn <= 4) syn_generic(t, syn);
    else if (syn == 5) syn_json(t);
    else if (syn == 6) syn_markdown(t);
}
static int usp_cmp(const void *a, const void *b) { const NvSpan *x = (const NvSpan *)a, *y = (const NvSpan *)b; return x->s < y->s ? -1 : x->s > y->s ? 1 : 0; }
/* the program's colours: lines "from to kind" (kind = a name like keyword, or #rrggbb) */
static void usp_parse(NvTb *t, const char *src) {
    t->nusp = 0;
    if (!src) return;
    const char *p = src;
    while (*p) {
        char *e; long a = strtol(p, &e, 10); if (e == p) break; p = e;
        long b = strtol(p, &e, 10); if (e == p) break; p = e;
        while (*p == ' ') p++;
        char kn[40]; size_t k = 0; while (*p && *p != '\n' && k < sizeof kn - 1) kn[k++] = *p++; kn[k] = 0;
        if (*p == '\n') p++;
        int kind = 0, rgb = -1;
        if (kn[0] == '#') rgb = (int)strtol(kn + 1, NULL, 16); else { kind = nvt_kind_id(kn); if (kind < 0) kind = 0; }
        if (a < 0 || b <= a) continue;
        if (t->nusp >= t->ucap) { t->ucap = t->ucap ? t->ucap * 2 : 64; t->usp = (NvSpan *)realloc(t->usp, (size_t)t->ucap * sizeof(NvSpan)); }
        t->usp[t->nusp].s = (size_t)a; t->usp[t->nusp].e = (size_t)b; t->usp[t->nusp].kind = kind; t->usp[t->nusp].rgb = rgb; t->nusp++;
    }
    if (t->nusp > 1) qsort(t->usp, (size_t)t->nusp, sizeof(NvSpan), usp_cmp);
}
int nvt_style_run(int slot, size_t off, size_t limit, int *kind, int *rgb, size_t *end) {
    if (slot < 0 || slot >= NVT_MAX || !T[slot].used || off >= T[slot].len) return 0;
    NvTb *t = &T[slot]; syn_build(t);
    if (limit > t->len) limit = t->len;
    int k = 0, c = -1; size_t e = limit;
    int lo = 0, hi = t->ntok - 1, hit = -1;                                    /* the token that holds off */
    while (lo <= hi) { int mid = (lo + hi) / 2; if (t->tok[mid].e <= off) lo = mid + 1; else if (t->tok[mid].s > off) hi = mid - 1; else { hit = mid; break; } }
    if (hit >= 0) { k = t->tok[hit].kind; if (t->tok[hit].e < e) e = t->tok[hit].e; }
    else { if (lo < t->ntok && t->tok[lo].s < e) e = t->tok[lo].s; }
    for (int i = 0; i < t->nusp; i++) {
        const NvSpan *u = &t->usp[i];
        if (u->s <= off && off < u->e) { k = u->kind; c = u->rgb; if (u->e < e) e = u->e; }
        else if (u->s > off && u->s < e) e = u->s;
    }
    if (e <= off) e = off + 1;
    *kind = k; *rgb = c; *end = e; return 1;
}

/* ---- composition (an input method such as Hindi transliteration, Chinese, Japanese): the marked text is real text in the box, flagged, until it is committed ---- */
int  nvt_marked_active(void) { NvTb *t = FOC(); return t && t->mk; }
int  nvt_marked_range(int slot, size_t *s, size_t *e) { if (slot < 0 || slot >= NVT_MAX || !T[slot].used || !T[slot].mk) return 0; *s = T[slot].mk_s; *e = T[slot].mk_e; return 1; }
void nvt_marked_set(const char *s, size_t sel_loc, size_t sel_len) {
    NvTb *t = FOC(); if (!t || t->cfg.readonly || !s) return;
    size_t n = strlen(s);
    if (!t->mk) {
        size_t a, b; sel_range(t, &a, &b);
        edit_begin(t, 0);
        replace_range(t, a, b, s, n);
        t->mk = 1; t->mk_s = a; t->mk_e = a + n;
    } else {
        replace_range(t, t->mk_s, t->mk_e, s, n);
        t->mk_e = t->mk_s + n;
    }
    if (sel_loc > n) sel_loc = n;
    while (sel_loc < n && ((unsigned char)s[sel_loc] & 0xC0) == 0x80) sel_loc++;
    if (sel_loc + sel_len > n) sel_len = n - sel_loc;
    t->anchor = t->mk_s + sel_loc; t->caret = t->anchor + sel_len;
    t->last_edit = 0; t->want_ok = 0; reveal(t);
}
void nvt_marked_unmark(void) { NvTb *t = FOC(); if (t) t->mk = 0; }
void nvt_marked_commit(const char *s) {
    NvTb *t = FOC(); if (!t || !s) return;
    if (!t->mk) { insert_text(t, s, strlen(s), 0); return; }
    size_t n = strlen(s);
    replace_range(t, t->mk_s, t->mk_e, s, n);
    t->mk = 0; t->last_edit = 0; t->want_ok = 0;
    if (n == 0 && t->nundo > 0 && strlen(t->undo[t->nundo - 1].t) == t->len && memcmp(t->undo[t->nundo - 1].t, t->text, t->len) == 0) { snap_free(&t->undo[t->nundo - 1]); t->nundo--; }   /* a cancelled composition leaves no undo step */
    reveal(t);
}
void nvt_caret_rect(int slot, double *x, double *y, double *h) {
    *x = *y = *h = 0;
    if (slot < 0 || slot >= NVT_MAX || !T[slot].used) return;
    NvTb *t = &T[slot]; rows_build(t);
    int r = row_of(t, t->caret);
    double lh = nvt_lh(t);
    double oy = nvt_multi(t) ? 0 : (room_h(t) - lh) / 2;
    *x = t->bx + t->cfg.pad + gutter_of(t) + left_in(t) - t->sx + x_of(t, t->caret);
    *y = t->by + t->cfg.pad + top_in(t) + oy + r * lh - t->sy; *h = lh;
}

/* ---- what the program may do (libs/ui/textbox.niv has the names) ---- */
static size_t byte_of_letter(const NvTb *t, long n) {
    size_t i = 0; if (n < 0) n = 0;
    while (n > 0 && i < t->len) { i = u8next(t->text, t->len, i); n--; }
    return i;
}
static int line_of(const NvTb *t, size_t off) { int n = 1; for (size_t i = 0; i < off && i < t->len; i++) if (t->text[i] == '\n') n++; return n; }
static size_t line_start(const NvTb *t, size_t off) { while (off > 0 && t->text[off - 1] != '\n') off--; return off; }
int nvt_slot_of(const char *id) { if (!id || !*id) return -1; for (int i = 0; i < NVT_MAX; i++) if (T[i].used && tname[i] && !strcmp(tname[i], id)) return i; return -1; }
long nvt_cmd(int slot, int code, long a, long b) {
    if (slot < 0) {                                              /* the clipboard of the system */
        if (code == 101) { const char *c = clip_get(); return c && c[0] ? 1 : 0; }
        if (code == 102) { clip_set(""); return 1; }
        return 0;
    }
    if (slot >= NVT_MAX || !T[slot].used) return 0;
    NvTb *t = &T[slot]; rows_build(t);
    switch (code) {
    case 1: do_undo(t, 0); return 1;
    case 2: do_undo(t, 1); return 1;
    case 3: return t->nundo > 0 && !t->cfg.readonly;
    case 4: return t->nredo > 0 && !t->cfg.readonly;
    case 5: stack_clear(t->undo, &t->nundo); stack_clear(t->redo, &t->nredo); t->last_edit = 0; return 1;
    case 6: t->anchor = 0; t->caret = t->len; t->last_edit = 0; reveal(t); return 1;
    case 7: do_copy(t, 0); return 1;
    case 8: do_copy(t, 1); return 1;
    case 9: { const char *s = clip_get(); insert_text(t, s, strlen(s), 0); return 1; }
    case 10: t->anchor = byte_of_letter(t, a); t->caret = byte_of_letter(t, b); t->last_edit = 0; reveal(t); return 1;
    case 11: t->caret = t->anchor = byte_of_letter(t, a); t->last_edit = 0; reveal(t); return 1;
    case 12: focus_slot = slot; return 1;
    case 13: if (focus_slot == slot) focus_slot = -1; return 1;
    case 14: return find_go(t, 1) >= 0;
    case 15: return find_go(t, -1) >= 0;
    case 16: find_refresh(t); return t->nm;
    case 17: return find_cur(t) + 1;
    case 18: find_open(t, a != 0); return 1;
    case 19: find_close(t); t->f_prog = 0; return 1;
    case 20: return find_replace_one(t);
    case 21: return find_replace_all(t);
    case 22: { size_t x, y; sel_range(t, &x, &y); return (long)u8count(t->text + x, y - x); }
    case 23: return (long)u8count(t->text, t->caret);
    case 24: return line_of(t, t->caret);
    case 25: return (long)u8count(t->text + line_start(t, t->caret), t->caret - line_start(t, t->caret)) + 1;
    case 26: return nlines_of(t);
    case 27: return (long)u8count(t->text, t->len);
    case 28: return has_sel(t);
    case 29: return slot == focus_slot;
    case 30: t->reveal = a != 0; rows_dirty(t); return 1;
    case 31: return t->mk;
    case 32: { long ln = a < 1 ? 1 : a; size_t i = 0; while (ln > 1 && i < t->len) { while (i < t->len && t->text[i] != '\n') i++; if (i < t->len) i++; ln--; } t->caret = t->anchor = i; t->last_edit = 0; reveal(t); return 1; }
    case 34: t->f_case = a != 0; t->f_init = 1; return 1;
    case 35: t->f_word = a != 0; t->f_init = 1; return 1;
    case 36: return t->f_open;
    case 37: { int r = row_of(t, t->caret); return r + 1; }
    }
    (void)b;
    return 0;
}
long nvt_cmds(int slot, int code, const char *s) {
    if (!s) s = "";
    if (slot < 0) { if (code == 100) { clip_set(s); return 1; } return 0; }
    if (slot >= NVT_MAX || !T[slot].used) return 0;
    NvTb *t = &T[slot];
    switch (code) {
    case 1: insert_text(t, s, strlen(s), 0); return 1;
    case 2: fq_set(t, s); t->f_prog = 1; t->f_init = 1; return 1;
    case 3: fr_set(t, s); return 1;
    }
    return 0;
}
char *nvt_get(int slot, int code) {
    if (slot < 0) { if (code == 100) return strdup(clip_get()); return strdup(""); }
    if (slot >= NVT_MAX || !T[slot].used) return strdup("");
    NvTb *t = &T[slot];
    size_t a = 0, b = 0;
    switch (code) {
    case 1: sel_range(t, &a, &b); break;
    case 2: return strdup(t->fq ? t->fq : "");
    case 3: return strdup(t->fr ? t->fr : "");
    case 4: a = line_start(t, t->caret); b = a; while (b < t->len && t->text[b] != '\n') b++; break;
    case 5: { size_t s0 = t->caret, e0 = t->caret;
              if (t->caret < t->len) { int c = cls(u8cp(t->text, t->len, t->caret)); while (s0 > 0 && cls(u8cp(t->text, t->len, u8prev(t->text, s0))) == c) s0 = u8prev(t->text, s0); while (e0 < t->len && cls(u8cp(t->text, t->len, e0)) == c) e0 = u8next(t->text, t->len, e0); }
              a = s0; b = e0; break; }
    default: return strdup("");
    }
    char *r = (char *)malloc(b - a + 1); memcpy(r, t->text + a, b - a); r[b - a] = 0; return r;
}
long nv_txt_cmd(long slot, long code, long a, long b) { return nvt_cmd((int)slot, (int)code, a, b); }
long nv_txt_cmds(long slot, long code, const char *s) { return nvt_cmds((int)slot, (int)code, s); }
const char *nv_txt_get(long slot, long code) { return nvt_get((int)slot, (int)code); }
long nv_txt_slot_of(const char *id) { return nvt_slot_of(id); }

/* ---------------------------------------------------------------- moving */
static void move_to(NvTb *t, size_t off, int extend, int keep_want) {
    t->caret = off; if (!extend) t->anchor = off;
    t->last_edit = 0; if (!keep_want) t->want_ok = 0;
    reveal(t);
}
static void move_vert(NvTb *t, int dir, int extend, int page) {
    rows_build(t);
    int r = row_of(t, t->caret);
    if (!t->want_ok) { t->want_x = x_of(t, t->caret); t->want_ok = 1; }
    int step = page ? (int)(room_h(t) / nvt_lh(t)) : 1; if (step < 1) step = 1;
    int nr = r + dir * step;
    if (nr < 0) { move_to(t, 0, extend, 0); return; }
    if (nr >= t->nrows) { move_to(t, t->len, extend, 0); return; }
    move_to(t, off_in_row(t, nr, t->want_x), extend, 1);
}

/* ---------------------------------------------------------------- keys */
static int streq(const char *a, const char *b) { return strcmp(a, b) == 0; }
/* the keys while the find bar has the keyboard.  -1 = not mine (the box gets it), 0 / 1 = taken */
static int fb_key(NvTb *t, const char *key, int shift, int alt, int mod, int cmd) {
    (void)cmd;
    char c = strlen(key) == 1 ? key[0] : 0; if (c >= 'A' && c <= 'Z') c = (char)(c + 32);
    if (streq(key, "escape")) { find_close(t); return 1; }
    if (streq(key, "enter") || streq(key, "return")) {
        if (mod && alt) { find_replace_all(t); return 1; }
        if (t->f_field == 1 && t->f_row) { find_replace_one(t); return 1; }
        find_go(t, shift ? -1 : 1); return 1;
    }
    if (streq(key, "tab")) { if (t->f_row) t->f_field = !t->f_field; else t->f_in = 0; return 1; }
    if (streq(key, "backspace")) { field_backspace(t, mod); return 1; }
    if (streq(key, "up")) { find_go(t, -1); return 1; }
    if (streq(key, "down")) { find_go(t, 1); return 1; }
    if (mod && c == 'f') { find_open(t, alt); return 1; }
    if (mod && c == 'g') { find_go(t, shift ? -1 : 1); return 1; }
    if (mod && c == 'e') { fq_from_selection(t); return 1; }
    if (mod && alt && c == 'c') { t->f_case = !t->f_case; return 1; }
    if (mod && alt && c == 'w') { t->f_word = !t->f_word; return 1; }
    if (mod && c == 'v') { const char *s = clip_get(); field_append(t, s, strlen(s)); return 1; }
    if (mod) return 1;                                    /* the other Cmd letters do nothing in the bar */
    if (strlen(key) >= 1 && !alt && strcmp(key, "left") && strcmp(key, "right") && strcmp(key, "home") && strcmp(key, "end") && strcmp(key, "pageup") && strcmp(key, "pagedown") && strcmp(key, "delete")) { field_append(t, key, strlen(key)); return 1; }
    return 1;
}
int nvt_key(const char *spec) {
    if (focus_slot < 0 || focus_slot >= NVT_MAX || !T[focus_slot].used) return 0;
    NvTb *t = &T[focus_slot];
    int cmd = 0, alt = 0, shift = 0, ctrl = 0;
    char buf[64]; strncpy(buf, spec, sizeof buf - 1); buf[sizeof buf - 1] = 0;
    char *key = buf;
    for (;;) {
        char *p = strchr(key, '+');
        if (!p || p == key || p[1] == 0) break;          /* "+" itself is a key */
        *p = 0;
        if (streq(key, "cmd") || streq(key, "meta") || streq(key, "super")) cmd = 1;
        else if (streq(key, "alt") || streq(key, "opt") || streq(key, "option")) alt = 1;
        else if (streq(key, "shift")) shift = 1;
        else if (streq(key, "ctrl") || streq(key, "control")) ctrl = 1;
        key = p + 1;
    }
    int ext = shift;
    int mod = cmd || ctrl;
    rows_build(t);
    /* B11: a composition (input method) owns the keys; the find bar owns them while it has the keyboard; Cmd+F / G / E */
    if (t->mk && !mod) return 1;
    if (t->f_open && t->f_in) { int r = fb_key(t, key, shift, alt, mod, cmd); if (r >= 0) return r; }
    if (mod && strlen(key) == 1 && t->cfg.find_bar && nvt_multi(t)) {
        char c = key[0]; if (c >= 'A' && c <= 'Z') c = (char)(c + 32);
        if (c == 'f' && !alt) { find_open(t, 0); return 1; }
        if (c == 'f' && alt) { find_open(t, 1); return 1; }
        if (c == 'g') { find_go(t, shift ? -1 : 1); return 1; }
        if (c == 'e') { fq_from_selection(t); return 1; }
    }
    if (streq(key, "left") || streq(key, "right")) {
        int left = streq(key, "left");
        if (!ext && has_sel(t) && !alt && !mod) { size_t a, b; sel_range(t, &a, &b); move_to(t, left ? a : b, 0, 0); return 1; }
        size_t off;
        if (mod) { int r = row_of(t, t->caret); off = left ? t->rows[r].s : t->rows[r].e; if (!left && r < t->nrows - 1 && t->rows[r + 1].s == t->rows[r].e && off > t->rows[r].s) off = u8prev(t->text, off); }
        else if (alt) off = left ? word_left(t, t->caret) : word_right(t, t->caret);
        else off = left ? cl_prev(t->text, t->len, t->caret) : cl_next(t->text, t->len, t->caret);
        move_to(t, off, ext, 0); return 1;
    }
    if (streq(key, "up") || streq(key, "down")) {
        if (!nvt_multi(t)) { move_to(t, streq(key, "up") ? 0 : t->len, ext, 0); return 1; }
        if (mod) { move_to(t, streq(key, "up") ? 0 : t->len, ext, 0); return 1; }
        move_vert(t, streq(key, "up") ? -1 : 1, ext, 0); return 1;
    }
    if (streq(key, "pageup") || streq(key, "pagedown")) {
        if (nvt_multi(t)) move_vert(t, streq(key, "pageup") ? -1 : 1, ext, 1);
        return 1;
    }
    if (streq(key, "home") || streq(key, "end")) {
        int home = streq(key, "home"); int r = row_of(t, t->caret);
        size_t off;
        if (mod) off = home ? 0 : t->len;
        else { off = home ? t->rows[r].s : t->rows[r].e; if (!home && r < t->nrows - 1 && t->rows[r + 1].s == t->rows[r].e && off > t->rows[r].s) off = u8prev(t->text, off); }
        move_to(t, off, ext, 0); return 1;
    }
    if (streq(key, "backspace") || streq(key, "delete")) {
        if (t->cfg.readonly) return 1;
        int back = streq(key, "backspace");
        size_t a, b;
        if (has_sel(t)) { sel_range(t, &a, &b); edit_begin(t, 0); replace_range(t, a, b, "", 0); }
        else {
            if (back) { if (t->caret == 0) return 1; a = mod ? ({ int r = row_of(t, t->caret); t->rows[r].s < t->caret ? t->rows[r].s : (t->caret ? bs_start(t->text, t->len, t->caret) : 0); }) : alt ? word_left(t, t->caret) : bs_start(t->text, t->len, t->caret); b = t->caret; }
            else { if (t->caret >= t->len) return 1; a = t->caret; b = mod ? ({ int r = row_of(t, t->caret); t->rows[r].e > t->caret ? t->rows[r].e : cl_next(t->text, t->len, t->caret); }) : alt ? word_right(t, t->caret) : cl_next(t->text, t->len, t->caret); }
            edit_begin(t, (mod || alt) ? 0 : back ? 2 : 3);
            replace_range(t, a, b, "", 0);
        }
        t->want_ok = 0; reveal(t); return 1;
    }
    if (streq(key, "enter") || streq(key, "return")) {
        if (!nvt_multi(t)) { t->ev_enter = 1; return 1; }
        if (mod) return 1;
        insert_text(t, "\n", 1, 0); return 1;
    }
    if (streq(key, "tab")) {
        if (!nvt_multi(t) || mod) return 0;
        { int tw = t->cfg.tabw > 0 ? t->cfg.tabw : 4; if (tw > 16) tw = 16; insert_text(t, "                ", (size_t)tw, 1); } return 1;
    }
    if (streq(key, "escape")) {
        if (t->f_open) { find_close(t); return 1; }
        if (t->cfg.search && t->len > 0 && !t->cfg.readonly) { edit_begin(t, 0); replace_range(t, 0, t->len, "", 0); t->want_ok = 0; reveal(t); return 1; }     /* a search field: Esc clears, a second Esc leaves */
        focus_slot = -1; t->drag = 0; return 1;
    }
    if (mod && strlen(key) == 1) {
        char c = key[0]; if (c >= 'A' && c <= 'Z') c = (char)(c + 32);
        if (c == 'a') { t->anchor = 0; t->caret = t->len; t->last_edit = 0; t->want_ok = 0; reveal(t); return 1; }
        if (c == 'c') { do_copy(t, 0); return 1; }
        if (c == 'x') { do_copy(t, 1); return 1; }
        if (c == 'v') { const char *s = clip_get(); insert_text(t, s, strlen(s), 0); return 1; }
        if (c == 'z') { do_undo(t, shift); return 1; }
        if (c == 'y') { do_undo(t, 1); return 1; }
        return 0;                                       /* other Cmd letters belong to the app (Cmd+Q ..), and never become text */
    }
    if (strlen(key) >= 1 && !mod && !alt) { insert_text(t, key, strlen(key), 1); return 1; }   /* a plain letter in a script: "key a" */
    return 0;
}

void nvt_type(const char *utf8) {
    if (focus_slot < 0 || !utf8) return;
    NvTb *t = &T[focus_slot]; if (!t->used) return;
    if (t->f_open && t->f_in) { field_append(t, utf8, strlen(utf8)); return; }
    /* the private-use letters of the function keys (macOS sends U+F700..U+F8FF for arrows) and control letters are not text */
    char *tmp = (char *)malloc(strlen(utf8) + 1); size_t m = 0, n = strlen(utf8);
    for (size_t i = 0; i < n; ) {
        long cp = u8cp(utf8, n, i); int l = u8len((unsigned char)utf8[i]); if (i + (size_t)l > n) l = (int)(n - i);
        if (!((cp >= 0xF700 && cp <= 0xF8FF) || (cp < 0x20 && cp != '\n' && cp != '\r' && cp != '\t') || cp == 0x7F)) { memcpy(tmp + m, utf8 + i, (size_t)l); m += (size_t)l; }
        i += (size_t)l;
    }
    tmp[m] = 0;
    if (m) insert_text(t, tmp, m, 1);
    free(tmp);
}

/* ---------------------------------------------------------------- mouse and wheel */
int nvt_hit(double x, double y) {
    for (int fi = nslot_frame - 1; fi >= 0; fi--) {
        int i = fslot[fi];
        const NvTb *t = &T[i];
        if (t->used && x >= t->bx && x < t->bx + t->bw && y >= t->by && y < t->by + t->bh) return i;
    }
    return -1;
}
static size_t off_at(NvTb *t, double x, double y) {
    rows_build(t);
    double lh = nvt_lh(t);
    double rx = x - (t->bx + t->cfg.pad + gutter_of(t) + left_in(t)) + t->sx, ry = y - (t->by + t->cfg.pad + top_in(t)) + t->sy;
    int r = nvt_multi(t) ? (int)floor(ry / lh) : 0;
    if (r < 0) r = 0;
    if (r >= t->nrows) r = t->nrows - 1;
    return off_in_row(t, r, rx);
}
static void select_word(NvTb *t, size_t off, size_t *a, size_t *b) {
    size_t s = off, e = off;
    if (off < t->len) {
        int c = cls(u8cp(t->text, t->len, off));
        while (s > 0 && cls(u8cp(t->text, t->len, u8prev(t->text, s))) == c) s = u8prev(t->text, s);
        while (e < t->len && cls(u8cp(t->text, t->len, e)) == c) e = u8next(t->text, t->len, e);
    }
    *a = s; *b = e;
}
static void select_line(NvTb *t, size_t off, size_t *a, size_t *b) {
    size_t s = off, e = off;
    while (s > 0 && t->text[s - 1] != '\n') s--;
    while (e < t->len && t->text[e] != '\n') e++;
    *a = s; *b = e < t->len ? e + 1 : e;
}
void nvt_mouse(int phase, double x, double y, int clicks, int shift) {
    if (phase == 0) {
        int s = nvt_hit(x, y);
        if (s < 0) {
            /* B11: a click on a Button / a shape does not take the keyboard (and the selection) from the box: the toolbar keeps the selection (UI_GAPS A7) */
            if (focus_slot >= 0 && keep_hook && keep_hook(x, y)) return;
            if (focus_slot >= 0) T[focus_slot].mk = 0;
            focus_slot = -1; return;
        }
        NvTb *t = &T[s]; focus_slot = s; t->mk = 0;
        if (t->cfg.search && t->len > 0 && !t->cfg.readonly && x >= t->bx + t->bw - 24) { edit_begin(t, 0); replace_range(t, 0, t->len, "", 0); t->want_ok = 0; reveal(t); return; }     /* the clear x of a search field */
        if (t->cfg.eye && t->cfg.secret && x >= t->bx + t->bw - 26) { t->reveal = !t->reveal; rows_dirty(t); return; }                                                                    /* the eye of a secret field */
        if (t->f_open && nvt_multi(t) && y < t->by + top_in(t)) { fb_click(t, x, y); return; }
        t->f_in = 0;
        size_t off = off_at(t, x, y);
        t->drag = 1; t->click_mode = clicks >= 3 ? 3 : clicks == 2 ? 2 : 1; t->last_edit = 0; t->want_ok = 0;
        if (t->click_mode == 2) { select_word(t, off, &t->drag_lo, &t->drag_hi); t->anchor = t->drag_lo; t->caret = t->drag_hi; }
        else if (t->click_mode == 3) { select_line(t, off, &t->drag_lo, &t->drag_hi); t->anchor = t->drag_lo; t->caret = t->drag_hi; }
        else { t->caret = off; if (!shift) t->anchor = off; }
        reveal(t);
    } else if (phase == 1) {
        if (focus_slot < 0) return;
        NvTb *t = &T[focus_slot]; if (!t->drag) return;
        size_t off = off_at(t, x, y);
        if (t->click_mode == 1) t->caret = off;
        else {
            size_t a, b;
            if (t->click_mode == 2) select_word(t, off, &a, &b); else select_line(t, off, &a, &b);
            if (a < t->drag_lo) { t->anchor = t->drag_hi; t->caret = a; } else { t->anchor = t->drag_lo; t->caret = b > t->drag_hi ? b : t->drag_hi; }
        }
        t->want_ok = 0; reveal(t);
    } else {
        for (int i = 0; i < NVT_MAX; i++) T[i].drag = 0;
    }
}
void nvt_scroll(double x, double y, double dx, double dy) {
    int s = nvt_hit(x, y); if (s < 0) return;
    NvTb *t = &T[s]; rows_build(t);
    double lh = nvt_lh(t);
    if (nvt_multi(t)) { double maxy = t->nrows * lh - room_h(t); if (maxy < 0) maxy = 0; t->sy -= dy; if (t->sy < 0) t->sy = 0; if (t->sy > maxy) t->sy = maxy; }
    if (!nvt_wrap_on(t)) {
        double maxw = 0; for (int r = 0; r < t->nrows; r++) { double w = M(t, t->text + t->rows[r].s, t->rows[r].e - t->rows[r].s); if (w > maxw) maxw = w; }
        double maxx = maxw - room_w(t) + 2; if (maxx < 0) maxx = 0;
        t->sx -= dx; if (t->sx < 0) t->sx = 0; if (t->sx > maxx) t->sx = maxx;
    }
}
int  nvt_dragging(void) { for (int i = 0; i < NVT_MAX; i++) if (T[i].used && T[i].drag) return 1; return 0; }
int  nvt_focus_slot(void) { return focus_slot; }
void nvt_set_keep_hook(int (*hook)(double x, double y)) { keep_hook = hook; }
void nvt_set_focus(int slot) { focus_slot = (slot >= 0 && slot < NVT_MAX && T[slot].used) ? slot : -1; }

/* ---------------------------------------------------------------- the frame and the program's calls */
void nvt_begin_frame(void) { nslots_prev = nslot_frame; nslot_frame = 0; un_count = 0; memset(infr, 0, sizeof infr); }
int  nvt_slots(void) { return nslot_frame; }
/* the box of a frame is known by its id "name" when it has one, else by its place among the boxes WITHOUT an id (the n-th such box) (B16, B7 question 1) */
int  nvt_new_slot_id(const char *id) {
    if (nslot_frame >= NVT_MAX) return -1;
    int s = -1;
    if (id && *id) {
        for (int i = 0; i < NVT_MAX; i++) if (T[i].used && tname[i] && !strcmp(tname[i], id)) { s = i; break; }
        if (s >= 0 && infr[s]) return -2;                                     /* the same id twice in one frame */
    } else {
        int ord = un_count++;
        for (int i = 0; i < NVT_MAX; i++) if (T[i].used && !tname[i] && tord[i] == ord) { s = i; break; }
    }
    if (s < 0) {
        for (int i = 0; i < NVT_MAX; i++) if (!T[i].used) { s = i; break; }
        if (s < 0) return -1;
        memset(&T[s], 0, sizeof T[s]); T[s].used = 1; T[s].text = (char *)calloc(1, 1); T[s].cap = 1;
        if (id && *id) tname[s] = strdup(id); else tord[s] = un_count - 1;
    }
    infr[s] = 1; fslot[nslot_frame++] = s;
    return s;
}
int  nvt_new_slot(void) { return nvt_new_slot_id(NULL); }
const char *nvt_slot_id(int slot) { return (slot >= 0 && slot < NVT_MAX) ? tname[slot] : NULL; }
/* Tab / Shift+Tab: the keyboard goes to the next / previous TextBox of the frame (the order they are written in).  1 = it moved. */
int  nvt_focus_next(int dir) {
    if (nslot_frame == 0) return 0;
    int pos = -1;
    for (int i = 0; i < nslot_frame; i++) if (fslot[i] == focus_slot) pos = i;
    int np = pos < 0 ? (dir > 0 ? 0 : nslot_frame - 1) : (pos + dir + nslot_frame) % nslot_frame;
    if (pos >= 0 && nslot_frame == 1) return 0;
    for (int tries = 0; tries < nslot_frame && T[fslot[np]].cfg.label; tries++) np = (np + dir + nslot_frame) % nslot_frame;      /* a selectable Text is not a stop of Tab */
    if (T[fslot[np]].cfg.label) return 0;
    focus_slot = fslot[np];
    T[focus_slot].drag = 0;
    return 1;
}
void nvt_cfg(int slot, const NvTbCfg *c) {
    if (slot < 0 || slot >= NVT_MAX) return;
    NvTb *t = &T[slot];
    char *h = c->hint ? strdup(c->hint) : NULL;
    free(t->hint); t->hint = h;
    int pw = c->password || c->secret;
    int changed_look = t->cfg.fs != c->fs || t->cfg.wrap != c->wrap || t->cfg.linenos != c->linenos || t->cfg.pad != c->pad || t->cfg.lines != c->lines || t->cfg.mono != c->mono || t->cfg.password != pw
                       || t->cfg.search != c->search || t->cfg.eye != c->eye;
    NvTbCfg keep = *c;
    t->cfg = *c; t->cfg.hint = t->hint; t->cfg.password = pw;
    t->cfg.find_text = t->cfg.repl_text = t->cfg.spans = NULL;
    if (changed_look) rows_dirty(t);
    /* B11: what the program says about find / replace / colours (a new value replaces what the person typed; the same value does not) */
    if (!t->f_init) { t->f_init = 1; t->f_case = c->find_case; t->f_word = c->find_word; }
    if (keep.find_text) {
        if (!t->f_prog_txt || strcmp(t->f_prog_txt, keep.find_text)) { free(t->f_prog_txt); t->f_prog_txt = strdup(keep.find_text); fq_set(t, keep.find_text); }
        t->f_prog = 1;
    } else if (t->f_prog_txt) { free(t->f_prog_txt); t->f_prog_txt = NULL; t->f_prog = 0; }
    if (keep.repl_text) {
        if (!t->r_prog_txt || strcmp(t->r_prog_txt, keep.repl_text)) { free(t->r_prog_txt); t->r_prog_txt = strdup(keep.repl_text); fr_set(t, keep.repl_text); }
    }
    if (keep.spans) { if (!t->usp_src || strcmp(t->usp_src, keep.spans)) { free(t->usp_src); t->usp_src = strdup(keep.spans); usp_parse(t, t->usp_src); } }
    else if (t->usp_src) { free(t->usp_src); t->usp_src = NULL; t->nusp = 0; }
    if (!c->find_bar && t->f_open) find_close(t);
    if (!c->eye || !c->secret) t->reveal = 0;
    if (undo_cap(t) <= 0) { stack_clear(t->undo, &t->nundo); stack_clear(t->redo, &t->nredo); }
    if (c->focus_req && !t->made) { focus_slot = slot; }
    t->made = 1;
}
void nvt_geom(int slot, double x, double y, double w, double h) {
    if (slot < 0 || slot >= NVT_MAX) return;
    NvTb *t = &T[slot];
    if (t->bw != w || t->bh != h) rows_dirty(t);
    t->bx = x; t->by = y; t->bw = w; t->bh = h;
}
void nvt_clear_events(void) { for (int i = 0; i < NVT_MAX; i++) T[i].ev_enter = 0; }
int  nvt_pending(int slot) { return slot >= 0 && slot < NVT_MAX && T[slot].used && T[slot].pending; }
char *nvt_take(int slot) {
    if (slot < 0 || slot >= NVT_MAX || !T[slot].used) return strdup("");
    NvTb *t = &T[slot]; t->pending = 0;
    char *r = (char *)malloc(t->len + 1); memcpy(r, t->text, t->len); r[t->len] = 0; return r;
}
void nvt_put(int slot, const char *s) {
    if (slot < 0 || slot >= NVT_MAX || !T[slot].used || !s) return;
    NvTb *t = &T[slot];
    size_t n = strlen(s);
    if (n == t->len && memcmp(s, t->text, n) == 0) return;
    int first = t->len == 0 && t->caret == 0;
    set_text(t, s, n);
    t->caret = first ? n : (t->caret > n ? n : t->caret); t->anchor = t->caret;
    while (t->caret > 0 && t->caret < t->len && ((unsigned char)t->text[t->caret] & 0xC0) == 0x80) t->caret--;
    t->anchor = t->caret; t->last_edit = 0; rows_dirty(t);
}
int  nvt_entered(int slot) { if (slot < 0 || slot >= NVT_MAX) return 0; int e = T[slot].ev_enter; T[slot].ev_enter = 0; return e; }
int  nvt_focused(int slot) { return slot >= 0 && slot == focus_slot; }
void nvt_note(int slot, int ch, int en) { if (slot >= 0 && slot < NVT_MAX) { T[slot].seen_changed = ch; T[slot].seen_entered = en; } }

/* ---------------------------------------------------------------- drawing */
int nvt_view(int slot, NvTbView *v) {
    if (slot < 0 || slot >= NVT_MAX || !infr[slot] || !T[slot].used) return 0;
    NvTb *t = &T[slot]; rows_build(t);
    memset(v, 0, sizeof *v);
    v->bx = t->bx; v->by = t->by; v->bw = t->bw; v->bh = t->bh;
    v->gutter = gutter_of(t); v->cx = t->bx + t->cfg.pad + v->gutter + left_in(t); v->cy = t->by + t->cfg.pad + top_in(t); v->cw = room_w(t); v->ch = room_h(t);
    v->top = top_in(t); v->left_inset = left_in(t); v->right_inset = right_in(t);
    v->search = t->cfg.search; v->secret = t->cfg.secret; v->eye = t->cfg.eye; v->revealed = t->reveal; v->has_clear = t->cfg.search && t->len > 0;
    v->label = t->cfg.label;
    if (t->mk) { v->marked = 1; v->marked_s = t->mk_s; v->marked_e = t->mk_e; }
    if (find_on(t)) { find_refresh(t); v->nmatches = t->nm; v->cur_match = find_cur(t); } else v->cur_match = -1;
    v->fs = nvt_fs(t); v->lh = nvt_lh(t); v->sx = t->sx; v->sy = t->sy;
    v->mono = t->cfg.mono; v->password = masked(t); v->focused = slot == focus_slot; v->linenos = t->cfg.linenos; v->readonly = t->cfg.readonly; v->multi = nvt_multi(t);
    v->text = t->text; v->len = t->len; v->caret = t->caret; v->anchor = t->anchor; v->nrows = t->nrows; v->caret_row = row_of(t, t->caret);
    v->hint = t->hint; v->changed = t->seen_changed; v->entered = t->seen_entered;
    return 1;
}
int nvt_find_match(int slot, int i, size_t *s, size_t *e) {
    if (slot < 0 || slot >= NVT_MAX || !T[slot].used) return 0;
    NvTb *t = &T[slot]; if (!find_on(t)) return 0;
    find_refresh(t);
    if (i < 0 || i >= t->nm) return 0;
    *s = t->mS[i]; *e = t->mE[i]; return 1;
}
int nvt_findbar_view(int slot, NvFindView *f) {
    if (slot < 0 || slot >= NVT_MAX || !T[slot].used || !T[slot].f_open || !infr[slot]) return 0;
    NvTb *t = &T[slot]; fb_layout(t, f);
    find_refresh(t); f->count = t->nm; f->index = find_cur(t) + 1;
    return 1;
}
void nvt_content_size(int slot, double *w, double *h) {                  /* a label: the size of its text, not wrapped */
    *w = *h = 0;
    if (slot < 0 || slot >= NVT_MAX || !T[slot].used) return;
    NvTb *t = &T[slot]; rows_dirty(t); rows_build(t);
    double mw = 0; for (int r = 0; r < t->nrows; r++) { double x = M(t, t->text + t->rows[r].s, t->rows[r].e - t->rows[r].s); if (x > mw) mw = x; }
    *w = mw; *h = t->nrows * nvt_lh(t);
}
int nvt_row(int slot, int r, size_t *s, size_t *e) {
    if (slot < 0 || slot >= NVT_MAX || !T[slot].used) return 0;
    NvTb *t = &T[slot]; rows_build(t);
    if (r < 0 || r >= t->nrows) return 0;
    *s = t->rows[r].s; *e = t->rows[r].e; return 1;
}
double nvt_width(int slot, size_t from, size_t to) {
    if (slot < 0 || slot >= NVT_MAX || !T[slot].used || to < from) return 0;
    NvTb *t = &T[slot]; if (to > t->len) to = t->len;
    return M(t, t->text + from, to - from);
}
double nvt_caret_x(int slot, int *row) {
    NvTb *t = &T[slot]; rows_build(t);
    int r = row_of(t, t->caret); if (row) *row = r;
    return x_of(t, t->caret);
}

/* ---------------------------------------------------------------- the dump (NV_WIN_DUMP) */
static void dump_str(FILE *o, const char *s, size_t n, size_t max) {
    fputc('"', o);
    for (size_t i = 0; i < n && i < max; i++) {
        unsigned char c = (unsigned char)s[i];
        if (c == '\n') fputs("\\n", o); else if (c == '\t') fputs("\\t", o); else if (c == '"') fputs("\\\"", o); else if (c == '\\') fputs("\\\\", o); else fputc(c, o);
    }
    if (n > max) fputs("...", o);
    fputc('"', o);
}
static void dnum(FILE *o, double v) { long x = (long)(v * 100.0 + (v < 0 ? -0.5 : 0.5)); if (x % 100 == 0) fprintf(o, "%ld", x / 100); else fprintf(o, "%ld.%02ld", x / 100, (x < 0 ? -x : x) % 100); }
void nvt_dump(FILE *o, int slot, int boxno) {
    (void)boxno;
    if (slot < 0 || slot >= NVT_MAX || !T[slot].used) return;
    NvTb *t = &T[slot]; rows_build(t);
    size_t letters = u8count(t->text, t->len);
    if (masked(t)) { fprintf(o, "  text: shown as %lu dots (%lu letters)\n", (unsigned long)ncl(t->text, t->len), (unsigned long)letters); }
    else { fprintf(o, "  text: "); dump_str(o, t->text, t->len, 80); fprintf(o, " (%lu letters, %d line%s)\n", (unsigned long)letters, nlines_of(t), nlines_of(t) == 1 ? "" : "s"); }
    if (t->hint) { fprintf(o, "  hint: "); dump_str(o, t->hint, strlen(t->hint), 80); fprintf(o, "\n"); }
    fprintf(o, "  box: ");
    if (!nvt_multi(t)) fprintf(o, "one line"); else if (t->cfg.lines < 0) fprintf(o, "many lines, fills the room"); else fprintf(o, "many lines, %d rows high", t->cfg.lines);
    fprintf(o, ", wrap %s", nvt_wrap_on(t) ? "on" : "off");
    if (t->cfg.linenos) { fprintf(o, ", line numbers (gutter "); dnum(o, gutter_of(t)); fprintf(o, ")"); }
    if (t->cfg.mono) fprintf(o, ", mono");
    if (t->cfg.secret) fprintf(o, ", secret"); else if (t->cfg.password) fprintf(o, ", password");
    if (t->cfg.search) fprintf(o, ", search");
    if (t->cfg.label) fprintf(o, ", label");
    if (t->cfg.readonly) fprintf(o, ", read only");
    if (t->cfg.charlimit > 0) fprintf(o, ", char limit %ld", t->cfg.charlimit);
    fprintf(o, "\n  font size: "); dnum(o, nvt_fs(t)); fprintf(o, ", padding: "); dnum(o, t->cfg.pad); fprintf(o, "\n");
    int r = row_of(t, t->caret);
    fprintf(o, "  caret: line %d, column %lu", (int)(1 + ({ int n = 0; for (size_t i = 0; i < t->caret; i++) if (t->text[i] == '\n') n++; n; })),
            (unsigned long)(1 + u8count(t->text + ({ size_t s = t->caret; while (s > 0 && t->text[s - 1] != '\n') s--; s; }), t->caret - ({ size_t s2 = t->caret; while (s2 > 0 && t->text[s2 - 1] != '\n') s2--; s2; }))));
    fprintf(o, " (offset %lu, row %d)\n", (unsigned long)t->caret, r + 1);
    if (has_sel(t)) { size_t a, b; sel_range(t, &a, &b); fprintf(o, "  selection: "); dump_str(o, t->text + a, b - a, 80); fprintf(o, " (offset %lu to %lu)\n", (unsigned long)a, (unsigned long)b); }
    else fprintf(o, "  selection: none\n");
    if (nvt_multi(t)) fprintf(o, "  rows: %d\n", t->nrows);
    if (t->sx > 0.005 || t->sy > 0.005) { fprintf(o, "  scroll: x "); dnum(o, t->sx); fprintf(o, " y "); dnum(o, t->sy); fprintf(o, "\n"); }
    if (tname[slot]) fprintf(o, "  id: \"%s\"\n", tname[slot]);
    if (slot == focus_slot) fprintf(o, "  focused: yes\n");
    if (t->seen_changed) fprintf(o, "  changed: yes\n");
    if (t->seen_entered) fprintf(o, "  entered: yes\n");
    /* B11: only what is used is printed (the older dumps stay the same) */
    if (t->cfg.search) fprintf(o, "  search field: magnifier on the left, clear x on the right (%s), Esc clears the text first\n", t->len > 0 ? "shown" : "hidden, there is no text");
    if (t->cfg.secret) fprintf(o, "  secret field: dots, copy / cut do nothing, no undo history%s%s\n", t->cfg.eye ? ", eye button" : "", t->cfg.eye ? (t->reveal ? " (letters shown)" : " (letters hidden)") : "");
    if (t->cfg.syntax) {
        static const char *lang[] = { "none", "niv", "rust", "c", "python", "json", "markdown" };
        syn_build(t);
        fprintf(o, "  syntax: %s, %d tokens\n", lang[t->cfg.syntax], t->ntok);
        int cnt[NVT_KINDS]; memset(cnt, 0, sizeof cnt); for (int i = 0; i < t->ntok; i++) cnt[t->tok[i].kind]++;
        fprintf(o, "  token kinds:"); for (int k = 1; k < NVT_KINDS; k++) if (cnt[k]) fprintf(o, " %s %d", kind_names[k], cnt[k]); fprintf(o, "\n");
        fprintf(o, "  colors:");
        for (int i = 0; i < t->ntok && i < 16; i++) { fprintf(o, " %s ", kind_names[t->tok[i].kind]); dump_str(o, t->text + t->tok[i].s, t->tok[i].e - t->tok[i].s, 14); fprintf(o, ";"); }
        if (t->ntok > 16) fprintf(o, " ... (%d more)", t->ntok - 16);
        fprintf(o, "\n");
    }
    if (t->nusp) {
        fprintf(o, "  program colors: %d spans:", t->nusp);
        for (int i = 0; i < t->nusp && i < 12; i++) { fprintf(o, " %lu-%lu ", (unsigned long)t->usp[i].s, (unsigned long)t->usp[i].e); if (t->usp[i].rgb >= 0) fprintf(o, "#%06X", t->usp[i].rgb); else fprintf(o, "%s", kind_names[t->usp[i].kind]); fprintf(o, ";"); }
        fprintf(o, "\n");
    }
    if (t->cfg.find_bar || t->f_open || t->f_prog) {
        find_refresh(t);
        fprintf(o, "  find: %s", t->cfg.find_bar ? (t->f_open ? "bar open" : "bar closed (Cmd+F opens it)") : "no bar");
        if (find_on(t)) { fprintf(o, ", text "); dump_str(o, t->fq, strlen(t->fq), 40); fprintf(o, ", %d match%s", t->nm, t->nm == 1 ? "" : "es"); int c = find_cur(t); if (c >= 0) fprintf(o, ", current %d", c + 1); }
        fprintf(o, ", case %s, whole word %s", t->f_case ? "on" : "off", t->f_word ? "on" : "off");
        if (t->f_open) { fprintf(o, ", keys go to the %s", t->f_in ? (t->f_field ? "replace field" : "find field") : "text"); if (t->f_row) { fprintf(o, ", replace with "); dump_str(o, t->fr ? t->fr : "", t->fr ? strlen(t->fr) : 0, 40); } }
        fprintf(o, "\n");
    }
    if (t->mk) { fprintf(o, "  marked text (composition): "); dump_str(o, t->text + t->mk_s, t->mk_e - t->mk_s, 40); fprintf(o, "\n"); }
    if (t->cfg.undo_limit >= 0) fprintf(o, "  undo limit: %d\n", t->cfg.undo_limit);
    if (t->cfg.tabw > 0) fprintf(o, "  tab: %d spaces\n", t->cfg.tabw);
    fprintf(o, "  undo steps: %d, redo steps: %d\n", t->nundo, t->nredo);
}

/* ---------------------------------------------------------------- the test script (NV_WIN_TEXT) */
/*  NV_WIN_TEXT="1: type hello | key shift+left | key cmd+c ; 2: click 20,5"   (box numbers as in the dump, from 1; ';' between boxes, '|' between steps)
    steps: type TEXT, key SPEC, click X,Y, dblclick X,Y, tripleclick X,Y, shiftclick X,Y, drag X1,Y1,X2,Y2 (X, Y from the top left of the box), clip TEXT, focus, blur, scroll DX,DY
    in TEXT:  \n = a new line,  \p = |,  \s = ;,  \\ = \ .  NV_WIN_TEXT is applied at the start of frame 2, NV_WIN_TEXT3 at frame 3, and so on. */
static void unescape(char *s) {
    char *w = s;
    for (char *r = s; *r; r++) {
        if (*r == '\\' && r[1]) { r++; *w++ = *r == 'n' ? '\n' : *r == 'p' ? '|' : *r == 's' ? ';' : *r == 't' ? '\t' : *r; }
        else *w++ = *r;
    }
    *w = 0;
}
static char *trim(char *s) { while (*s == ' ') s++; char *e = s + strlen(s); while (e > s && e[-1] == ' ') *--e = 0; return s; }
static int nums(const char *s, double *v, int n) { int k = 0; const char *p = s; while (k < n) { char *end; double d = strtod(p, &end); if (end == p) break; v[k++] = d; p = end; while (*p == ',' || *p == ' ') p++; } return k; }
static const char *CMD_NAMES[] = { "", "undo", "redo", "can_undo", "can_redo", "undo_clear", "select_all", "copy", "cut", "paste", "select", "caret_to", "focus", "blur", "find_next", "find_prev", "find_count", "find_index",
    "find_open", "find_close", "replace_one", "replace_all", "selection_length", "caret_letters", "line", "column", "line_count", "length", "has_selection", "is_focused", "reveal", "marked_active", "go_to_line", "", "find_case", "find_word", "bar_open", "row" };
static void script_cmd(int slot, char *arg) {
    char *sp = strchr(arg, ' '); long a = 0, b = 0; if (sp) { *sp++ = 0; char *e; a = strtol(sp, &e, 10); while (*e == ' ' || *e == ',') e++; b = strtol(e, NULL, 10); }
    for (int i = 1; i < (int)(sizeof CMD_NAMES / sizeof *CMD_NAMES); i++) if (CMD_NAMES[i][0] && !strcmp(arg, CMD_NAMES[i])) { long r = nvt_cmd(slot, i, a, b); printf("cmd %s = %ld\n", arg, r); fflush(stdout); return; }
    if (!strcmp(arg, "clipboard_has_text")) { printf("cmd clipboard_has_text = %ld\n", nvt_cmd(-1, 101, 0, 0)); return; }
    if (!strcmp(arg, "clipboard_clear")) { nvt_cmd(-1, 102, 0, 0); printf("cmd clipboard_clear = 1\n"); return; }
    fflush(stdout); fprintf(stderr, "NV_WIN_TEXT: '%s' is not a cmd\n", arg);
}
static void script_cmds(int slot, char *arg) {
    char *sp = strchr(arg, ' '); const char *v = ""; if (sp) { *sp++ = 0; v = sp; }
    char *a = strdup(v); unescape(a);
    long r = 0;
    if (!strcmp(arg, "insert")) r = nvt_cmds(slot, 1, a);
    else if (!strcmp(arg, "find_query")) r = nvt_cmds(slot, 2, a);
    else if (!strcmp(arg, "replace_with")) r = nvt_cmds(slot, 3, a);
    else if (!strcmp(arg, "clipboard_set")) r = nvt_cmds(-1, 100, a);
    else { fflush(stdout); fprintf(stderr, "NV_WIN_TEXT: '%s' is not a cmds\n", arg); free(a); return; }
    printf("cmds %s = %ld\n", arg, r); fflush(stdout); free(a);
}
static void script_get(int slot, char *arg) {
    int code = !strcmp(arg, "selected_text") ? 1 : !strcmp(arg, "find_query") ? 2 : !strcmp(arg, "replace_with") ? 3 : !strcmp(arg, "line_text") ? 4 : !strcmp(arg, "word_at_caret") ? 5 : 0;
    char *r = NULL;
    if (!strcmp(arg, "clipboard_text")) r = nvt_get(-1, 100); else if (code) r = nvt_get(slot, code);
    if (!r) { fflush(stdout); fprintf(stderr, "NV_WIN_TEXT: '%s' is not a get\n", arg); return; }
    printf("get %s = ", arg); dump_str(stdout, r, strlen(r), 200); printf("\n"); fflush(stdout); free(r);
}
static void script_barclick(NvTb *t, char *name) {
    NvFindView f; fb_layout(t, &f); const double *r = NULL; double q[4];
    if (!strcmp(name, "prev")) r = f.bprev; else if (!strcmp(name, "next")) r = f.bnext; else if (!strcmp(name, "close")) r = f.bclose; else if (!strcmp(name, "case")) r = f.bcase; else if (!strcmp(name, "word")) r = f.bword;
    else if (!strcmp(name, "replace")) r = f.brepl; else if (!strcmp(name, "replace_all")) r = f.breplall;
    else if (!strcmp(name, "find_field")) { q[0] = f.qx; q[1] = f.qy; q[2] = f.qw; q[3] = f.qh; r = q; }
    else if (!strcmp(name, "replace_field")) { q[0] = f.rx; q[1] = f.ry; q[2] = f.rw; q[3] = f.rh; r = q; }
    if (!r || !t->f_open) { fflush(stdout); fprintf(stderr, "NV_WIN_TEXT: barclick '%s' (the bar is closed or the name is wrong)\n", name); return; }
    nvt_mouse(0, r[0] + r[2] / 2, r[1] + r[3] / 2, 1, 0); nvt_mouse(2, 0, 0, 0, 0);
}
void nvt_script_apply(int frame) {
    extern char nvb_env_sfx[16];
    char name[48]; if (frame == 2) snprintf(name, sizeof name, "NV_WIN_TEXT%s", nvb_env_sfx); else snprintf(name, sizeof name, "NV_WIN_TEXT%d%s", frame, nvb_env_sfx);
    const char *e = getenv(name); if (!e || !*e) return;
    char *all = strdup(e), *sp1 = NULL;
    for (char *sec = strtok_r(all, ";", &sp1); sec; sec = strtok_r(NULL, ";", &sp1)) {
        char *colon = strchr(sec, ':'); if (!colon) continue;
        *colon = 0; int box = atoi(sec); int slot = box - 1;
        if (slot < 0 || slot >= nslot_frame) { fflush(stdout); fprintf(stderr, "NV_WIN_TEXT: there is no TextBox %d\n", box); continue; }
        char *sp2 = NULL; int first = 1;
        for (char *st = strtok_r(colon + 1, "|", &sp2); st; st = strtok_r(NULL, "|", &sp2)) {
            st = trim(st);
            char *arg = strchr(st, ' '); if (arg) { *arg++ = 0; } else arg = st + strlen(st);
            NvTb *t = &T[fslot[slot]]; double v[4]; int fsl = fslot[slot];
            if (first) { first = 0; if (strcmp(st, "blur") != 0) focus_slot = fsl; }
            if (!strcmp(st, "type")) { char *a = strdup(arg); unescape(a); nvt_type(a); free(a); }
            else if (!strcmp(st, "key")) nvt_key(trim(arg));
            else if (!strcmp(st, "clip")) { char *a = strdup(arg); unescape(a); clip_set(a); free(a); }
            else if (!strcmp(st, "mark")) { char *a = strdup(arg); unescape(a); nvt_marked_set(a, strlen(a), 0); free(a); }
            else if (!strcmp(st, "commit")) { char *a = strdup(arg); unescape(a); nvt_marked_commit(a); free(a); }
            else if (!strcmp(st, "unmark")) nvt_marked_unmark();
            else if (!strcmp(st, "windowclick") || !strcmp(st, "windowdblclick")) { if (nums(arg, v, 2) == 2) { nvt_mouse(0, v[0], v[1], !strcmp(st, "windowdblclick") ? 2 : 1, 0); nvt_mouse(2, 0, 0, 0, 0); } }
            else if (!strcmp(st, "barclick")) { script_barclick(t, trim(arg)); }
            else if (!strcmp(st, "cmd")) { script_cmd(fsl, trim(arg)); }
            else if (!strcmp(st, "cmds")) { script_cmds(fsl, trim(arg)); }
            else if (!strcmp(st, "get")) { script_get(fsl, trim(arg)); }
            else if (!strcmp(st, "focus")) focus_slot = fsl;
            else if (!strcmp(st, "blur")) focus_slot = -1;
            else if (!strcmp(st, "scroll")) { if (nums(arg, v, 2) == 2) nvt_scroll(t->bx + 1, t->by + 1, v[0], v[1]); }
            else if (!strcmp(st, "click") || !strcmp(st, "dblclick") || !strcmp(st, "tripleclick") || !strcmp(st, "shiftclick")) {
                if (nums(arg, v, 2) == 2) { int cl = !strcmp(st, "dblclick") ? 2 : !strcmp(st, "tripleclick") ? 3 : 1; nvt_mouse(0, t->bx + v[0], t->by + v[1], cl, !strcmp(st, "shiftclick")); nvt_mouse(2, 0, 0, 0, 0); }
            }
            else if (!strcmp(st, "drag")) {
                if (nums(arg, v, 4) == 4) { nvt_mouse(0, t->bx + v[0], t->by + v[1], 1, 0); nvt_mouse(1, t->bx + v[2], t->by + v[3], 1, 0); nvt_mouse(2, 0, 0, 0, 0); }
            }
            else { fflush(stdout); fprintf(stderr, "NV_WIN_TEXT: '%s' is not a step (type, key, click, dblclick, tripleclick, shiftclick, drag, clip, focus, blur, scroll, mark, commit, unmark, windowclick, barclick, cmd, cmds, get)\n", st); }
        }
    }
    free(all);
}

/* B9 (many windows): the text boxes (slots, focus) of one window are its own; nvwin_core.c swaps this state when a window is entered. */
size_t nvt_ctx_size(void) { return sizeof T + 3 * sizeof(int); }
void nvt_ctx_save(void *d) { memcpy(d, T, sizeof T); int *q = (int *)((char *)d + sizeof T); q[0] = nslot_frame; q[1] = nslots_prev; q[2] = focus_slot; }
void nvt_ctx_load(const void *s) { memcpy(T, s, sizeof T); const int *q = (const int *)((const char *)s + sizeof T); nslot_frame = q[0]; nslots_prev = q[1]; focus_slot = q[2]; }
