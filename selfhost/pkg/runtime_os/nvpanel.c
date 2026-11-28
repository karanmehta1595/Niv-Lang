/* nvpanel.c - the panels of the window (B2a): the specs filled by the calls that nivc writes for  nivui { panel(..) }  (libs/ui/panel.niv),
   the layout (where each panel goes) and the text for NV_WIN_DUMP.  Plain C, no system header besides libc.                              */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "nvpanel.h"

NvPanel nvp_panels[NVP_MAX];

static NvPanel *nvp_get(long h) { return (h >= 0 && h < NVP_MAX && nvp_panels[h].used) ? &nvp_panels[h] : NULL; }

long nv_pnl_new(long kind, long side) {
    for (long i = 0; i < NVP_MAX; i++) {
        if (!nvp_panels[i].used) {
            NvPanel *p = &nvp_panels[i];
            memset(p, 0, sizeof *p);
            p->used = 1; p->kind = (int)kind; p->side = (int)side; p->open = 1; p->visible = 1; p->parent = -1;
            p->fixed = p->rmin = p->rmax = p->cur = -1; p->frame = -1; p->opacity = -1;
            for (int k = 0; k < 4; k++) { p->stroke[k] = -1; p->pad[k] = -1; }
            return i;
        }
    }
    fprintf(stderr, "nivui: too many panels in one program (%d)\n", NVP_MAX);
    exit(1);
}

/* Panel(..) inside the show { } of another panel (BOARD cq): the parent is a panel made before it (its number is smaller), and a plain Panel (an OutPanel
   cannot hold one: nivc says so).  A bad number is ignored. */
long nv_pnl_parent(long h, long parent) {
    NvPanel *p = nvp_get(h), *q = nvp_get(parent);
    if (p && q && parent < h && q->kind == 0 && p->kind == 0) p->parent = (int)parent;
    return h;
}
int nvp_shown(int i) {
    for (int guard = 0; guard < NVP_MAX && i >= 0 && i < NVP_MAX && nvp_panels[i].used; guard++) {
        if (!nvp_panels[i].visible) return 0;
        i = nvp_panels[i].parent;
    }
    return 1;
}

