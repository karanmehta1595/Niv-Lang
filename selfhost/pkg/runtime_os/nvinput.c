/* nvinput.c - keys and mouse (B16).  See nvinput.h.  Pure C: no system header besides libc. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <math.h>
#include "nvinput.h"
#include "nvbtn.h"
#include "nvtext.h"
#include "nvpanel.h"

const char *nvi_key_names[] = { "",
#define X(n) #n,
    NVK_LIST(X)
#undef X
};

static int ieq(const char *a, const char *b) { for (; *a && *b; a++, b++) if (tolower((unsigned char)*a) != tolower((unsigned char)*b)) return 0; return *a == *b; }
int nvi_key_code(const char *name) {
    if (!name || !*name) return 0;
    for (int i = 1; i < NVK_COUNT; i++) if (!strcmp(nvi_key_names[i], name)) return i;
    for (int i = 1; i < NVK_COUNT; i++) if (ieq(nvi_key_names[i], name)) return i;
    if (ieq(name, "return")) return NVK_Enter;
    if (ieq(name, "esc")) return NVK_Escape;
    return 0;
}
int nvi_mod_code(const char *n) {
    if (ieq(n, "cmd") || ieq(n, "command")) return NVK_CMD;
    if (ieq(n, "shift")) return NVK_SHIFT;
    if (ieq(n, "alt") || ieq(n, "option")) return NVK_ALT;
    if (ieq(n, "ctrl") || ieq(n, "control")) return NVK_CTRL;
    return 0;
}

/* ---------------------------------------------------------------- keys */
typedef struct { int code, down, repeat, mods, dmods, consumed; } KEv;
#define KMAX 64
static KEv pend[KMAX], cur[KMAX]; static int npend, ncur;
static int esc_pend, esc_cur;   /* an Esc key went down, even when a focused TextBox took it (the List rename reads it) */
static char ptyped[512], ctyped[512];
static char keydown[NVK_COUNT], consumed_down[NVK_COUNT]; static int keydown_mods[NVK_COUNT];
static int mods_now, mods_prev, mods_at_promote;

static void typed_add(const char *s) {
    if (!s || !*s) return;
    unsigned char c0 = (unsigned char)s[0];
    if (c0 < 32 || c0 == 127) return;                                                            /* Enter, Tab, Escape, Backspace are keys, not text */
    if (c0 == 0xEF && (unsigned char)s[1] >= 0x9C && (unsigned char)s[1] <= 0xA3) return;        /* U+F700..F8FF: the private letters AppKit gives to arrows and F-keys */
    size_t n = strlen(ptyped); if (n + strlen(s) < sizeof ptyped) strcat(ptyped, s);
}

/* the name the text engine knows for a key ("left", "a", "backspace") or NULL */
static const char *engine_name(int code, char *buf) {
    const char *n = nvi_key_names[code];
    if (code >= NVK_A && code <= NVK_Z) { buf[0] = (char)tolower((unsigned char)n[0]); buf[1] = 0; return buf; }
    if (code >= NVK_Num0 && code <= NVK_Num9) { buf[0] = n[3]; buf[1] = 0; return buf; }
    if (code >= NVK_Pad0 && code <= NVK_Pad9) { buf[0] = n[3]; buf[1] = 0; return buf; }
    switch (code) {
    case NVK_Up: return "up"; case NVK_Down: return "down"; case NVK_Left: return "left"; case NVK_Right: return "right";
    case NVK_Enter: case NVK_PadEnter: return "enter"; case NVK_Tab: return "tab"; case NVK_Escape: return "escape";
    case NVK_Backspace: return "backspace"; case NVK_Delete: return "delete"; case NVK_Home: return "home"; case NVK_End: return "end";
    case NVK_PageUp: return "pageup"; case NVK_PageDown: return "pagedown"; case NVK_Space: return "space";
    default: return NULL;
    }
}

