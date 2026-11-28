#ifndef NVSTROKE_H
#define NVSTROKE_H
/* nvstroke.h (S40): header only, plain C, no other file needed (tests/os/stroke_geom_test.c includes just this).  Used by nvbtn_mac.m. */
/* S40: the geometry of a stroke on a frame W x H (the numbers only; nvbtn_mac.m draws them; tests/os/stroke_geom_test.c checks them on every system).
   rr = the corner radii tl tr bl br (already fitted), sw = the width of top left bottom right, align 0 inside / 1 center / 2 outside (Figma's).
   The ring = the outer rect minus the inner rect: inside = (0, 0, W, H) minus the frame shrunk by the widths;  outside = the frame grown by the widths minus the frame;
   center = half of each width on both sides.  mid* = the centre line of ONE stroke of a uniform width (a single stroked path: lineWidth = w[0]).
   w = the widths after they were made smaller to fit (the inside part of top + bottom is never more than H, left + right never more than W).  Widths are never rounded to pixels. */
typedef struct {
    double w[4];                     /* top left bottom right, fitted */
    double out[4], in[4];            /* how much of each width lies outside / inside the frame */
    double ox0, oy0, ox1, oy1, orad[4];     /* the outer rect (window units, y down) and its corner radii tl tr bl br */
    double ix0, iy0, ix1, iy1, irad[4];     /* the inner rect */
    int    uniform;                  /* the four widths are the same */
    double mx0, my0, mx1, my1, mrad[4];     /* the centre line of a uniform stroke */
} NvStrokeGeom;

static inline void nvb_stroke_geom(double W, double H, const double rr[4], const double swin[4], int align, NvStrokeGeom *g) {
    double inside = align == 0 ? 1.0 : align == 1 ? 0.5 : 0.0, outside = 1.0 - inside;
    for (int k = 0; k < 4; k++) g->w[k] = swin[k] > 0 ? swin[k] : 0;
    double iv = (g->w[0] + g->w[2]) * inside, ih = (g->w[1] + g->w[3]) * inside;
    if (iv > H && iv > 0) { double f = H / iv; g->w[0] *= f; g->w[2] *= f; }
    if (ih > W && ih > 0) { double f = W / ih; g->w[1] *= f; g->w[3] *= f; }
    for (int k = 0; k < 4; k++) { g->out[k] = g->w[k] * outside; g->in[k] = g->w[k] - g->out[k]; }
    g->ox0 = -g->out[1]; g->oy0 = -g->out[0]; g->ox1 = W + g->out[3]; g->oy1 = H + g->out[2];
    g->ix0 = g->in[1];   g->iy0 = g->in[0];   g->ix1 = W - g->in[3];   g->iy1 = H - g->in[2];
    if (g->ix1 < g->ix0) g->ix1 = g->ix0;
    if (g->iy1 < g->iy0) g->iy1 = g->iy0;
    static const int adj[4][2] = { {0, 1}, {0, 3}, {2, 1}, {2, 3} };            /* the two sides that meet in tl tr bl br */
    for (int k = 0; k < 4; k++) {
        double o = g->out[adj[k][0]] > g->out[adj[k][1]] ? g->out[adj[k][0]] : g->out[adj[k][1]];
        double i = g->in[adj[k][0]] > g->in[adj[k][1]] ? g->in[adj[k][0]] : g->in[adj[k][1]];
        g->orad[k] = rr[k] > 0 ? rr[k] + o : 0;                                   /* a square corner stays square (no round outside) */
        g->irad[k] = rr[k] - i > 0 ? rr[k] - i : 0;
    }
    g->uniform = g->w[0] == g->w[1] && g->w[0] == g->w[2] && g->w[0] == g->w[3];
    double e = g->out[0] - g->w[0] / 2;                                           /* how far the centre line lies outside the frame (inside: -w/2) */
    g->mx0 = -e; g->my0 = -e; g->mx1 = W + e; g->my1 = H + e;
    for (int k = 0; k < 4; k++) { double r = rr[k] > 0 ? rr[k] + e : 0; g->mrad[k] = r > 0 ? r : 0; }
}
#endif