long nv_pnl_open(long h, long on) { NvPanel *p = nvp_get(h); if (p) p->open = on ? 1 : 0; return h; }
static int nvp_changed;
int nvp_take_changed(void) { int c = nvp_changed; nvp_changed = 0; return c; }
/* visible: read again on every frame (nivc writes it at the start of the show { } body) */
long nv_pnl_visible(long h, long on) { NvPanel *p = nvp_get(h); if (p && p->visible != (on ? 1 : 0)) { p->visible = on ? 1 : 0; nvp_changed = 1; } return h; }
long nv_pnl_fixed(long h, long v) { NvPanel *p = nvp_get(h); if (p) p->fixed = v; return h; }
long nv_pnl_range(long h, long lo, long hi) { NvPanel *p = nvp_get(h); if (p) { p->rmin = lo; p->rmax = hi; } return h; }
long nv_pnl_frame(long h, long on) { NvPanel *p = nvp_get(h); if (p) p->frame = on ? 1 : 0; return h; }
long nv_pnl_opacity(long h, long v) { NvPanel *p = nvp_get(h); if (p) p->opacity = v; return h; }
long nv_pnl_free(long h, long on) { NvPanel *p = nvp_get(h); if (p) p->free_mode = on != 0; return h; }
/* the colour of the fill: mode 1 = one colour (light = dark), 4 = light + dark */
long nv_pnl_color(long h, long mode, long lr, long lg, long lb, long la, long dr, long dg, long db, long da) {
    NvPanel *p = nvp_get(h);
    if (!p) return h;
    p->color_mode = (int)mode;
    p->col_l[0] = lr; p->col_l[1] = lg; p->col_l[2] = lb; p->col_l[3] = la;
    p->col_d[0] = dr; p->col_d[1] = dg; p->col_d[2] = db; p->col_d[3] = da;
    return h;
}
long nv_pnl_stroke_color(long h, long mode, long lr, long lg, long lb, long la, long dr, long dg, long db, long da) {
    NvPanel *p = nvp_get(h);
    if (!p) return h;
    p->scol_mode = (int)mode;
    p->scol_l[0] = lr; p->scol_l[1] = lg; p->scol_l[2] = lb; p->scol_l[3] = la;
    p->scol_d[0] = dr; p->scol_d[1] = dg; p->scol_d[2] = db; p->scol_d[3] = da;
    return h;
}
/* which: 0 top, 1 left, 2 bottom, 3 right, 4 all four sides */
long nv_pnl_stroke(long h, long which, long v) {
    NvPanel *p = nvp_get(h);
    if (!p) return h;
    if (which == 4) { for (int k = 0; k < 4; k++) p->stroke[k] = v; }
    else if (which >= 0 && which < 4) p->stroke[which] = v;
    return h;
}
/* which: 0 top-left, 1 top-right, 2 bottom-left, 3 bottom-right, 4 all four corners */
long nv_pnl_radius(long h, long which, long v) {
    NvPanel *p = nvp_get(h);
    if (!p) return h;
    p->has_radius = 1;
    if (which == 4) { for (int k = 0; k < 4; k++) p->radius[k] = v; }
    else if (which >= 0 && which < 4) p->radius[which] = v;
    return h;
}
/* which: 0 left, 1 right, 2 top, 3 bottom, 4 all four sides (Karan (bw): padding 10) */
long nv_pnl_padding(long h, long which, long v) {
    NvPanel *p = nvp_get(h);
    if (!p) return h;
    if (which == 4) { for (int k = 0; k < 4; k++) p->pad[k] = v; }
    else if (which >= 0 && which < 4) p->pad[which] = v;
    return h;
}

/* the system mode: the Mac part gives the real answer (strong symbol); here NV_WIN_DARK=1 says "dark" (so a test can ask for both) */
__attribute__((weak)) int nvp_system_dark(void) { const char *e = getenv("NV_WIN_DARK"); return e && e[0] == '1'; }
long nv_pnl_is_dark(void) { return nvp_system_dark() ? 1 : 0; }

int nvp_count(void) { int n = 0; for (int i = 0; i < NVP_MAX; i++) if (nvp_panels[i].used) n++; return n; }

/* x100 -> pt, never below 0 */
static double nvp_pt(long v) { return v < 0 ? 0.0 : v / 100.0; }

/* the size a left/right (width) or top/bottom (height) panel asks for: the fixed size; else the start of its range; clamped into the range */
static double nvp_size(const NvPanel *p) {
    double s = 0.0;
    if (p->cur >= 0 && p->rmin >= 0) s = p->cur / 100.0;               /* dragged to this size (it stays when the window is resized) */
    else if (p->fixed >= 0) s = p->fixed / 100.0;
    else if (p->rmin >= 0) s = p->rmin / 100.0;
    if (p->rmin >= 0 && s < p->rmin / 100.0) s = p->rmin / 100.0;
    if (p->rmax >= 0 && s > p->rmax / 100.0) s = p->rmax / 100.0;
    return s;
}

int nvp_resizable(const NvPanel *p) { return p->used && p->side != NVP_CENTER && p->rmin >= 0 && p->rmax > p->rmin; }

double nvp_size_of(int i) { return (i >= 0 && i < NVP_MAX && nvp_panels[i].used) ? nvp_size(&nvp_panels[i]) : 0.0; }

int nvp_set_size(int i, double s) {
    if (i < 0 || i >= NVP_MAX || !nvp_resizable(&nvp_panels[i])) return 0;
    NvPanel *p = &nvp_panels[i];
    double lo = p->rmin / 100.0, hi = p->rmax / 100.0;
    if (s < lo) s = lo;
    if (s > hi) s = hi;
    long v = (long)(s * 100.0 + 0.5);
    int changed = v != (long)(nvp_size(p) * 100.0 + 0.5);
    p->cur = v;
    return changed;
}

