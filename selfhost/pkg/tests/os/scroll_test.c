/* B6: the Scroll(..) / Hold(..) parts of nvbtn.c that a dump cannot show: the mouse (nvb_hit does not reach a button under a hold or outside the area),
   the wheel (nvb_scroll_by: moves the Scroll under the point, stops at both ends) and what is in view.  No window system.  usage: see run.sh */
#include <stdio.h>
#include <string.h>
#include "nvbtn.h"

long nv_pnl_new(long kind, long side);   long nv_pnl_parent(long h, long parent);   long nv_pnl_fixed(long h, long v);   long nv_pnl_begin(long panel);
long nv_btn_new(void);   long nv_btn_num(long id, long key, long a, long b);
long nv_scr_hold_here(const char *id);   long nv_scr_new(void);   long nv_scr_hold(long id, const char *hold);   long nv_scr_flag(long id, long key, long a);
long nv_scr_begin(long id);   long nv_scr_end(void);

static void frame(int n) {
    nvb_begin_frame(n);
    nv_pnl_begin(0);
    nv_pnl_begin(1); nv_scr_hold_here("top"); nv_btn_num(nv_btn_new(), 0, 10000, 3000); nv_pnl_begin(0);      /* button 0: in the hold, 100 x 30 at 0 0 */
    long s = nv_scr_new(); nv_scr_hold(s, "top"); nv_scr_flag(s, 0, 1); nv_scr_begin(s);
    for (int i = 0; i < 6; i++) nv_btn_num(nv_btn_new(), 0, 20000, 10000);                                     /* buttons 1..6: 200 x 100 each, from y 48 */
    nv_scr_end();
}
static void hit(const char *what, double x, double y) { printf("hit %-34s (%g,%g) -> %d\n", what, x, y, nvb_hit(x, y)); }

int main(void) {
    nv_pnl_new(0, 4);                      /* panel 0: center */
    nv_pnl_new(0, 2); nv_pnl_parent(1, 0); nv_pnl_fixed(1, 4800);      /* panel 1: a top Hold, 48 high, inside panel 0 */
    frame(1); nvb_place(800, 600);
    printf("area %g %g %g %g, pad_t %g, content %g, most %g, offset %g\n", nvb_scrs[0].ax, nvb_scrs[0].ay, nvb_scrs[0].aw, nvb_scrs[0].ah, nvb_scrs[0].pad_t, nvb_scrs[0].content, nvb_scrs[0].maxoff, nvb_scrs[0].off);
    hit("hold button", 10, 10);
    hit("under the hold, empty hold part", 500, 10);
    hit("first scroll button", 10, 60);
    hit("outside every button", 700, 300);
    printf("scroll_at (10, 300) = %d, scroll_at (900, 300) = %d\n", nvb_scroll_at(10, 300), nvb_scroll_at(900, 300));
    printf("wheel +30 over the area: %d\n", nvb_scroll_by(10, 300, 30));
    frame(2); nvb_place(800, 600);
    printf("offset %g, first scroll button y %g, in view %d\n", nvb_scrs[0].off, nvb_btns[1].y, nvb_visible(1));
    hit("first scroll button went up 30", 10, 60);
    hit("under the hold: not reachable", 150, 20);
    printf("wheel +1000: %d\n", nvb_scroll_by(10, 300, 1000));
    frame(3); nvb_place(800, 600);
    printf("offset %g (the end), last button y %g, first in view %d (%g)\n", nvb_scrs[0].off, nvb_btns[6].y, nvb_visible(1), nvb_btns[1].y);
    printf("wheel +1 at the end: %d\n", nvb_scroll_by(10, 300, 1));
    printf("wheel -5000: %d\n", nvb_scroll_by(10, 300, -5000));
    frame(4); nvb_place(800, 600);
    printf("offset %g\n", nvb_scrs[0].off);
    printf("wheel outside the area: %d\n", nvb_scroll_by(900, 300, 10));
    return 0;
}
