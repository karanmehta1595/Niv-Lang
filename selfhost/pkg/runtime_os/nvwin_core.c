/* nvwin_core.c - the spec of the windows of a program, filled by the calls that nivc writes for  window { ... }.
   NV_WIN_DUMP=1 in the environment: nv_win_run prints the spec (one text, same on every machine) and returns - no window opens.
   That is how the tests check the whole way from main.niv to C without a screen. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "nvwin.h"
#include "nvmac.h"
#include "nvpanel.h"
#include "nvbtn.h"

NvWinSpec nvw_specs[NVW_MAX];

static char *nvw_dup(const char *s) {
    size_t n = s ? strlen(s) : 0;
    char *p = (char *)malloc(n + 1);
    if (!p) return NULL;
    if (n) memcpy(p, s, n);
    p[n] = 0;
    return p;
}

static NvWinSpec *nvw_get(long h) { return (h >= 0 && h < NVW_MAX && nvw_specs[h].used) ? &nvw_specs[h] : NULL; }
static void nvw_ctx_init(void);
long nv_win_new(void);

/* ---- B9: many windows ------------------------------------------------------------------------------------------------------------------------------------
   Every window has its own panels, widgets and text boxes (nvp_*, nvb_*, nvt_*: files with one global state each).  nvw_enter(h) saves the live state into the
   window that was entered before and loads the state of h.  A new window starts from the state the program had before it wrote anything (pristine); an instance
   made by New Window / open_window of a `many windows` kind starts with the PANELS of its kind (so the same show { } body can run for it). */
size_t nvp_ctx_size(void); void nvp_ctx_save(void *d); void nvp_ctx_load(const void *s);
size_t nvb_ctx_size(void); void nvb_ctx_save(void *d); void nvb_ctx_load(const void *s);
size_t nvt_ctx_size(void); void nvt_ctx_save(void *d); void nvt_ctx_load(const void *s);
static void *ctx_p[NVW_MAX], *ctx_b[NVW_MAX], *ctx_t[NVW_MAX];
static void *pr_p, *pr_b, *pr_t;
static int cur_h = 0, ctx_ready = 0, app_quit = 0;
static void nvw_ctx_init(void) {
    if (ctx_ready) return;
    ctx_ready = 1;
    pr_p = malloc(nvp_ctx_size()); pr_b = malloc(nvb_ctx_size()); pr_t = malloc(nvt_ctx_size());
    if (!pr_p || !pr_b || !pr_t) { fprintf(stderr, "window: out of memory\n"); exit(1); }
    nvp_ctx_save(pr_p); nvb_ctx_save(pr_b); nvt_ctx_save(pr_t);
}
static void nvw_ctx_alloc(int h) {
    if (ctx_p[h]) return;
    ctx_p[h] = malloc(nvp_ctx_size()); ctx_b[h] = malloc(nvb_ctx_size()); ctx_t[h] = malloc(nvt_ctx_size());
    if (!ctx_p[h] || !ctx_b[h] || !ctx_t[h]) { fprintf(stderr, "window: out of memory\n"); exit(1); }
    memcpy(ctx_p[h], pr_p, nvp_ctx_size()); memcpy(ctx_b[h], pr_b, nvb_ctx_size()); memcpy(ctx_t[h], pr_t, nvt_ctx_size());
}
int nvw_current(void) { return cur_h; }
void nvw_enter(int h) {
    if (h < 0 || h >= NVW_MAX || !nvw_specs[h].used) return;
    nvw_ctx_init();
    if (h == cur_h) return;
    nvw_ctx_alloc(cur_h); nvp_ctx_save(ctx_p[cur_h]); nvb_ctx_save(ctx_b[cur_h]); nvt_ctx_save(ctx_t[cur_h]);
    nvw_ctx_alloc(h); nvp_ctx_load(ctx_p[h]); nvb_ctx_load(ctx_b[h]); nvt_ctx_load(ctx_t[h]);
    cur_h = h;
}
int nvw_is_open_h(int h) { return h >= 0 && h < NVW_MAX && nvw_specs[h].used && nvw_specs[h].is_open; }
long nv_win_enter(long h) { nvw_enter((int)h); return h; }