int nvp_drag_by(int i, double dx, double dy) {
    if (i < 0 || i >= NVP_MAX || !nvp_resizable(&nvp_panels[i])) return 0;
    double s = nvp_size(&nvp_panels[i]);
    switch (nvp_panels[i].side) {
    case NVP_LEFT:   s += dx; break;       /* right edge: moving right makes it wider */
    case NVP_RIGHT:  s -= dx; break;       /* left edge: moving left makes it wider */
    case NVP_TOP:    s += dy; break;       /* bottom edge: moving down makes it taller */
    default:         s -= dy; break;       /* bottom panel, top edge: moving up makes it taller */
    }
    return nvp_set_size(i, s);
}

void nvp_edge(int i, const NvPRect *r, NvPRect *out) {
    const double G = 8.0;                  /* the grab strip: 4 pt inside and 4 pt outside the edge */
    *out = *r;
    switch (nvp_panels[i].side) {
    case NVP_LEFT:   out->x = r->x + r->w - G / 2; out->w = G; break;
    case NVP_RIGHT:  out->x = r->x - G / 2;        out->w = G; break;
    case NVP_TOP:    out->y = r->y + r->h - G / 2; out->h = G; break;
    default:         out->y = r->y - G / 2;        out->h = G; break;
    }
}

/* NV_PNL_DRAG="2:+50,0 1:0,-30" (panel number : dx,dy) pretends the person dragged the edges, so the test script can look at the result without a window */
static void nvp_env_drags_of(const char *name) {
    const char *e = getenv(name);
    if (!e) return;
    while (*e) {
        int num = 0, used = 0; double dx = 0, dy = 0;
        if (sscanf(e, " %d:%lf,%lf%n", &num, &dx, &dy, &used) < 3 || used <= 0) break;
        e += used;
        int seen = 0;
        for (int i = 0; i < NVP_MAX; i++) if (nvp_panels[i].used && ++seen == num) { nvp_drag_by(i, dx, dy); break; }
    }
}

static void nvp_env_drags(void) { nvp_env_drags_of("NV_PNL_DRAG"); }
void nvp_test_drags(const char *envname) { nvp_env_drags_of(envname); }

/* Like the rows of the Rust nivui (README: ui.row(left(n)) .free() .claim()): the panels are placed in the order written.
   claim (default): measured from what the panels before it left over, and it takes its room (left/right/top/bottom) or all that is left (center).
   free: measured from the whole area, ignores what the others took, and takes no room itself. */
void nvp_outer(double *l, double *r, double *t, double *b) {
    *l = *r = *t = *b = 0;
    for (int i = 0; i < NVP_MAX; i++) {
        const NvPanel *p = &nvp_panels[i];
        if (!p->used || !nvp_shown(i) || p->kind != 1 || !p->open) continue;
        double s = nvp_size(p);
        switch (p->side) { case NVP_LEFT: *l += s; break; case NVP_RIGHT: *r += s; break; case NVP_TOP: *t += s; break; case NVP_BOTTOM: *b += s; break; default: break; }
    }
}