static void record(int code, int down, int repeat, int mods, const char *chars, int consumed) {
    int dm = 0;
    if (code > 0 && code < NVK_COUNT) {
        if (down) { if (!repeat) { keydown[code] = 1; keydown_mods[code] = mods; consumed_down[code] = (char)consumed; } else consumed = consumed || consumed_down[code]; }
        else { dm = keydown_mods[code]; consumed = consumed_down[code]; keydown[code] = 0; consumed_down[code] = 0; }
    }
    mods_now = mods;
    if (npend < KMAX) { KEv *e = &pend[npend++]; e->code = code; e->down = down; e->repeat = repeat; e->mods = mods; e->dmods = down ? mods : dm; e->consumed = consumed; }
    if (down && !consumed && !(mods & (NVK_CMD | NVK_CTRL)) && chars && *chars) typed_add(chars);
}

int nvi_route_key(int code, int down, int repeat, int mods, const char *chars) {
    int consumed = 0;
    if (down && !repeat && code == NVK_Escape) esc_pend = 1;
    if (down && code > 0 && code < NVK_COUNT && nvterm_focus_slot() >= 0 && nvterm_key(code, mods, chars)) consumed = 1;       /* B39: a Terminal that has the keyboard takes the key (Tab, Ctrl+C, arrows ..) */
    else if (down && code > 0 && code < NVK_COUNT) {
        int plain = !(mods & (NVK_CMD | NVK_CTRL));
        if (nvt_focus_slot() >= 0) {
            char nb[8]; const char *en = engine_name(code, nb);
            if (plain && chars && *chars && (unsigned char)chars[0] >= 32 && chars[0] != 127 && !(code >= NVK_Up && code <= NVK_PageDown && code != NVK_Space) && !(code >= NVK_F1 && code <= NVK_F20) && (unsigned char)chars[0] != 0xEF) {
                /* a letter of the keyboard (also a Hindi one): the box types it; Alt + letter is a letter of the layout too */
                if (code != NVK_Enter && code != NVK_Tab && code != NVK_Escape && code != NVK_Backspace && code != NVK_Delete) { nvt_type(chars); consumed = 1; }
            }
            if (!consumed && en) {
                char spec[64]; spec[0] = 0;
                if (mods & NVK_CMD) strcat(spec, "cmd+");
                if (mods & NVK_CTRL) strcat(spec, "ctrl+");
                if (mods & NVK_ALT) strcat(spec, "alt+");
                if (mods & NVK_SHIFT) strcat(spec, "shift+");
                strcat(spec, en);
                if (nvt_key(spec)) consumed = 1;
            }
        }
        if (!consumed && code == NVK_Tab && !(mods & (NVK_CMD | NVK_ALT | NVK_CTRL))) {
            if (nvt_focus_next((mods & NVK_SHIFT) ? -1 : 1)) consumed = 1;
        }
    }
    record(code, down, repeat, mods, chars, consumed);
    return consumed;
}
void nvi_route_text(const char *s) {
    if (!s || !*s) return;
    if (nvterm_focus_slot() >= 0 && nvterm_type(s)) return;          /* B39 */
    if (nvt_focus_slot() >= 0) { nvt_type(s); return; }
    typed_add(s);
}
void nvi_mods_event(int mods) { mods_now = mods; }

