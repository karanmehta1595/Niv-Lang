/* B1c: the drag zones and the position clamp of nvwin_core.c, without a window system.  usage: see run.sh (the text it prints is compared with expected.txt).
   Screens are 4 numbers each: x y w h of the visible area, y DOWN. */
#include <stdio.h>
#include <string.h>
#include "nvwin.h"

static void clamp(const char *name, double x, double y, double w, double h, const double *scr, int n, double bar) {
    double ox, oy;
    int ch = nvw_clamp_pos(x, y, w, h, scr, n, bar, &ox, &oy);
    printf("%-44s (%g,%g %gx%g) -> %s (%g,%g)\n", name, x, y, w, h, ch ? "pulled back" : "stays", ox, oy);
}

static void hit(const NvWinSpec *s, double w, double h, double x, double y) {
    printf("  (%g,%g) %s\n", x, y, nvw_drag_hit(s, w, h, x, y) ? "grab" : "no");
}

int main(void) {
    double one[4] = {0, 25, 1440, 850};                       /* a screen under a 25 high menu bar */
    double two[8] = {0, 25, 1440, 850, 1440, 0, 1920, 1080};  /* a second screen on the right (higher: its top is at 0) */
    double stack[8] = {0, 25, 1440, 850, 0, 875, 1920, 1080}; /* a second screen below */
    clamp("one screen: inside", 100, 100, 800, 600, one, 1, 28);
    clamp("one screen: half outside to the right", 1040, 100, 800, 600, one, 1, 28);
    clamp("one screen: only 40 px of the bar visible", 1400, 100, 800, 600, one, 1, 28);
    clamp("one screen: exactly 60 px visible", 1380, 100, 800, 600, one, 1, 28);
    clamp("one screen: 59 px visible", 1381, 100, 800, 600, one, 1, 28);
    clamp("one screen: half outside to the left", -400, 100, 800, 600, one, 1, 28);
    clamp("one screen: bar left of the screen", -760, 100, 800, 600, one, 1, 28);
    clamp("one screen: above (bar under the menu bar)", 100, -100, 800, 600, one, 1, 28);
    clamp("one screen: bar half above the area (14 high)", 100, 11, 800, 600, one, 1, 28);
    clamp("one screen: body below, bar still visible", 100, 800, 800, 600, one, 1, 28);
    clamp("one screen: bar below the screen", 100, 900, 800, 600, one, 1, 28);
    clamp("one screen: far away", 5000, 5000, 800, 600, one, 1, 28);
    clamp("one screen: bigger than the screen", 100, 100, 2000, 1200, one, 1, 28);
    clamp("one screen: bar 40 (drag top 40), 15 visible", 100, 0, 800, 600, one, 1, 40);
    clamp("one screen: a small window, 50 wide, all inside", 100, 100, 50, 50, one, 1, 28);
    clamp("one screen: a small window, 50 wide, half out", 1415, 100, 50, 50, one, 1, 28);
    clamp("one screen: a small window, 50 wide, 20 px in", 1420, 100, 50, 50, one, 1, 28);
    clamp("two screens: across both, bar on both", 1100, 100, 800, 600, two, 2, 28);
    clamp("two screens: only on the second", 2000, 100, 800, 600, two, 2, 28);
    clamp("two screens: second screen top is higher", 2000, 5, 800, 600, two, 2, 28);
    clamp("two screens: bar in the gap above the first", 100, -100, 800, 600, two, 2, 28);
    clamp("two screens: off the right of the second", 3400, 100, 800, 600, two, 2, 28);
    clamp("two screens: mostly on the second, bar lost", 3330, 100, 800, 600, two, 2, 28);
    clamp("stacked: on the lower screen", 200, 1000, 800, 600, stack, 2, 28);
    clamp("stacked: lower screen, bar below its bottom", 200, 1990, 800, 600, stack, 2, 28);
    clamp("no screens: nothing to compare", 9000, 9000, 800, 600, one, 0, 28);

    NvWinSpec s;
    memset(&s, 0, sizeof s);
    s.drag_t = s.drag_l = s.drag_r = s.drag_b = -1;
    printf("drag: not written\n");
    hit(&s, 800, 600, 10, 10);
    s.drag_set = 1; s.drag_t = 2800;
    printf("drag top 28 (bare drag)\n");
    hit(&s, 800, 600, 10, 10); hit(&s, 800, 600, 400, 27.9); hit(&s, 800, 600, 400, 28); hit(&s, 800, 600, 400, 300);
    printf("bar of the bare drag: %g\n", nvw_bar(&s));
    s.drag_t = 4000; s.drag_l = 1000; s.drag_r = 650; s.drag_b = 0;
    printf("drag top 40 left 10 right 6.5 bottom 0\n");
    hit(&s, 800, 600, 5, 300); hit(&s, 800, 600, 10, 300); hit(&s, 800, 600, 795, 300); hit(&s, 800, 600, 793.5, 300); hit(&s, 800, 600, 400, 599); hit(&s, 800, 600, 400, 39);
    printf("bar: %g\n", nvw_bar(&s));
    s.drag_all = 1;
    printf("drag all\n");
    hit(&s, 800, 600, 400, 300); hit(&s, 800, 600, -1, 300); hit(&s, 800, 600, 800, 300);
    return 0;
}