static void nvw_fatal(const char *msg, const char *name) {
    fflush(stdout);
    fprintf(stderr, "window: %s", msg);
    if (name) fprintf(stderr, " \"%s\"", name);
    fprintf(stderr, "\n");
    exit(1);
}
static int nvw_trace(void) { return getenv("NV_WIN_DUMP") != NULL; }
static int nvw_find_kind(const char *name) {
    for (int i = 0; i < NVW_MAX; i++) if (nvw_specs[i].used && nvw_specs[i].kind == i && nvw_specs[i].name && !strcmp(nvw_specs[i].name, name)) return i;
    return -1;
}
static void nvw_unknown(const char *what, const char *name) {
    fflush(stdout);
    fprintf(stderr, "window: %s(\"%s\"): there is no window with this name. The windows of this program:", what, name);
    for (int i = 0; i < NVW_MAX; i++) if (nvw_specs[i].used && nvw_specs[i].kind == i) fprintf(stderr, " \"%s\"", nvw_specs[i].name);
    fprintf(stderr, "  (a window is made with  Window(\"name\", ..).show { }  inside nivui { }; the first window is \"main\")\n");
    exit(1);
}
static int nvw_count_open(void) { int n = 0; for (int i = 0; i < NVW_MAX; i++) if (nvw_specs[i].used && nvw_specs[i].is_open) n++; return n; }
static const char *nvw_label(int h) { return nvw_specs[h].name ? nvw_specs[h].name : ""; }
static void nvw_say(int h, const char *what) {
    if (!nvw_trace()) return;
    NvWinSpec *s = &nvw_specs[h];
    if (s->instance > 0) printf("window %d \"%s\" #%d %s\n", h + 1, nvw_label(h), s->instance + 1, what);
    else printf("window %d \"%s\" %s\n", h + 1, nvw_label(h), what);
    fflush(stdout);
}

/* Window("name", ..): a new KIND of window.  It starts closed (open_window("name") opens it) unless `starts open` is written. */
long nv_win_named(const char *name) {
    if (!name || !*name) nvw_fatal("Window(..) needs a name in quotes, like  Window(\"settings\", ..)", NULL);
    if (nvw_find_kind(name) >= 0) nvw_fatal("two windows have the same name", name);
    long h = nv_win_new();
    NvWinSpec *s = &nvw_specs[h];
    free(s->name); s->name = nvw_dup(name); s->is_open = 0; s->many = 0;
    return h;
}
/* which: 1 float, 2 modal, 3 closes with parent, 4 quit when closed, 5 starts open, 6 many windows (val 1) / only one window (val 0), 7 on screen N, 8 quit when last window closes (val 1) */
long nv_win_flag(long h, long which, long val) {
    NvWinSpec *s = nvw_get(h);
    if (!s) return 0;
    switch (which) {
        case 1: s->floating = 1; break;
        case 2: s->modal = 1; break;
        case 3: s->close_with_parent = 1; break;
        case 4: s->quit_on_close = 1; break;
        case 5: s->starts_open = 1; s->is_open = 1; break;
        case 6: s->many = val != 0; break;
        case 7: if (val < 1) nvw_fatal("on screen needs a number from 1 (the first screen)", NULL); s->screen = (int)val; break;
        case 8: break;                       /* the default (the app ends with its last window); written so the program says it */
    }
    return 0;
}
long nv_win_child_of(long h, const char *parent) { NvWinSpec *s = nvw_get(h); if (s) { free(s->parent_name); s->parent_name = nvw_dup(parent); } return 0; }