static int in_codes(int code, long k1, long k2, long k3) { return code && (code == k1 || code == k2 || code == k3); }
long nvi_esc_raw(void) { return esc_cur; }
long nv_key_event(long mods, long k1, long k2, long k3, long ev) {
    int n = (k1 > 0) + (k2 > 0) + (k3 > 0);
    if (n == 0) {                                   /* only modifiers: Key(Cmd and Shift) */
        int now = mods_now == mods, prev = mods_prev == mods;
        if (ev == 0 || ev == 3) return now && !prev;
        if (ev == 1) return prev && !now;
        return now;
    }
    if (ev == 2) {
        for (int i = 0; i < 3; i++) { long k = i == 0 ? k1 : i == 1 ? k2 : k3; if (k > 0 && (k >= NVK_COUNT || !keydown[k])) return 0; }
        return mods_now == mods;
    }
    for (int i = 0; i < ncur; i++) {
        const KEv *e = &cur[i];
        if (e->consumed || !in_codes(e->code, k1, k2, k3)) continue;
        if (ev == 1) { if (!e->down && e->dmods == mods) return 1; continue; }
        if (!e->down || e->mods != mods) continue;
        if (ev == 0 && e->repeat) continue;
        int ok = 1;
        for (int j = 0; j < 3; j++) { long k = j == 0 ? k1 : j == 1 ? k2 : k3; if (k > 0 && k != e->code && (k >= NVK_COUNT || !keydown[k])) ok = 0; }
        if (ok) return 1;
    }
    return 0;
}
long nv_key_down(long code) { return (code > 0 && code < NVK_COUNT && keydown[code]) ? 1 : 0; }
long nv_key_mods(long unused) { return mods_now; }
const char *nv_key_typed(long unused) { (void)unused; return strdup(ctyped); }

/* ---------------------------------------------------------------- mouse */
static double mx, my, lastx, lasty, pdx, pdy, cdx, cdy, psx, psy, csx, csy;
static int bdown[3], dw[3] = { -1, -1, -1 }, dp[3] = { -1, -1, -1 };
#define PF 8
static char pflag[NVP_MAX][PF];
char nvb_rclicked[NVB_MAX], nvb_mclicked[NVB_MAX], nvb_dclicked[NVB_MAX], nvb_pressed[NVB_MAX], nvb_released[NVB_MAX], nvb_dragged[NVB_MAX];

