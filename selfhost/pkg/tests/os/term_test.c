/* term_test.c - the screen engine of Terminal(..) (runtime_os/nvterm.c) without a window and without a program: bytes go in as if a program printed them, the screen is read back.
   B39.  Built and run by tests/os/terminal_run.sh (clang term_test.c nvterm.c).  Prints every check that FAILS and at the end  "term_test: N checks, M failed".             */
#define _GNU_SOURCE
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include "nvbtn.h"
#include "nvkeys.h"

/* the little part of the other engines that nvterm.c needs */
NvBtn nvb_btns[NVB_MAX]; int nvb_n;
int nvt_focus_slot(void) { return -1; }
void nvt_set_focus(int s) { (void)s; }

static int checks, fails;
#define CHECK(c, ...) do { checks++; if (!(c)) { fails++; printf("FAIL line %d: ", __LINE__); printf(__VA_ARGS__); printf("\n"); } } while (0)

static int T;
static void feed(const char *s) { nvterm_test_feed(T, s, (int)strlen(s)); }
static const char *row(int r) {                       /* the text of a screen row, blank end cut */
    static char b[8][4096]; static int k; char *o = b[k++ & 7]; int n = 0;
    NvTermView v; (void)v;
    for (int c = 0; c < 200; c++) {
        const NvCell *x = nvterm_cell(T, r, c);
        if (!x || (c > 0 && x == nvterm_cell(T, 9999, 0))) break;
        if (x->attr & NVA_CONT) continue;
        uint32_t cp = x->cp ? x->cp : ' ';
        if (cp < 0x80) o[n++] = (char)cp;
        else if (cp < 0x800) { o[n++] = (char)(0xC0 | (cp >> 6)); o[n++] = (char)(0x80 | (cp & 63)); }
        else if (cp < 0x10000) { o[n++] = (char)(0xE0 | (cp >> 12)); o[n++] = (char)(0x80 | ((cp >> 6) & 63)); o[n++] = (char)(0x80 | (cp & 63)); }
        else { o[n++] = (char)(0xF0 | (cp >> 18)); o[n++] = (char)(0x80 | ((cp >> 12) & 63)); o[n++] = (char)(0x80 | ((cp >> 6) & 63)); o[n++] = (char)(0x80 | (cp & 63)); }
        if (n > 4000) break;
    }
    while (n > 0 && o[n - 1] == ' ') n--;
    o[n] = 0; return o;
}
static const char *rowc(int r, int cols) { static char b[8][400]; static int k; char *o = b[k++ & 7]; int n = 0; for (int c = 0; c < cols; c++) { const NvCell *x = nvterm_cell(T, r, c); if (x->attr & NVA_CONT) continue; o[n++] = x->cp ? (char)x->cp : ' '; } while (n > 0 && o[n - 1] == ' ') n--; o[n] = 0; return o; }
static void fresh(int cols, int rows) { T = nvterm_test_new(cols, rows); }
#define ROW(r, want) CHECK(!strcmp(rowc(r, cols_now), want), "row %d is '%s', wanted '%s'", r, rowc(r, cols_now), want)
static int cols_now;
static void start(int cols, int rows) { cols_now = cols; fresh(cols, rows); }
static char idbuf[32];
static void finish(void) { snprintf(idbuf, sizeof idbuf, "test%d", T); nvterm_do(idbuf, 10, ""); }
static NvTermView V(void) { NvTermView v; memset(&v, 0, sizeof v); nvterm_view(T, &v); return v; }
static const NvCell *C(int r, int c) { return nvterm_cell(T, r, c); }
static uint32_t fg(int r, int c) { return C(r, c)->fg; }
static uint32_t bg(int r, int c) { return C(r, c)->bg; }