static int nvw_new_instance(int k) {
    for (int i = 0; i < NVW_MAX; i++) {
        if (!nvw_specs[i].used) {
            NvWinSpec *s = &nvw_specs[i], *t = &nvw_specs[k];
            *s = *t;
            s->title = nvw_dup(t->title); s->name = nvw_dup(t->name); s->parent_name = t->parent_name ? nvw_dup(t->parent_name) : NULL;
            s->border_color = t->border_color ? nvw_dup(t->border_color) : NULL;
            s->icon_light = t->icon_light ? nvw_dup(t->icon_light) : NULL; s->icon_dark = t->icon_dark ? nvw_dup(t->icon_dark) : NULL;
            int n = 0; for (int q = 0; q < NVW_MAX; q++) if (nvw_specs[q].used && nvw_specs[q].kind == k) n++;
            s->kind = k; s->instance = n; s->is_open = 0; s->opened = 0; s->close_req = s->focus_req = 0; s->parent = -1; s->ob_init = 0;
            nvw_ctx_init(); nvw_ctx_alloc(i);
            if (k == cur_h) nvp_ctx_save(ctx_p[i]);                       /* the panels of the kind: the live ones when the kind is entered, else the saved ones */
            else { nvw_ctx_alloc(k); memcpy(ctx_p[i], ctx_p[k], nvp_ctx_size()); }
            return i;
        }
    }
    nvw_fatal("too many windows open in one program (32)", NULL);
    return -1;
}
static void nvw_open_h(int w) {
    NvWinSpec *s = &nvw_specs[w];
    s->is_open = 1; s->parent = -1;
    if (s->parent_name && *s->parent_name) {
        int pk = nvw_find_kind(s->parent_name);
        if (pk < 0) nvw_unknown("child of", s->parent_name);
        if (nvw_is_open_h(cur_h) && nvw_specs[cur_h].kind == pk) s->parent = cur_h;
        else for (int i = 0; i < NVW_MAX; i++) if (nvw_is_open_h(i) && nvw_specs[i].kind == pk && i != w) { s->parent = i; break; }
    }
    nvw_say(w, "opened");
}
long nv_win_open(const char *name) {
    int k = nvw_find_kind(name);
    if (k < 0) nvw_unknown("open_window", name);
    NvWinSpec *t = &nvw_specs[k];
    if (!t->many) {
        if (t->is_open) { t->focus_req = 1; nvw_say(k, "raised"); return k; }
        nvw_open_h(k);
        return k;
    }
    for (int i = 0; i < NVW_MAX; i++) if (nvw_specs[i].used && nvw_specs[i].kind == k && !nvw_specs[i].is_open) { nvw_open_h(i); return i; }
    int w = nvw_new_instance(k);
    nvw_open_h(w);
    return w;
}
static void nvw_close_h(int w, int by_user) {
    NvWinSpec *s = &nvw_specs[w];
    if (!s->is_open) return;
    s->is_open = 0;
    if (s->opened && !by_user) s->close_req = 1;
    if (by_user) s->opened = 0;
    nvw_say(w, "closed");
    for (int i = 0; i < NVW_MAX; i++) if (nvw_is_open_h(i) && nvw_specs[i].parent == w && nvw_specs[i].close_with_parent) nvw_close_h(i, 0);
    if (s->quit_on_close) app_quit = 1;
    if (nvw_count_open() == 0 && !nvw_specs[0].keep_running) app_quit = 1;
}
long nv_win_close(const char *name) {
    int k = nvw_find_kind(name);
    if (k < 0) nvw_unknown("close_window", name);
    for (int i = 0; i < NVW_MAX; i++) if (nvw_specs[i].used && nvw_specs[i].kind == k) nvw_close_h(i, 0);
    return 0;
}
long nv_win_close_this(void) { nvw_close_h(cur_h, 0); return 0; }
long nv_win_user_closed(long h) { if (h >= 0 && h < NVW_MAX && nvw_specs[h].used) nvw_close_h((int)h, 1); return 0; }   /* the person closed the real window (system part) */
long nv_win_is_open(const char *name) {
    int k = nvw_find_kind(name);
    if (k < 0) nvw_unknown("window_is_open", name);
    for (int i = 0; i < NVW_MAX; i++) if (nvw_is_open_h(i) && nvw_specs[i].kind == k) return 1;
    return 0;
}
long nv_win_count(const char *name) {
    int k = nvw_find_kind(name), n = 0;
    if (k < 0) nvw_unknown("window_count", name);
    for (int i = 0; i < NVW_MAX; i++) if (nvw_is_open_h(i) && nvw_specs[i].kind == k) n++;
    return n;
}
long nv_win_focus(const char *name) {
    int k = nvw_find_kind(name);
    if (k < 0) nvw_unknown("focus_window", name);
    for (int i = 0; i < NVW_MAX; i++) if (nvw_is_open_h(i) && nvw_specs[i].kind == k) { nvw_specs[i].focus_req = 1; nvw_say(i, "raised"); return 1; }
    return 0;
}
long nv_win_number(void) { return cur_h + 1; }   /* the number of this window: the "window N" of the dump (main = 1, then in the order they were made) */
/* the loop of the windows of one kind: while win_next(kind) { .. }  enters each open window of the kind in turn (the show bodies run in it) */
long nv_win_next(long kind) {
    static long it_kind = -1; static int it_pos = 0;
    if (it_kind != kind) { it_kind = kind; it_pos = 0; }
    for (int i = it_pos; i < NVW_MAX; i++) {
        if (nvw_is_open_h(i) && nvw_specs[i].kind == kind) { it_pos = i + 1; nvw_enter(i); return 1; }
    }
    it_kind = -1; it_pos = 0;
    return 0;
}
/* a window is blocked while an open modal window has it as its parent */
static int nvw_blocked(int w) {
    for (int i = 0; i < NVW_MAX; i++) if (nvw_is_open_h(i) && nvw_specs[i].modal && nvw_specs[i].parent == w) return 1;
    return 0;
}
long nv_win_menu_new(void) { return nv_win_open(nvw_specs[0].name); }          /* the menu New Window / Dock menu (system part): a new window of the main kind */
int  nvw_core_blocked(int w) { return nvw_blocked(w); }

long nv_win_new(void) {
    for (long i = 0; i < NVW_MAX; i++) {
        if (!nvw_specs[i].used) {
            NvWinSpec *s = &nvw_specs[i];
            memset(s, 0, sizeof *s);
            s->used = 1; s->title = nvw_dup(""); s->titlebar = 1; s->w = 80000; s->h = 60000;
            s->minw = s->minh = s->maxw = s->maxh = -1; s->buttons = 1; s->btop = s->bleft = -1;
            s->opacity = -1; s->blur = -1; s->border_mode = 0;
            s->drag_t = s->drag_l = s->drag_r = s->drag_b = -1;
            s->name = nvw_dup(i == 0 ? "main" : ""); s->kind = (int)i; s->parent = -1; s->is_open = 1; s->many = 1;
            nvw_ctx_init();
            return i;
        }
    }
    fprintf(stderr, "window: too many windows in one program (%d)\n", NVW_MAX);
    exit(1);
}