static int panel_hit(double x, double y) {
    static NvPRect r[NVP_MAX];
    double w, h; nvb_get_win(&w, &h);
    nvp_layout(w, h, r);
    int best = -1;
    for (int i = 0; i < NVP_MAX; i++) {
        if (!nvp_panels[i].used || !nvp_shown(i)) continue;
        if (x >= r[i].x && x < r[i].x + r[i].w && y >= r[i].y && y < r[i].y + r[i].h) best = i;      /* a later panel (written inside) is on top */
    }
    return best;
}
static void flag(int w, int p, int which) {
    char *tab[8] = { nvb_clicked, nvb_rclicked, nvb_mclicked, nvb_dclicked, nvb_pressed, nvb_released, nvb_dragged, nvb_hovered };
    if (w >= 0 && w < NVB_MAX) tab[which][w] = 1;
    if (p >= 0 && p < NVP_MAX) pflag[p][which] = 1;
}
void nvi_clear_flags(void) {
    memset(nvb_clicked, 0, sizeof nvb_clicked); memset(nvb_rclicked, 0, sizeof nvb_rclicked); memset(nvb_mclicked, 0, sizeof nvb_mclicked);
    memset(nvb_dclicked, 0, sizeof nvb_dclicked); memset(nvb_pressed, 0, sizeof nvb_pressed); memset(nvb_released, 0, sizeof nvb_released);
    memset(nvb_dragged, 0, sizeof nvb_dragged);
    for (int i = 0; i < NVP_MAX; i++) for (int k = 0; k < 7; k++) pflag[i][k] = 0;
}
int nvi_mouse_event(int kind, int button, double x, double y, int clicks) {
    if (button < 0 || button > 2) button = 0;
    if (button == 0) nvterm_mouse(kind == 1 ? 0 : kind == 3 ? 1 : kind == 2 ? 2 : -1, x, y, clicks, 0);       /* B39: Terminal: focus, selection, mouse of the program in it */
    int hit = nvb_hit_events(x, y), pan = panel_hit(x, y);
    memset(nvb_hovered, 0, sizeof nvb_hovered);
    for (int i = 0; i < NVP_MAX; i++) pflag[i][7] = 0;
    flag(hit, pan, 7);
    mx = x; my = y;
    if (kind == 1) {
        bdown[button] = 1; dw[button] = hit; dp[button] = pan;
        if (button == 0) { flag(hit, pan, 4); lastx = x; lasty = y; }
        return button == 0 && hit >= 0 && nvb_btns[hit].kind != 1;
    }
    if (kind == 3) {
        if (button == 0) { flag(dw[0], dp[0], 6); pdx += x - lastx; pdy += y - lasty; lastx = x; lasty = y; }
        return 0;
    }
    if (kind == 2) {
        bdown[button] = 0;
        if (button == 0) flag(dw[0], dp[0], 5);
        int w = dw[button], p = dp[button];
        int wsame = hit >= 0 && hit == w, psame = pan >= 0 && pan == p;
        int which = button == 0 ? 0 : button == 1 ? 1 : 2;
        flag(wsame ? hit : -1, psame ? pan : -1, which);
        if (button == 0 && wsame && nvb_btns[hit].url) nvb_open_url(nvb_btns[hit].url);          /* B11: a Link opens its page */
        if (button == 0 && clicks >= 2) flag(wsame ? hit : -1, psame ? pan : -1, 3);
        dw[button] = dp[button] = -1;
    }
    return 0;
}
void nvi_scroll_event(double dx, double dy) { psx += dx; psy += dy; }
long nv_mouse_pos(long a) { return (long)((a ? my : mx) * 100.0 + (mx < 0 ? -0.5 : 0.5)); }
long nv_mouse_delta(long a) { return (long)((a ? cdy : cdx) * 100.0); }
long nv_mouse_scroll(long a) { return (long)((a ? csy : csx) * 100.0); }
/* B16: the widget the left mouse button is held down on right now (-1 = none); the Mac draw code uses it for clicked(..) */
int nvi_down_widget(void) { return bdown[0] ? dw[0] : -1; }
long nv_mouse_down(long b) { return (b >= 0 && b < 3) ? bdown[b] : 0; }
long nv_btn_event(long id, long which) {
    char *tab[8] = { nvb_clicked, nvb_rclicked, nvb_mclicked, nvb_dclicked, nvb_pressed, nvb_released, nvb_dragged, nvb_hovered };
    if (id < 0 || id >= NVB_MAX || which < 0 || which > 7) return 0;
    return tab[which][id] ? 1 : 0;
}
long nv_pnl_event(long which) {
    int p = nvb_current_panel();
    if (p < 0 || p >= NVP_MAX || which < 0 || which > 7) return 0;
    return pflag[p][which] ? 1 : 0;
}

/* ---------------------------------------------------------------- the frame */
static void parse_spec(char *s, int *mods, int *code) {      /* "Cmd+Shift+F" */
    *mods = 0; *code = 0;
    char *sp = NULL;
    for (char *t = strtok_r(s, "+", &sp); t; t = strtok_r(NULL, "+", &sp)) {
        int m = nvi_mod_code(t);
        if (m) *mods |= m;
        else { int c = nvi_key_code(t); if (c) *code = c; else fprintf(stderr, "NV_WIN_KEYS: '%s' is not a key name or a modifier (Cmd Shift Alt Ctrl)\n", t); }
    }
}
static char *trim(char *s) { while (*s == ' ') s++; char *e = s + strlen(s); while (e > s && e[-1] == ' ') *--e = 0; return s; }
static void unesc(char *s) { char *w = s; for (char *r = s; *r; r++) { if (*r == '\\' && r[1]) { r++; *w++ = *r == 'n' ? '\n' : *r == 'p' ? '|' : *r == 's' ? ';' : *r; } else *w++ = *r; } *w = 0; }
static int nums(const char *s, double *v, int n) { int k = 0; const char *p = s; while (k < n) { char *end; double d = strtod(p, &end); if (end == p) break; v[k++] = d; p = end; while (*p == ',' || *p == ' ') p++; } return k; }

