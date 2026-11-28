/* S40: the numbers of a stroke on a frame (nvb_stroke_geom, nvbtn.c): inside / center / outside, per-side widths, thin widths, fitting.  Built and run by tests/os/hairline_run.sh. */
#include <stdio.h>
#include <math.h>
#include <string.h>
#include <stdlib.h>
#include "nvstroke.h"
static int bad = 0, total = 0;
static void chk(const char *what, double got, double want) {
    total++;
    if (fabs(got - want) > 1e-9) { bad++; printf("FAIL %s: got %.6f want %.6f\n", what, got, want); }
}
int main(void) {
    NvStrokeGeom g; double rr0[4] = {0, 0, 0, 0}, rr8[4] = {8, 8, 8, 8};
    double s1[4] = {1, 1, 1, 1}, s01[4] = {0.1, 0.1, 0.1, 0.1}, sd[4] = {1, 2, 3, 4};
    nvb_stroke_geom(100, 40, rr8, s1, 0, &g);                 /* inside */
    chk("in outer x0", g.ox0, 0); chk("in outer y1", g.oy1, 40); chk("in inner x0", g.ix0, 1); chk("in inner x1", g.ix1, 99);
    chk("in orad", g.orad[0], 8); chk("in irad", g.irad[0], 7); chk("in uniform", g.uniform, 1);
    chk("in mid x0", g.mx0, 0.5); chk("in mid x1", g.mx1, 99.5); chk("in mid rad", g.mrad[0], 7.5);
    nvb_stroke_geom(100, 40, rr8, s1, 1, &g);                 /* center */
    chk("ce outer x0", g.ox0, -0.5); chk("ce outer x1", g.ox1, 100.5); chk("ce inner x0", g.ix0, 0.5); chk("ce orad", g.orad[1], 8.5); chk("ce irad", g.irad[2], 7.5);
    chk("ce mid x0", g.mx0, 0); chk("ce mid rad", g.mrad[3], 8);
    nvb_stroke_geom(100, 40, rr8, s1, 2, &g);                 /* outside */
    chk("out outer x0", g.ox0, -1); chk("out outer y0", g.oy0, -1); chk("out outer y1", g.oy1, 41); chk("out inner x0", g.ix0, 0); chk("out orad", g.orad[0], 9); chk("out irad", g.irad[0], 8);
    chk("out mid x0", g.mx0, -0.5); chk("out mid rad", g.mrad[0], 8.5);
    nvb_stroke_geom(100, 40, rr0, s1, 2, &g);                 /* a square corner stays square, outside too */
    chk("sq orad", g.orad[0], 0); chk("sq mid rad", g.mrad[0], 0);
    nvb_stroke_geom(100, 40, rr0, s01, 0, &g);               /* 0.1 px: kept, not rounded */
    chk("hair w", g.w[0], 0.1); chk("hair inner x0", g.ix0, 0.1); chk("hair mid x0", g.mx0, 0.05);
    nvb_stroke_geom(100, 40, rr0, sd, 0, &g);                /* per side: top 1 left 2 bottom 3 right 4 */
    chk("side uniform", g.uniform, 0); chk("side inner x0 (left 2)", g.ix0, 2); chk("side inner y0 (top 1)", g.iy0, 1); chk("side inner x1 (right 4)", g.ix1, 96); chk("side inner y1 (bottom 3)", g.iy1, 37);
    double big[4] = {30, 30, 30, 30};                         /* 30 + 30 > 40: made smaller so top + bottom = 40 */
    nvb_stroke_geom(100, 40, rr0, big, 0, &g);
    chk("fit top", g.w[0], 20); chk("fit bottom", g.w[2], 20); chk("fit left", g.w[1], 30); chk("fit inner empty y", g.iy1 - g.iy0, 0);
    nvb_stroke_geom(100, 40, rr0, big, 2, &g);               /* outside never has to fit */
    chk("fit outside top", g.w[0], 30); chk("outside outer y0", g.oy0, -30);
    double neg[4] = {-3, 0, 0, 0};                            /* a negative width = 0 */
    nvb_stroke_geom(100, 40, rr0, neg, 0, &g);
    chk("neg", g.w[0], 0);
    printf(bad ? "FAIL %d of %d\n" : "ALL OK %d checks\n", bad ? bad : total, total);
    return bad != 0;
}