long nv_win_title(long h, const char *t) { NvWinSpec *s = nvw_get(h); if (s) { free(s->title); s->title = nvw_dup(t); } return 0; }
long nv_win_titlebar(long h, long on) { NvWinSpec *s = nvw_get(h); if (s) s->titlebar = on != 0; return 0; }
long nv_win_size(long h, long w, long ht) { NvWinSpec *s = nvw_get(h); if (s) { s->w = w; s->h = ht; } return 0; }
long nv_win_min_size(long h, long w, long ht) { NvWinSpec *s = nvw_get(h); if (s) { s->minw = w; s->minh = ht; } return 0; }
long nv_win_max_size(long h, long w, long ht) { NvWinSpec *s = nvw_get(h); if (s) { s->maxw = w; s->maxh = ht; } return 0; }
long nv_win_buttons(long h, long top, long left) { NvWinSpec *s = nvw_get(h); if (s) { s->buttons = 1; s->btop = top; s->bleft = left; } return 0; }
long nv_win_buttons_off(long h) { NvWinSpec *s = nvw_get(h); if (s) s->buttons = 0; return 0; }
/* which: 1 = minimise, 2 = maximise, 3 = close */
long nv_win_button_off(long h, long which) {
    NvWinSpec *s = nvw_get(h);
    if (!s) return 0;
    /* 1..3 = greyed out (Apple style), 11..13 = disappears */
    int v = which >= 10 ? 2 : 1;
    switch (which % 10) { case 1: s->hide_min = v; break; case 2: s->hide_max = v; break; case 3: s->hide_close = v; break; }
    return 0;
}
long nv_win_opacity(long h, long v) { NvWinSpec *s = nvw_get(h); if (s) s->opacity = v; return 0; }
/* blur: v = -200 is  blur  without a number (the material blur of the system); 0..10000 is  blur N  (N x100, the gaussian blur) */
long nv_win_blur(long h, long v) {
    NvWinSpec *s = nvw_get(h);
    if (!s) return 0;
    if (v == -200) { s->blur_mode = 1; s->blur = -1; }
    else { s->blur_mode = 2; s->blur = v < 0 ? 0 : v; }
    return 0;
}
/* theme: mode 0 not written, 1 one colour (light = dark), 2 default, 3 invert, 4 light + dark; each colour r g b (0..255) a (0..100) */
long nv_win_theme(long h, long mode, long lr, long lg, long lb, long la, long dr, long dg, long db, long da) {
    NvWinSpec *s = nvw_get(h);
    if (!s) return 0;
    s->theme_mode = (int)mode;
    s->theme_l[0] = lr; s->theme_l[1] = lg; s->theme_l[2] = lb; s->theme_l[3] = la;
    s->theme_d[0] = dr; s->theme_d[1] = dg; s->theme_d[2] = db; s->theme_d[3] = da;
    return 0;
}
long nv_win_radius(long h, long a, long b, long c, long d) {
    NvWinSpec *s = nvw_get(h);
    if (s) { s->has_radius = 1; s->radius[0] = a; s->radius[1] = b; s->radius[2] = c; s->radius[3] = d; }
    return 0;
}
long nv_win_border(long h, long w) { NvWinSpec *s = nvw_get(h); if (s) { s->border_mode = 2; s->border_w = w; } return 0; }
long nv_win_border_off(long h) { NvWinSpec *s = nvw_get(h); if (s) s->border_mode = 1; return 0; }
long nv_win_border_color(long h, const char *hex) { NvWinSpec *s = nvw_get(h); if (s) { free(s->border_color); s->border_color = nvw_dup(hex); } return 0; }
long nv_win_appicon(long h, const char *light, const char *dark) {
    NvWinSpec *s = nvw_get(h);
    if (s) { free(s->icon_light); free(s->icon_dark); s->icon_light = (light && *light) ? nvw_dup(light) : NULL; s->icon_dark = (dark && *dark) ? nvw_dup(dark) : NULL; }
    return 0;
}
/* drag: top left right bottom = the width of the zone along that edge x100, -1 = not written; all = 1 for  drag all  */
long nv_win_drag(long h, long t, long l, long r, long b, long all) {
    NvWinSpec *s = nvw_get(h);
    if (s) { s->drag_set = 1; s->drag_t = t; s->drag_l = l; s->drag_r = r; s->drag_b = b; s->drag_all = all != 0; }
    return 0;
}
/* which: 1 = remember size, 2 = remember position */
long nv_win_remember(long h, long which) {
    NvWinSpec *s = nvw_get(h);
    if (s) { if (which == 1) s->remember_size = 1; else if (which == 2) s->remember_pos = 1; }
    return 0;
}
long nv_win_keep_running(long h, long on) { NvWinSpec *s = nvw_get(h); if (s) s->keep_running = on != 0; return 0; }