/* NV_WIN_KEYS="down Cmd+Shift+F | up F | tap Num5 | repeat Space | mods Shift | type hello"   ('tap' = down then up) */
static void script_keys(const char *name) {
    const char *e = getenv(name); if (!e || !*e) return;
    char *all = strdup(e), *sp = NULL;
    for (char *st = strtok_r(all, "|", &sp); st; st = strtok_r(NULL, "|", &sp)) {
        st = trim(st);
        char *arg = strchr(st, ' '); if (arg) *arg++ = 0; else arg = st + strlen(st);
        arg = trim(arg);
        char spec[128]; snprintf(spec, sizeof spec, "%s", arg);
        int mods, code;
        if (!strcmp(st, "type")) { char *a = strdup(arg); unesc(a); nvi_route_text(a); free(a); continue; }
        parse_spec(spec, &mods, &code);
        char ch[2] = { 0, 0 };
        if (code >= NVK_A && code <= NVK_Z) ch[0] = (char)((mods & NVK_SHIFT) ? nvi_key_names[code][0] : tolower((unsigned char)nvi_key_names[code][0]));
        else if (code >= NVK_Num0 && code <= NVK_Num9) ch[0] = nvi_key_names[code][3];
        else if (code == NVK_Space) ch[0] = ' ';
        if (mods & (NVK_CMD | NVK_CTRL)) ch[0] = 0;
        if (!strcmp(st, "mods")) { nvi_mods_event(mods); }
        else if (!strcmp(st, "down")) { if (code) nvi_route_key(code, 1, 0, mods, ch); else nvi_mods_event(mods); }
        else if (!strcmp(st, "repeat")) { if (code) nvi_route_key(code, 1, 1, mods, ch); }
        else if (!strcmp(st, "up")) { if (code) nvi_route_key(code, 0, 0, mods, ""); }
        else if (!strcmp(st, "tap")) { if (code) { nvi_route_key(code, 1, 0, mods, ch); nvi_route_key(code, 0, 0, mods, ""); } }
        else fprintf(stderr, "NV_WIN_KEYS: '%s' is not a step (down, up, tap, repeat, mods, type)\n", st);
    }
    free(all);
}
/* NV_WIN_MOUSE="move 10,10 | down 10,10 | up 10,10 | click 5,5 | rclick 5,5 | mclick 5,5 | dclick 5,5 | drag 5,5,50,5 | scroll 0,-3"  (x, y from the window's top left) */
static void script_mouse(const char *name) {
    const char *e = getenv(name); if (!e || !*e) return;
    char *all = strdup(e), *sp = NULL;
    for (char *st = strtok_r(all, "|", &sp); st; st = strtok_r(NULL, "|", &sp)) {
        st = trim(st);
        char *arg = strchr(st, ' '); if (arg) *arg++ = 0; else arg = st + strlen(st);
        double v[4]; int k = nums(arg, v, 4);
        int b = !strcmp(st, "rclick") ? 1 : !strcmp(st, "mclick") ? 2 : 0;
        if (!strcmp(st, "move") && k >= 2) nvi_mouse_event(0, 0, v[0], v[1], 0);
        else if (!strcmp(st, "dragto") && k >= 2) nvi_mouse_event(3, 0, v[0], v[1], 1);   /* a move with the left button held (use it in the frames between down and up) */
        else if (!strcmp(st, "down") && k >= 2) nvi_mouse_event(1, 0, v[0], v[1], 1);
        else if (!strcmp(st, "up") && k >= 2) nvi_mouse_event(2, 0, v[0], v[1], 1);
        else if ((!strcmp(st, "click") || !strcmp(st, "rclick") || !strcmp(st, "mclick")) && k >= 2) { nvi_mouse_event(0, 0, v[0], v[1], 0); nvi_mouse_event(1, b, v[0], v[1], 1); nvi_mouse_event(2, b, v[0], v[1], 1); }
        else if (!strcmp(st, "dclick") && k >= 2) { nvi_mouse_event(0, 0, v[0], v[1], 0); nvi_mouse_event(1, 0, v[0], v[1], 1); nvi_mouse_event(2, 0, v[0], v[1], 1); nvi_mouse_event(1, 0, v[0], v[1], 2); nvi_mouse_event(2, 0, v[0], v[1], 2); }
        else if (!strcmp(st, "drag") && k >= 4) { nvi_mouse_event(0, 0, v[0], v[1], 0); nvi_mouse_event(1, 0, v[0], v[1], 1); nvi_mouse_event(3, 0, (v[0] + v[2]) / 2, (v[1] + v[3]) / 2, 1); nvi_mouse_event(3, 0, v[2], v[3], 1); nvi_mouse_event(2, 0, v[2], v[3], 1); }
        else if (!strcmp(st, "scroll") && k >= 2) { nvi_scroll_event(v[0], v[1]); nvterm_scroll(mx, my, v[0], v[1]); }
        else fprintf(stderr, "NV_WIN_MOUSE: '%s' needs numbers and is one of: move dragto down up click rclick mclick dclick drag scroll\n", st);
    }
    free(all);
}