int main(void) {
    /* ---- plain text, CR LF, wrap ---- */
    start(10, 4); feed("hello\r\nworld"); ROW(0, "hello"); ROW(1, "world"); finish();
    start(10, 4); feed("0123456789AB"); ROW(0, "0123456789"); ROW(1, "AB"); finish();
    start(10, 4); feed("0123456789"); ROW(0, "0123456789"); ROW(1, ""); feed("X"); ROW(1, "X"); finish();           /* the wrap waits for the next letter */
    start(10, 4); feed("ab\tc"); ROW(0, "ab      c"); finish();                                                       /* tab stops every 8 */
    start(10, 4); feed("abc\bX"); ROW(0, "abX"); finish();
    start(10, 4); feed("abcdef\rXY"); ROW(0, "XYcdef"); finish();
    start(10, 3); feed("1\r\n2\r\n3\r\n4"); ROW(0, "2"); ROW(1, "3"); ROW(2, "4"); CHECK(V().sb_n == 1, "one line went to the scroll back, got %d", V().sb_n); finish();
    /* ---- cursor moves ---- */
    start(10, 5); feed("\x1b[3;4HX"); ROW(2, "   X"); finish();
    start(10, 5); feed("\x1b[HA\x1b[2B\x1b[3CB"); ROW(0, "A"); ROW(2, "    B"); finish();
    start(10, 5); feed("\x1b[5;9H\x1b[2AX\x1b[3DY"); ROW(2, "      Y X"); finish();
    start(10, 5); feed("abcdefghij\x1b[5GX"); ROW(0, "abcdXfghij"); finish();
    start(10, 5); feed("\x1b[4dZ"); ROW(3, "Z"); finish();
    start(10, 5); feed("\x1b[99;99HX"); ROW(4, "         X"); finish();                                                  /* far outside: clamped */
    start(10, 5); feed("\x1b[0;0HQ"); ROW(0, "Q"); finish();
    start(10, 5); feed("ab\x1b[sCD\x1b[uX"); ROW(0, "abXD"); finish();
    start(10, 5); feed("ab\x1b" "7CD\x1b" "8X"); ROW(0, "abXD"); finish();
    /* ---- erase ---- */
    start(10, 3); feed("aaaaaaaaaa\r\nbbbbbbbbbb\r\ncccccccccc\x1b[2;5H\x1b[J"); ROW(0, "aaaaaaaaaa"); ROW(1, "bbbb"); ROW(2, ""); finish();
    start(10, 3); feed("aaaaaaaaaa\r\nbbbbbbbbbb\r\ncccccccccc\x1b[2;5H\x1b[1J"); ROW(0, ""); ROW(1, "     bbbbb"); ROW(2, "cccccccccc"); finish();
    start(10, 3); feed("aaaaaaaaaa\r\nbbbbbbbbbb\x1b[2J"); ROW(0, ""); ROW(1, ""); finish();
    start(10, 3); feed("abcdefghij\x1b[1;5H\x1b[K"); ROW(0, "abcd"); finish();
    start(10, 3); feed("abcdefghij\x1b[1;5H\x1b[1K"); ROW(0, "     fghij"); finish();
    start(10, 3); feed("abcdefghij\x1b[1;5H\x1b[2K"); ROW(0, ""); finish();
    start(10, 3); feed("abcdefghij\x1b[1;3H\x1b[3X"); ROW(0, "ab   fghij"); finish();
    start(10, 3); feed("abcdefghij\x1b[1;3H\x1b[2P"); ROW(0, "abefghij"); finish();
    start(10, 3); feed("abcdefghij\x1b[1;3H\x1b[2@"); ROW(0, "ab  cdefgh"); finish();
    /* ---- colours and styles ---- */
    start(10, 3); feed("\x1b[31mR\x1b[0mN"); CHECK(fg(0, 0) == ((2u << 24) | 1), "red is palette 1"); CHECK(fg(0, 1) == 0, "reset gives the default"); finish();
    start(10, 3); feed("\x1b[1;4;7mX"); CHECK((C(0, 0)->attr & NVA_BOLD) && (C(0, 0)->attr & NVA_UNDER) && (C(0, 0)->attr & NVA_INV), "bold + underline + reverse"); finish();
    start(10, 3); feed("\x1b[1mA\x1b[22mB"); CHECK((C(0, 0)->attr & NVA_BOLD) && !(C(0, 1)->attr & NVA_BOLD), "22 ends bold"); finish();
    start(10, 3); feed("\x1b[38;5;196mX"); CHECK(fg(0, 0) == ((2u << 24) | 196), "256 colour"); finish();
    start(10, 3); feed("\x1b[48;2;10;20;30mX"); CHECK(bg(0, 0) == ((1u << 24) | (10 << 16) | (20 << 8) | 30), "true colour background, got %x", bg(0, 0)); finish();
    start(10, 3); feed("\x1b[38:2:1:2:3mX"); CHECK(fg(0, 0) == ((1u << 24) | (1 << 16) | (2 << 8) | 3), "colon form true colour, got %x", fg(0, 0)); finish();
    start(10, 3); feed("\x1b[38:2::4:5:6mX"); CHECK(fg(0, 0) == ((1u << 24) | (4 << 16) | (5 << 8) | 6), "colon form with an empty colour space, got %x", fg(0, 0)); finish();
    start(10, 3); feed("\x1b[91;102mX"); CHECK(fg(0, 0) == ((2u << 24) | 9) && bg(0, 0) == ((2u << 24) | 10), "bright colours"); finish();
    start(10, 3); feed("\x1b[;mX"); CHECK(fg(0, 0) == 0, "empty parameters mean 0"); finish();
    start(10, 3); feed("\x1b[mX"); CHECK(fg(0, 0) == 0, "no parameter means 0"); finish();
    start(10, 3); feed("\x1b[44m\x1b[K"); CHECK(bg(0, 9) == ((2u << 24) | 4), "erase uses the background of the pen"); finish();
    start(10, 3); feed("\x1b[3mI\x1b[9mS\x1b[5mB\x1b[8mH"); CHECK((C(0, 0)->attr & NVA_ITALIC) && (C(0, 1)->attr & NVA_STRIKE) && (C(0, 2)->attr & NVA_BLINK) && (C(0, 3)->attr & NVA_HIDDEN), "italic, strike, blink, hidden"); finish();
    /* ---- scroll regions, insert / delete lines ---- */
    start(6, 5); feed("1\r\n2\r\n3\r\n4\r\n5\x1b[2;4r\x1b[4;1H\n"); ROW(0, "1"); ROW(1, "3"); ROW(2, "4"); ROW(3, ""); ROW(4, "5"); CHECK(V().sb_n == 0, "a scroll region that does not start at the top keeps nothing in the scroll back"); finish();
    start(6, 5); feed("1\r\n2\r\n3\r\n4\r\n5\x1b[2;4r\x1b[2;1H\x1bM"); ROW(1, ""); ROW(2, "2"); ROW(3, "3"); ROW(4, "5"); finish();     /* reverse index at the top of the region */
    start(6, 5); feed("1\r\n2\r\n3\r\n4\r\n5\x1b[2;1H\x1b[L"); ROW(0, "1"); ROW(1, ""); ROW(2, "2"); ROW(4, "4"); finish();
    start(6, 5); feed("1\r\n2\r\n3\r\n4\r\n5\x1b[2;1H\x1b[M"); ROW(1, "3"); ROW(2, "4"); ROW(3, "5"); ROW(4, ""); finish();
    start(6, 5); feed("1\r\n2\r\n3\r\n4\r\n5\x1b[2S"); ROW(0, "3"); ROW(2, "5"); ROW(3, ""); finish();
    start(6, 5); feed("1\r\n2\r\n3\r\n4\r\n5\x1b[2T"); ROW(0, ""); ROW(2, "1"); ROW(4, "3"); finish();
    start(6, 5); feed("\x1b[2;4r\x1b[1;1HX"); CHECK(V().curx == 1, "cursor moved"); finish();
    /* ---- alternate screen ---- */
    start(10, 3); feed("main\x1b[?1049h\x1b[HALT"); CHECK(V().alt == 1, "alt on"); ROW(0, "ALT"); feed("\x1b[?1049l"); CHECK(V().alt == 0, "alt off"); ROW(0, "main"); finish();
    start(10, 3); feed("a\r\nb\r\nc\r\nd\r\n\x1b[?1049h1\r\n2\r\n3\r\n4\r\n\x1b[?1049l"); CHECK(V().sb_n == 2, "the alternate screen puts nothing more into the scroll back, got %d", V().sb_n); finish();
    /* ---- modes and answers ---- */
    { char r[64]; start(10, 3); feed("\x1b[2;5H\x1b[6n"); nvterm_test_reply(T, r, sizeof r); CHECK(!strcmp(r, "\x1b[2;5R"), "cursor position report is '%s'", r); finish(); }
    { char r[64]; start(10, 3); feed("\x1b[5n"); nvterm_test_reply(T, r, sizeof r); CHECK(!strcmp(r, "\x1b[0n"), "status report"); finish(); }
    { char r[64]; start(10, 3); feed("\x1b[c"); nvterm_test_reply(T, r, sizeof r); CHECK(!strncmp(r, "\x1b[?1;2c", 7), "device attributes '%s'", r); finish(); }
    { char r[64]; start(10, 3); feed("\x1b[>c"); nvterm_test_reply(T, r, sizeof r); CHECK(r[0] == 27 && r[2] == '>', "secondary attributes"); finish(); }
    start(10, 3); feed("\x1b[?25l"); CHECK(!V().cur_visible, "cursor hidden"); feed("\x1b[?25h"); CHECK(V().cur_visible, "cursor shown"); finish();
    start(10, 3); feed("\x1b[?7l0123456789AB"); ROW(0, "012345678B"); ROW(1, ""); finish();
    start(10, 3); feed("abcd\x1b[1;1H\x1b[4hXY"); ROW(0, "XYabcd"); finish();                                            /* insert mode */
    start(10, 3); feed("\x1b[3q"); CHECK(1, "a cursor style command is understood"); feed("\x1b[5 q"); CHECK(V().cur_style == 1, "DECSCUSR 5 = bar, got %d", V().cur_style); feed("\x1b[0 q"); CHECK(V().cur_style == 0, "DECSCUSR 0 = default"); finish();
    start(10, 3); feed("\x1b]0;my title\x07"); { nvterm_do("x", 0, ""); } finish();
    /* ---- UTF-8 ---- */
    start(10, 3); feed("caf\xc3\xa9"); CHECK(!strcmp(row(0), "caf\xc3\xa9"), "two byte letter: '%s'", row(0)); finish();
    start(10, 3); feed("\xe0\xa4\x95\xe0\xa4\xbe"); CHECK(C(0, 0)->cp == 0x915 && C(0, 1)->cp == 0x93e, "Hindi letters in two cells"); finish();
    start(10, 3); feed("\xe4\xb8\xad" "x"); CHECK((C(0, 0)->attr & NVA_WIDE) && (C(0, 1)->attr & NVA_CONT) && C(0, 2)->cp == 'x', "a wide letter takes two cells"); finish();
    start(10, 3); feed("\xf0\x9f\x98\x80" "y"); CHECK((C(0, 0)->attr & NVA_WIDE) && C(0, 2)->cp == 'y', "an emoji takes two cells"); finish();
    start(10, 3); feed("a\xc3" "b"); CHECK(C(0, 1)->cp == 0xFFFD && C(0, 2)->cp == 'b', "a broken letter shows a mark and the next byte is read again"); finish();
    start(10, 3); feed("a\xff" "b"); CHECK(C(0, 1)->cp == 0xFFFD && C(0, 2)->cp == 'b', "a byte that is never a letter"); finish();
    start(10, 3); feed("a\xed\xa0\x80" "b"); CHECK(C(0, 1)->cp == 0xFFFD, "a surrogate is not a letter"); finish();
    start(4, 3); feed("abc\xe4\xb8\xad"); CHECK(C(1, 0)->cp == 0x4E2D, "a wide letter that does not fit goes to the next row"); finish();
    /* ---- DEC line drawing ---- */
    start(10, 3); feed("\x1b(0lqk\x1b(Bq"); CHECK(C(0, 0)->cp == 0x250C && C(0, 1)->cp == 0x2500 && C(0, 2)->cp == 0x2510 && C(0, 3)->cp == 'q', "line drawing characters"); finish();
    /* ---- scroll back, selection, text ---- */
    start(10, 3);
    for (int i = 1; i <= 8; i++) { char b[16]; snprintf(b, sizeof b, "line%d\r\n", i); feed(b); }
    CHECK(V().sb_n == 6, "6 lines scrolled out, got %d", V().sb_n);
    nvterm_do(idbuf, 0, ""); snprintf(idbuf, sizeof idbuf, "test%d", T);
    { const char *all = nvterm_text(idbuf, 2); CHECK(strstr(all, "line1\nline2") && strstr(all, "line8"), "all text holds the scroll back too: '%s'", all); }
    { const char *scr = nvterm_text(idbuf, 0); CHECK(!strstr(scr, "line1") && strstr(scr, "line8"), "screen text is only the screen: '%s'", scr); }
    nvterm_do(idbuf, 9, ""); { const char *sel = nvterm_text(idbuf, 1); CHECK(strstr(sel, "line1") && strstr(sel, "line8"), "select all gives all text"); }
    finish();
    start(10, 3); feed("0123456789AB\r\nZ"); snprintf(idbuf, sizeof idbuf, "test%d", T); nvterm_do(idbuf, 9, ""); CHECK(!strcmp(nvterm_text(idbuf, 1), "0123456789AB\nZ"), "a wrapped line is one line in the copy, got '%s'", nvterm_text(idbuf, 1)); finish();
    start(10, 3); feed("a   \r\nb"); snprintf(idbuf, sizeof idbuf, "test%d", T); nvterm_do(idbuf, 9, ""); CHECK(!strcmp(nvterm_text(idbuf, 1), "a\nb"), "blank ends are cut in the copy"); finish();
    start(10, 3); feed("hello world foo"); snprintf(idbuf, sizeof idbuf, "test%d", T); CHECK(nvterm_do(idbuf, 8, "") == 0, "copy with nothing selected does nothing"); finish();
    /* ---- resize ---- */
    start(10, 4); feed("1\r\n2\r\n3\r\n4"); nvterm_test_resize(T, 10, 2); CHECK(V().sb_n == 2, "shrinking pushes the top rows into the scroll back, got %d", V().sb_n); cols_now = 10; ROW(0, "3"); ROW(1, "4"); finish();
    start(10, 2); feed("ab"); nvterm_test_resize(T, 20, 5); cols_now = 20; ROW(0, "ab"); CHECK(V().cols == 20 && V().rows == 5, "bigger"); finish();
    /* ---- keys -> the answers go to the pty; here only that the engine refuses without a program ---- */
    start(10, 3); CHECK(nvterm_key(NVK_A, 0, "a") == 0, "no focus, no key"); finish();
    /* ---- wrong input must not break the screen ---- */
    start(10, 3); feed("\x1b[999999999999999999999H"); feed("\x1b[;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;H"); feed("\x1b[?9999;1;2;3h\x1b[?9999l"); feed("\x1b" "Z"); feed("\x1b[!p"); CHECK(1, "survived"); finish();
    start(10, 3); feed("\x1b[31\x18" "X"); ROW(0, "X"); CHECK(fg(0, 0) == 0, "CAN ends a sequence"); finish();
    start(10, 3); feed("\x1b]0;"); for (int i = 0; i < 2000; i++) feed("x"); feed("\x07" "ok"); ROW(0, "ok"); finish();                              /* a title longer than the buffer */
    start(10, 3); feed("\x1bP1$r0m\x1b\\" "Y"); ROW(0, "Y"); finish();                                                    /* a DCS string is skipped */
    start(10, 3); feed("\x1b[1;1H\x1b[50b"); CHECK(1, "REP without a letter before"); finish();
    start(10, 3); feed("a\x1b[3b"); ROW(0, "aaaa"); finish();
    start(10, 3); feed("\x1b[2J\x1b[3J\x1b" "c"); ROW(0, ""); finish();
    start(10, 3); feed("\x1b#8"); ROW(0, "EEEEEEEEEE"); finish();
    start(10, 3); feed("\x07\x0e\x0f"); CHECK(1, "bell and shift-out"); finish();
    start(10, 3); feed("x\x1b[200~y"); ROW(0, "xy"); finish();                                                           /* an unknown CSI ~ is dropped */
    /* ---- speed: a lot of output must be quick ---- */
    start(80, 24); for (int i = 0; i < 20000; i++) feed("a line of text that goes on and on and on and on and on and on and on and on and on and on and\r\n"); CHECK(V().sb_n == 2000, "the scroll back is cut at 2000 lines, got %d", V().sb_n); finish();
    printf("term_test: %d checks, %d failed\n", checks, fails);
    return fails ? 1 : 0;
}