int nvw_parse_hex(const char *str, double *r, double *g, double *b) {
    if (!str) return 0;
    if (*str == '#') str++;
    size_t n = strlen(str);
    if (n != 3 && n != 6) return 0;
    int v[6];
    for (size_t i = 0; i < n; i++) {
        char c = str[i];
        if (c >= '0' && c <= '9') v[i] = c - '0';
        else if (c >= 'a' && c <= 'f') v[i] = c - 'a' + 10;
        else if (c >= 'A' && c <= 'F') v[i] = c - 'A' + 10;
        else return 0;
    }
    if (n == 3) { *r = (v[0] * 17) / 255.0; *g = (v[1] * 17) / 255.0; *b = (v[2] * 17) / 255.0; }
    else { *r = (v[0] * 16 + v[1]) / 255.0; *g = (v[2] * 16 + v[3]) / 255.0; *b = (v[4] * 16 + v[5]) / 255.0; }
    return 1;
}

void nvw_theme_colour(const NvWinSpec *s, int dark, long out[4]) {
    out[0] = out[1] = out[2] = 0; out[3] = -1;
    if (s->theme_mode == 1) { for (int i = 0; i < 4; i++) out[i] = s->theme_l[i]; }
    else if (s->theme_mode == 2 || s->theme_mode == 3) {
        int use_dark_colour = (s->theme_mode == 2) ? dark : !dark;        /* invert = the colour of the other mode */
        out[0] = out[1] = use_dark_colour ? 0x1C : 0xFF;
        out[2] = use_dark_colour ? 0x1E : 0xFF;
        out[3] = 100;
    }
    else if (s->theme_mode == 4) { const long *c = dark ? s->theme_d : s->theme_l; for (int i = 0; i < 4; i++) out[i] = c[i]; }
}

static void nvw_colour_text(FILE *o, const long c[4]) {
    fprintf(o, "#%02lX%02lX%02lX", c[0], c[1], c[2]);
    if (c[3] < 100) fprintf(o, " alpha %ld", c[3]);
}

static void nvw_num(FILE *o, long x100) {
    if (x100 % 100 == 0) fprintf(o, "%ld", x100 / 100);
    else fprintf(o, "%ld.%02ld", x100 / 100, (x100 < 0 ? -x100 : x100) % 100);
}