void nvp_layout(double w, double h, NvPRect *out) {
    for (int i = 0; i < NVP_MAX; i++) out[i].x = out[i].y = out[i].w = out[i].h = 0;
    /* the OPEN outpanels first: each takes its strip from the outside of the window (the window is that much bigger; when it could not grow as far
       as wanted - the screen is too small - the content gets what is left, the outpanel keeps its size).  left / right strips run the full height,
       top / bottom strips lie between them. */
    double ol = 0, orr = 0, ot = 0, ob = 0;
    for (int i = 0; i < NVP_MAX; i++) {
        const NvPanel *p = &nvp_panels[i];
        if (!p->used || !nvp_shown(i) || p->kind != 1 || !p->open) continue;
        double s = nvp_size(p);
        NvPRect r = { 0, 0, 0, 0 };
        switch (p->side) {
        case NVP_LEFT:   if (s > w - ol - orr) s = w - ol - orr; if (s < 0) s = 0; r.x = ol; r.y = 0; r.w = s; r.h = h; ol += s; break;
        case NVP_RIGHT:  if (s > w - ol - orr) s = w - ol - orr; if (s < 0) s = 0; r.x = w - orr - s; r.y = 0; r.w = s; r.h = h; orr += s; break;
        default: break;
        }
        out[i] = r;
    }
    for (int i = 0; i < NVP_MAX; i++) {
        const NvPanel *p = &nvp_panels[i];
        if (!p->used || !nvp_shown(i) || p->kind != 1 || !p->open) continue;
        double s = nvp_size(p);
        NvPRect r = { 0, 0, 0, 0 };
        if (p->side == NVP_TOP) { if (s > h - ot - ob) s = h - ot - ob; if (s < 0) s = 0; r.x = ol; r.y = ot; r.w = w - ol - orr; r.h = s; ot += s; out[i] = r; }
        else if (p->side == NVP_BOTTOM) { if (s > h - ot - ob) s = h - ot - ob; if (s < 0) s = 0; r.x = ol; r.y = h - ob - s; r.w = w - ol - orr; r.h = s; ob += s; out[i] = r; }
    }
    double ax = ol, ay = ot, aw = w - ol - orr, ah = h - ot - ob;   /* the content area: the panels below are laid out in it */
    if (aw < 0) aw = 0;
    if (ah < 0) ah = 0;
    double rx = ax, ry = ay, rw = aw, rh = ah;                 /* what is still free */
    NvPRect prem[NVP_MAX];                                     /* what is still free inside each panel already laid out (for the Panels inside it) */
    memset(prem, 0, sizeof prem);
    for (int i = 0; i < NVP_MAX; i++) {
        const NvPanel *p = &nvp_panels[i];
        if (!p->used || !nvp_shown(i) || p->kind == 1) continue;
        /* a Panel inside a Panel (BOARD cq) is laid out in the rect of its parent, from what the panels before it IN THAT PARENT left over; a top-level panel in the window area */
        int par = (p->parent >= 0 && p->parent < i) ? p->parent : -1;
        double *Rx = par >= 0 ? &prem[par].x : &rx, *Ry = par >= 0 ? &prem[par].y : &ry;
        double *Rw = par >= 0 ? &prem[par].w : &rw, *Rh = par >= 0 ? &prem[par].h : &rh;
        double Ax = par >= 0 ? out[par].x : ax, Ay = par >= 0 ? out[par].y : ay;
        double Aw = par >= 0 ? out[par].w : aw, Ah = par >= 0 ? out[par].h : ah;
        double bx = p->free_mode ? Ax : *Rx, by = p->free_mode ? Ay : *Ry;
        double bw = p->free_mode ? Aw : *Rw, bh = p->free_mode ? Ah : *Rh;
        double s = nvp_size(p);
        NvPRect r = { bx, by, bw, bh };
        switch (p->side) {
        case NVP_LEFT:   if (s > bw) s = bw; r.w = s; if (!p->free_mode) { *Rx += s; *Rw -= s; } break;
        case NVP_RIGHT:  if (s > bw) s = bw; r.x = bx + bw - s; r.w = s; if (!p->free_mode) *Rw -= s; break;
        case NVP_TOP:    if (s > bh) s = bh; r.h = s; if (!p->free_mode) { *Ry += s; *Rh -= s; } break;
        case NVP_BOTTOM: if (s > bh) s = bh; r.y = by + bh - s; r.h = s; if (!p->free_mode) *Rh -= s; break;
        default:         if (!p->free_mode) { *Rx += *Rw; *Rw = 0; *Rh = 0; } break;      /* center: all the room that is left */
        }
        /* padding (Karan, Nov 26): the gap between the panel and the window frame / its neighbours - the panel is drawn smaller by it, the room it
           claims for the others stays the same */
        {
            double pl = nvp_pt(p->pad[0]), pr = nvp_pt(p->pad[1]), pt = nvp_pt(p->pad[2]), pb = nvp_pt(p->pad[3]);
            r.x += pl; r.y += pt; r.w -= pl + pr; r.h -= pt + pb;
            if (r.w < 0) r.w = 0;
            if (r.h < 0) r.h = 0;
        }
        out[i] = r;
        prem[i] = r;                                           /* what is still free INSIDE this panel, for the panels written in its show { } */
    }
}

