/* nvwin_none.c - systems that have no window layer yet (everything but the Mac): says so and stops. */
#include <stdio.h>
#include <stdlib.h>
#include "nvwin.h"
int nvw_backend_run(NvWinSpec *first) {
    (void)first;
    fprintf(stderr, "window: this program opens a window, and the window layer exists only for the Mac for now (NV_WIN_DUMP=1 prints the window instead).\n");
    exit(1);
}
int nvw_backend_grow(NvWinSpec *first, double dl, double dr, double dt, double db) { (void)first; (void)dl; (void)dr; (void)dt; (void)db; return 0; }
int nvw_backend_frame(NvWinSpec *first, int is_first) {
    (void)first; (void)is_first;
    fprintf(stderr, "window: this program opens a window, and the window layer exists only for the Mac for now (NV_WIN_DUMP=1 prints the window instead).\n");
    exit(1);
}

int nvw_backend_content_size(double *w, double *h) { (void)w; (void)h; return 0; }
/* B9: more windows - nothing to open here (NV_WIN_DUMP runs never reach these) */
int nvw_backend_open(int h, NvWinSpec *s) { (void)h; (void)s; return 0; }
int nvw_backend_close(int h) { (void)h; return 0; }
int nvw_backend_focus(int h) { (void)h; return 0; }
int nvw_backend_content_size_of(int h, double *w, double *hh) { (void)h; (void)w; (void)hh; return 0; }