void nvw_dump(FILE *o, NvWinSpec *s, int number) {
    fprintf(o, "window %d\n", number);
    if (s->name && strcmp(s->name, "main")) fprintf(o, "  name: \"%s\"%s\n", s->name, s->instance > 0 ? "" : "");
    if (s->instance > 0) fprintf(o, "  instance: %d (of \"%s\")\n", s->instance + 1, s->name);
    fprintf(o, "  title: %s%s%s\n", s->title[0] ? "\"" : "", s->title[0] ? s->title : "none", s->title[0] ? "\"" : "");
    fprintf(o, "  titlebar: %s\n", s->titlebar ? "shown" : "hidden");
    fprintf(o, "  size: "); nvw_num(o, s->w); fprintf(o, " x "); nvw_num(o, s->h); fprintf(o, "\n");
    fprintf(o, "  min size: "); if (s->minw < 0) fprintf(o, "not set"); else { nvw_num(o, s->minw); fprintf(o, " x "); nvw_num(o, s->minh); } fprintf(o, "\n");
    fprintf(o, "  max size: "); if (s->maxw < 0) fprintf(o, "not set"); else { nvw_num(o, s->maxw); fprintf(o, " x "); nvw_num(o, s->maxh); } fprintf(o, "\n");
    fprintf(o, "  window buttons: ");
    if (!s->buttons) fprintf(o, "hidden");
    else {
        fprintf(o, "shown, top "); if (s->btop < 0) fprintf(o, "system"); else nvw_num(o, s->btop);
        fprintf(o, ", left "); if (s->bleft < 0) fprintf(o, "system"); else nvw_num(o, s->bleft);
        if (s->hide_min || s->hide_max || s->hide_close) {
            fprintf(o, ", hidden:");
            if (s->hide_min) fprintf(o, s->hide_min == 2 ? " minimise_button_disappear" : " minimise_button");
            if (s->hide_max) fprintf(o, s->hide_max == 2 ? " maximise_button_disappear" : " maximise_button");
            if (s->hide_close) fprintf(o, s->hide_close == 2 ? " close_button_disappear" : " close_button");
        }
    }
    fprintf(o, "\n");
    fprintf(o, "  opacity: "); if (s->opacity < 0) fprintf(o, "opaque"); else nvw_num(o, s->opacity);
    if (s->opacity_auto) fprintf(o, " (default: only blur was written)");
    fprintf(o, "\n");
    fprintf(o, "  blur: ");
    if (s->blur_mode == 1) fprintf(o, "material");
    else if (s->blur_mode == 2) { fprintf(o, "gauss "); nvw_num(o, s->blur); }
    else fprintf(o, "none");
    fprintf(o, "\n");
    fprintf(o, "  theme: ");
    if (s->theme_mode == 0) fprintf(o, "system");
    else if (s->theme_mode == 1) nvw_colour_text(o, s->theme_l);
    else if (s->theme_mode == 4) { fprintf(o, "light "); nvw_colour_text(o, s->theme_l); fprintf(o, ", dark "); nvw_colour_text(o, s->theme_d); }
    else {
        long l[4], d[4];
        nvw_theme_colour(s, 0, l); nvw_theme_colour(s, 1, d);
        fprintf(o, "%s (light ", s->theme_mode == 2 ? "default" : "invert"); nvw_colour_text(o, l); fprintf(o, ", dark "); nvw_colour_text(o, d); fprintf(o, ")");
    }
    fprintf(o, "\n");
    fprintf(o, "  radius: ");
    if (!s->has_radius) fprintf(o, "system");
    else { static const int ord[4] = {0, 1, 3, 2}; for (int i = 0; i < 4; i++) { if (i) fprintf(o, " "); nvw_num(o, s->radius[ord[i]]); } }
    fprintf(o, "\n");
    fprintf(o, "  border: ");
    if (s->border_mode == 0) fprintf(o, "system");
    else if (s->border_mode == 1) fprintf(o, "none");
    else { fprintf(o, "width "); nvw_num(o, s->border_w); }
    fprintf(o, ", color %s\n", s->border_color ? s->border_color : "default");
    fprintf(o, "  appicon: ");
    if (!s->icon_light && !s->icon_dark) fprintf(o, "none");
    else fprintf(o, "light %s, dark %s", s->icon_light ? s->icon_light : "(the dark one)", s->icon_dark ? s->icon_dark : "(the light one)");
    fprintf(o, "\n");
    fprintf(o, "  keep running: %s\n", s->keep_running ? "yes" : "no");
    if (s->drag_set) {
        fprintf(o, "  drag: ");
        if (s->drag_all) fprintf(o, "all");
        else {
            const char *nm[4] = {"top", "left", "right", "bottom"};
            const long v[4] = {s->drag_t, s->drag_l, s->drag_r, s->drag_b};
            int first = 1;
            for (int i = 0; i < 4; i++) if (v[i] >= 0) { if (!first) fprintf(o, " "); fprintf(o, "%s ", nm[i]); nvw_num(o, v[i]); first = 0; }
            if (first) fprintf(o, "none");
        }
        fprintf(o, "\n");
    }
    if (s->remember_size || s->remember_pos) fprintf(o, "  remember: %s%s%s\n", s->remember_size ? "size" : "", s->remember_size && s->remember_pos ? " + " : "", s->remember_pos ? "position" : "");
    /* B9: only what was written (a one-window program prints nothing new) */
    int is_main = s->name && !strcmp(s->name, "main");
    if (s->floating) fprintf(o, "  float: yes\n");
    if (s->modal) fprintf(o, "  modal: yes%s", s->parent >= 0 ? "" : "\n");
    if (s->modal && s->parent >= 0) fprintf(o, " (window %d takes no input while it is open)\n", s->parent + 1);
    if (s->parent_name) fprintf(o, "  child of: \"%s\"%s", s->parent_name, s->parent >= 0 ? "" : " (not open)\n");
    if (s->parent_name && s->parent >= 0) fprintf(o, " (window %d)\n", s->parent + 1);
    if (s->close_with_parent) fprintf(o, "  closes with parent: yes\n");
    if (s->quit_on_close) fprintf(o, "  quit when closed: yes\n");
    if (s->screen) fprintf(o, "  on screen: %d\n", s->screen);
    if (s->starts_open && !is_main) fprintf(o, "  starts open: yes\n");
    if (is_main && !s->many) fprintf(o, "  only one window: yes (no New Window)\n");
    if (!is_main && s->many) fprintf(o, "  many windows: yes (every open_window makes a new one)\n");
}

double nvw_bar(const NvWinSpec *s) { return (s->drag_set && s->drag_t >= 0) ? s->drag_t / 100.0 : 28.0; }

int nvw_drag_hit(const NvWinSpec *s, double w, double h, double x, double y) {
    if (!s->drag_set) return 0;
    if (x < 0 || y < 0 || x >= w || y >= h) return 0;
    if (s->drag_all) return 1;
    if (s->drag_t >= 0 && y < s->drag_t / 100.0) return 1;
    if (s->drag_b >= 0 && y >= h - s->drag_b / 100.0) return 1;
    if (s->drag_l >= 0 && x < s->drag_l / 100.0) return 1;
    if (s->drag_r >= 0 && x >= w - s->drag_r / 100.0) return 1;
    return 0;
}

static double nvw_min(double a, double b) { return a < b ? a : b; }
static double nvw_max(double a, double b) { return a > b ? a : b; }
static double nvw_overlap(double a0, double a1, double b0, double b1) { double d = nvw_min(a1, b1) - nvw_max(a0, b0); return d > 0 ? d : 0; }