/* the colour of the fill / of the stroke for light (dark = 0) or dark (dark = 1): a = -1 when it was not written */
void nvp_pick(const NvPanel *p, int dark, long fill[4], long line[4]) {
    for (int k = 0; k < 4; k++) {
        fill[k] = p->color_mode ? (dark ? p->col_d[k] : p->col_l[k]) : 0;
        line[k] = p->scol_mode ? (dark ? p->scol_d[k] : p->scol_l[k]) : 0;
    }
    if (!p->color_mode) fill[3] = -1;
    if (!p->scol_mode) line[3] = -1;
}

static void nvp_num(FILE *o, long x100) {
    if (x100 % 100 == 0) fprintf(o, "%ld", x100 / 100);
    else fprintf(o, "%ld.%02ld", x100 / 100, (x100 < 0 ? -x100 : x100) % 100);
}
static void nvp_dnum(FILE *o, double v) { nvp_num(o, (long)(v * 100.0 + (v < 0 ? -0.5 : 0.5))); }

static void nvp_col_text(FILE *o, const long c[4]) {
    fprintf(o, "#%02lX%02lX%02lX", c[0], c[1], c[2]);
    if (c[3] < 100) fprintf(o, " alpha %ld", c[3]);
}

static void nvp_colour_line(FILE *o, const char *name, int mode, const long l[4], const long d[4]) {
    fprintf(o, "  %s: ", name);
    if (mode == 1) nvp_col_text(o, l);
    else { fprintf(o, "light "); nvp_col_text(o, l); fprintf(o, ", dark "); nvp_col_text(o, d); }
    fprintf(o, "\n");
}