void nvi_begin_frame(int frame) {
    if (getenv("NV_WIN_DUMP") && frame >= 2) {
        char n[32];
        if (frame == 2) snprintf(n, sizeof n, "NV_WIN_KEYS"); else snprintf(n, sizeof n, "NV_WIN_KEYS%d", frame);
        script_keys(n);
        if (frame == 2) snprintf(n, sizeof n, "NV_WIN_MOUSE"); else snprintf(n, sizeof n, "NV_WIN_MOUSE%d", frame);
        script_mouse(n);
    }
    esc_cur = esc_pend; esc_pend = 0;
    memcpy(cur, pend, sizeof(KEv) * (size_t)npend); ncur = npend; npend = 0;
    memcpy(ctyped, ptyped, sizeof ctyped); ptyped[0] = 0;
    cdx = pdx; cdy = pdy; pdx = pdy = 0; csx = psx; csy = psy; psx = psy = 0;
    mods_prev = mods_at_promote; mods_at_promote = mods_now;
}

void nvi_dump(FILE *o) {
    int any = ncur > 0 || ctyped[0] || cdx != 0 || cdy != 0 || csx != 0 || csy != 0;
    for (int i = 0; i < NVP_MAX && !any; i++) for (int k = 0; k < 8; k++) if (pflag[i][k]) any = 1;
    if (!any) return;
    static const char *wn[8] = { "clicked", "right_clicked", "middle_clicked", "double_clicked", "pressed", "released", "dragged", "hovered" };
    for (int i = 0; i < ncur; i++) {
        const KEv *e = &cur[i];
        fprintf(o, "key %s: %s%s%s%s%s%s%s\n", e->down ? (e->repeat ? "repeat" : "down") : "up", (e->mods & NVK_CMD) ? "Cmd+" : "", (e->mods & NVK_CTRL) ? "Ctrl+" : "", (e->mods & NVK_ALT) ? "Alt+" : "",
                (e->mods & NVK_SHIFT) ? "Shift+" : "", e->code ? nvi_key_names[e->code] : "(modifiers)", e->consumed ? " (taken by a TextBox / Tab focus)" : "", "");
    }
    if (ctyped[0]) fprintf(o, "typed text: \"%s\"\n", ctyped);
    if (cdx != 0 || cdy != 0) fprintf(o, "mouse drag: %g, %g\n", cdx, cdy);
    if (csx != 0 || csy != 0) fprintf(o, "mouse scroll: %g, %g\n", csx, csy);
    for (int i = 0; i < NVP_MAX; i++) {
        int a = 0; for (int k = 0; k < 8; k++) if (pflag[i][k]) a = 1;
        if (!a) continue;
        fprintf(o, "panel %d events:", i + 1);
        for (int k = 0; k < 8; k++) if (pflag[i][k]) fprintf(o, " %s", wn[k]);
        fprintf(o, "\n");
    }
}