int nvw_clamp_pos(double x, double y, double w, double h, const double *scr, int n, double bar, double *ox, double *oy) {
    *ox = x; *oy = y;
    if (n <= 0 || !scr) return 0;
    if (bar > h) bar = h;
    double need_w = nvw_min(60.0, w), need_h = nvw_min(20.0, bar);
    for (int i = 0; i < n; i++) {
        const double *r = scr + 4 * i;
        double ow = nvw_overlap(x, x + w, r[0], r[0] + r[2]);
        double oh = nvw_overlap(y, y + bar, r[1], r[1] + r[3]);
        if (ow >= need_w && oh >= need_h) return 0;          /* the title bar can be grabbed on this screen */
    }
    int best = 0; double best_area = -1;
    for (int i = 0; i < n; i++) {
        const double *r = scr + 4 * i;
        double a = nvw_overlap(x, x + w, r[0], r[0] + r[2]) * nvw_overlap(y, y + h, r[1], r[1] + r[3]);
        if (a > best_area) { best_area = a; best = i; }
    }
    const double *r = scr + 4 * best;
    double nx = x, ny = y;
    if (w >= r[2]) nx = r[0]; else nx = nvw_min(nvw_max(x, r[0]), r[0] + r[2] - w);
    if (h >= r[3]) ny = r[1]; else ny = nvw_min(nvw_max(y, r[1]), r[1] + r[3] - h);
    *ox = nx; *oy = ny;
    return nx != x || ny != y;
}

long nv_win_run(long h) {
    NvWinSpec *s = nvw_get(h);
    if (!s) return 1;
    /* blur written (either form) and opacity not written: opacity 80, so the colour does not hide the blur and the two work apart */
    if (s->opacity < 0 && s->blur_mode) { s->opacity = 8000; s->opacity_auto = 1; }
    if (getenv("NV_WIN_DUMP")) {
        double ol, orr, ot, ob;
        nvp_outer(&ol, &orr, &ot, &ob);
        nvw_dump(stdout, s, (int)h + 1);
        if (ol + orr + ot + ob > 0) fprintf(stdout, "window with the open outpanels: %g x %g (content %g x %g)\n", s->w / 100.0 + ol + orr, s->h / 100.0 + ot + ob, s->w / 100.0, s->h / 100.0);
        nvp_dump(stdout, s->w / 100.0 + ol + orr, s->h / 100.0 + ot + ob);
        nvm_dump(stdout);
        fflush(stdout); return 0;
    }
    int rc = nvw_backend_run(s);
    return rc;
}

/* B3: a program with  panel(..).show { }  does not call nv_win_run: nivc writes  while win_frame(__window) { .. the show bodies .. }  and every pass of the
   loop is one frame (the redraw).  Test run (NV_WIN_DUMP): NV_WIN_FRAMES frames (default 2: frame 2 sees NV_WIN_CLICK / NV_WIN_HOVER), then the dump of
   the window, the panels and the buttons of the last frame.  A real run: the system part draws the frame before and waits for the next event.
   B9: every OPEN window has its own widgets and panels.  The show bodies of a window run inside  while win_next(kind) { }  (nv_win_next enters each window of the
   kind); this function handles all the windows at the end of the pass: the size, the real windows that must be opened / closed / raised, the drawing, one event wait. */