void nvp_dump(FILE *o, double w, double h) {
    int n = nvp_count();
    if (n == 0) return;
    static const char *sides[] = { "left", "right", "top", "bottom", "center" };
    static const char *corner[] = { "tl", "tr", "bl", "br" };
    static const char *stk[] = { "top", "left", "bottom", "right" };
    static const char *padn[] = { "left", "right", "top", "bottom" };
    NvPRect r[NVP_MAX];
    nvp_env_drags();
    nvp_layout(w, h, r);
    fprintf(o, "panels: %d  (laid out in an area of ", n); nvp_dnum(o, w); fprintf(o, " x "); nvp_dnum(o, h); fprintf(o, ")\n");
    int num = 0;
    for (int i = 0; i < NVP_MAX; i++) {
        const NvPanel *p = &nvp_panels[i];
        if (!p->used) continue;
        num++;
        if (p->kind) fprintf(o, "panel %d: outpanel %s, %s\n", num, sides[p->side], p->open ? "open" : "closed");
        else fprintf(o, "panel %d: panel %s, %s\n", num, sides[p->side], p->free_mode ? "free" : "claim");
        if (p->parent >= 0) { int pn = 0; for (int q = 0; q <= p->parent; q++) if (nvp_panels[q].used) pn++; fprintf(o, "  inside: panel %d (it sits in the room panel %d has left)\n", pn, pn); }
        if (!p->visible) fprintf(o, "  visible: false (no room, nothing drawn)\n");
        else if (!nvp_shown(i)) fprintf(o, "  visible: false (the panel it is inside is not visible: no room, nothing drawn)\n");
        fprintf(o, "  rect: "); nvp_dnum(o, r[i].x); fprintf(o, " "); nvp_dnum(o, r[i].y); fprintf(o, " "); nvp_dnum(o, r[i].w); fprintf(o, " "); nvp_dnum(o, r[i].h); fprintf(o, "\n");
        if (p->fixed >= 0) { fprintf(o, "  fixed size: "); nvp_num(o, p->fixed); fprintf(o, "\n"); }
        if (p->rmin >= 0) { fprintf(o, "  range: "); nvp_num(o, p->rmin); fprintf(o, " .. "); nvp_num(o, p->rmax); fprintf(o, "\n"); }
        if (nvp_resizable(p) && !nvp_shown(i)) { fprintf(o, "  size now: "); nvp_dnum(o, nvp_size_of(i)); fprintf(o, "  (kept for when it shows again)\n"); }
        else if (nvp_resizable(p)) {
            NvPRect e; nvp_edge(i, &r[i], &e);
            fprintf(o, "  size now: "); nvp_dnum(o, nvp_size_of(i));
            fprintf(o, "  (drag the %s edge, the grab strip is ", (const char *[]){ "right", "left", "bottom", "top" }[p->side]);
            nvp_dnum(o, e.x); fprintf(o, " "); nvp_dnum(o, e.y); fprintf(o, " "); nvp_dnum(o, e.w); fprintf(o, " "); nvp_dnum(o, e.h); fprintf(o, ")\n");
        }
        if (p->frame >= 0) fprintf(o, "  frame: %s\n", p->frame ? "true" : "false");
        if (p->color_mode) nvp_colour_line(o, "color", p->color_mode, p->col_l, p->col_d);
        else fprintf(o, "  color: none (transparent)\n");
        if (p->opacity >= 0) { fprintf(o, "  opacity: "); nvp_num(o, p->opacity); fprintf(o, "\n"); }
        int any = 0;
        for (int k = 0; k < 4; k++) if (p->stroke[k] >= 0) any = 1;
        if (any) {
            fprintf(o, "  stroke:");
            for (int k = 0; k < 4; k++) { fprintf(o, " %s ", stk[k]); if (p->stroke[k] >= 0) nvp_num(o, p->stroke[k]); else fprintf(o, "0"); }
            fprintf(o, "\n");
        }
        if (p->scol_mode) nvp_colour_line(o, "stroke color", p->scol_mode, p->scol_l, p->scol_d);
        if (p->has_radius) {
            fprintf(o, "  radius:");
            for (int k = 0; k < 4; k++) { fprintf(o, " %s ", corner[k]); nvp_num(o, p->radius[k]); }
            fprintf(o, "\n");
        }
        int padany = 0;
        for (int k = 0; k < 4; k++) if (p->pad[k] >= 0) padany = 1;
        if (padany) {
            fprintf(o, "  padding:");
            for (int k = 0; k < 4; k++) { fprintf(o, " %s ", padn[k]); nvp_num(o, p->pad[k] >= 0 ? p->pad[k] : 0); }
            fprintf(o, "\n");
        }
    }
}

/* B9 (many windows): the panels of one window are its own.  nvwin_core.c keeps one copy of this state for every window and swaps it in when a window is entered. */
size_t nvp_ctx_size(void) { return sizeof nvp_panels + sizeof nvp_changed; }
void nvp_ctx_save(void *d) { memcpy(d, nvp_panels, sizeof nvp_panels); memcpy((char *)d + sizeof nvp_panels, &nvp_changed, sizeof nvp_changed); }
void nvp_ctx_load(const void *s) { memcpy(nvp_panels, s, sizeof nvp_panels); memcpy(&nvp_changed, (const char *)s + sizeof nvp_panels, sizeof nvp_changed); }