static void nvw_sizes(int w, int frame, double *ew, double *eh, double *ol, double *orr, double *ot, double *ob) {
    NvWinSpec *s = &nvw_specs[w];
    nvp_outer(ol, orr, ot, ob);
    *ew = s->w / 100.0 + *ol + *orr; *eh = s->h / 100.0 + *ot + *ob;
    if (frame > 0 && s->opened) { double cw, ch; if (nvw_backend_content_size_of(w, &cw, &ch)) { *ew = cw; *eh = ch; } }   /* the window as it is now (resize / full screen), not as it was asked for */
}
static void nvw_dump_one(int w) {
    NvWinSpec *s = &nvw_specs[w];
    double ew, eh, ol, orr, ot, ob;
    nvw_enter(w);
    nvw_sizes(w, 0, &ew, &eh, &ol, &orr, &ot, &ob);
    nvb_set_win(ew, eh);
    nvw_dump(stdout, s, w + 1);
    if (ol + orr + ot + ob > 0) fprintf(stdout, "window with the open outpanels: %g x %g (content %g x %g)\n", ew, eh, s->w / 100.0, s->h / 100.0);
    nvp_dump(stdout, ew, eh); nvb_dump(stdout, ew, eh);
}
long nv_win_frame(long h) {
    static int frame = 0;
    NvWinSpec *s = nvw_get(h);
    if (!s) return 0;
    int dump = getenv("NV_WIN_DUMP") != NULL;
    if (app_quit && !dump) { for (int w = 0; w < NVW_MAX; w++) if (nvw_specs[w].used && nvw_specs[w].opened) { nvw_backend_close(w); nvw_specs[w].opened = 0; } return 0; }
    if (frame == 0 && s->opacity < 0 && s->blur_mode) { s->opacity = 8000; s->opacity_auto = 1; }
    if (dump) {
        const char *e = getenv("NV_WIN_FRAMES");
        int n = e ? atoi(e) : 2;
        if (n < 1) n = 1;
        for (int w = 0; w < NVW_MAX; w++) if (nvw_is_open_h(w)) { double ew, eh, a, b, c, d; nvw_enter(w); nvw_sizes(w, frame, &ew, &eh, &a, &b, &c, &d); nvb_set_win(ew, eh); }
        if (frame >= n || app_quit) {
            nvw_enter((int)h); nvw_enter(0);
            int used = 0; for (int w = 0; w < NVW_MAX; w++) if (nvw_specs[w].used) used++;
            for (int w = 0; w < NVW_MAX; w++) if (nvw_specs[w].used && (nvw_is_open_h(w) || w == 0)) nvw_dump_one(w);
            if (used > 1) {                       /* more than one window: one line that says which are open */
                printf("windows:");
                for (int w = 0; w < NVW_MAX; w++) if (nvw_specs[w].used) printf(" %d \"%s\"%s %s;", w + 1, nvw_label(w), nvw_specs[w].instance > 0 ? " (another)" : "", nvw_specs[w].is_open ? "open" : "closed");
                printf("\n");
            }
            nvi_dump(stdout);
            nvm_dump(stdout);
            fflush(stdout); return 0;
        }
        if (frame == 0) { nvw_enter((int)h); nvp_test_drags("NV_PNL_DRAG_F1"); }        /* test only: a drag that happens before the first show (so a later hide / show can be checked) */
        frame++;
        nvm_dump_begin_frame(frame);
        for (int w = 0; w < NVW_MAX; w++) if (nvw_is_open_h(w)) {
            nvw_enter(w);
            snprintf(nvb_env_sfx, sizeof nvb_env_sfx, "%s", nvw_blocked(w) ? "_blocked" : (w == 0 ? "" : "_"));
            if (w > 0 && !nvw_blocked(w)) snprintf(nvb_env_sfx, sizeof nvb_env_sfx, "_%d", w + 1);
            nvb_begin_frame(frame);
        }
        nvb_env_sfx[0] = 0;
        nvw_enter((int)h);
        return 1;
    }
    /* a real run: the windows that are open, as the system part has them */
    for (int w = 0; w < NVW_MAX; w++) {
        NvWinSpec *q = &nvw_specs[w];
        if (!q->used || !q->is_open || !q->opened) continue;
        double ew, eh, ol, orr, ot, ob;
        nvw_enter(w);
        nvw_sizes(w, frame, &ew, &eh, &ol, &orr, &ot, &ob);
        nvb_set_win(ew, eh);
        /* an outpanel opened or closed since the last frame: the window grows / shrinks by the difference */
        if (frame > 0 && q->ob_init && (ol != q->ob_l || orr != q->ob_r || ot != q->ob_t || ob != q->ob_b)) {
            nvw_backend_grow(q, ol - q->ob_l, orr - q->ob_r, ot - q->ob_t, ob - q->ob_b);
            q->ob_l = ol; q->ob_r = orr; q->ob_t = ot; q->ob_b = ob;
        } else if (!q->ob_init || frame == 0) { q->ob_l = ol; q->ob_r = orr; q->ob_t = ot; q->ob_b = ob; q->ob_init = 1; }
        if (frame > 0) nvb_place(ew, eh);
        /* a click lives for exactly one frame of the program: the one that runs after the event.  The old clicks are cleared BEFORE the events are taken */
        nvi_clear_flags(); nvt_clear_events();          /* B16: also the right / double / pressed / .. flags of this window */
    }
    nvm_sync(); nvm_clear_events();          /* B14: the clicks of the Mac menus / drops of the old frame end; what the program asked of the Mac (menus, cursor ..) is shown */
    /* windows to open / close / raise (the first window is made by the first nvw_backend_frame) */
    if (frame > 0) for (int w = 0; w < NVW_MAX; w++) {
        NvWinSpec *q = &nvw_specs[w];
        if (!q->used) continue;
        if (q->close_req) { if (q->opened) nvw_backend_close(w); q->opened = 0; q->close_req = 0; }
        else if (q->is_open && !q->opened) { nvw_backend_open(w, q); q->opened = 1; q->ob_init = 0; }
        if (q->focus_req) { if (q->opened) nvw_backend_focus(w); q->focus_req = 0; }
    }
    NvWinSpec first = *s;                    /* the first frame opens the window big enough for the outpanels that are open from the start */
    if (frame == 0) {
        double ol, orr, ot, ob; nvw_enter((int)h); nvp_outer(&ol, &orr, &ot, &ob);
        first.w += (long)((ol + orr) * 100.0 + 0.5); first.h += (long)((ot + ob) * 100.0 + 0.5);
        s->ob_l = ol; s->ob_r = orr; s->ob_t = ot; s->ob_b = ob; s->ob_init = 1;
    }
    int rc = nvw_backend_frame(frame == 0 ? &first : s, frame == 0);
    if (frame == 0) s->opened = 1;
    frame++;
    if (rc) for (int w = 0; w < NVW_MAX; w++) if (nvw_specs[w].used && nvw_specs[w].is_open) { nvw_enter(w); nvb_begin_frame(frame); }
    if (app_quit) return 0;
    return rc;
}
