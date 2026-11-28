/* nvtext_mac.m - draws the TextBox(..) of  panel(..).show { }  in the real window and feeds the keys, the mouse and the wheel to the engine (nvtext.c).  B7.  Cocoa, ARC.
   The box itself (fill, border, round corners) is drawn by nvbtn_mac.m like a button (a TextBox is a Button-like record, kind 2).  This file draws what is INSIDE it:
   the line numbers, the selection, the letters of every row, the hint and the caret, in one transparent flipped view ("nv.textboxes", y goes down like in nvtext.c) that lies
   over the buttons' view.  All the places come from the engine (rows, caret, scroll), the same numbers as the NV_WIN_DUMP text.
   Keys: a local event monitor turns a key into a word ("shift+left", "cmd+a", "alt+backspace") for nvt_key, or typed letters for nvt_type.  The mouse is given to the engine
   by nvbtn_mac.m's monitor (nvt_mac_mouse below).  The clipboard is the system's (NSPasteboard).  Written without a Mac at hand (Linux sandbox): the first run on the Mac is
   the real test - see reports/B7.md.  Not done: input methods (Chinese / Japanese composition), spelling, the I-beam mouse pointer.                                     */
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>
#include <string.h>
#include "nvbtn.h"
#include "nvtext.h"

int nvt_dragging(void);

static NSFont *nvtFont(double fs, int mono) {
    return mono ? [NSFont monospacedSystemFontOfSize:fs weight:NSFontWeightRegular] : [NSFont systemFontOfSize:fs];
}

/* the width of text[0..n) with the real font (the engine asks for the caret, the mouse and the selection) */
static double nvtMeasure(const char *s, size_t n, double fs, int mono) {
    if (n == 0) return 0;
    NSString *str = [[NSString alloc] initWithBytes:s length:n encoding:NSUTF8StringEncoding];
    if (!str) return 0;
    return [str sizeWithAttributes:@{ NSFontAttributeName: nvtFont(fs, mono) }].width;
}

static void nvtClipSet(const char *s) {
    NSPasteboard *pb = [NSPasteboard generalPasteboard];
    [pb clearContents];
    NSString *str = [NSString stringWithUTF8String:s ? s : ""];
    if (str) [pb setString:str forType:NSPasteboardTypeString];
}
static const char *nvtClipGet(void) {
    NSString *s = [[NSPasteboard generalPasteboard] stringForType:NSPasteboardTypeString];
    return s ? s.UTF8String : NULL;
}

static NSColor *nvtColor(const NvCol *c, int dark, NSColor *fallback) {
    if (!c || c->mode == 0) return fallback;
    const long *p = (c->mode == 4 && dark) ? c->d : c->l;
    return [NSColor colorWithSRGBRed:p[0] / 255.0 green:p[1] / 255.0 blue:p[2] / 255.0 alpha:p[3] / 100.0];
}

/* B11 (written without a compiler, see reports/B11.md): little helpers for the editor drawing */
static NSColor *nvtRgb(int r, int g, int b) { return [NSColor colorWithSRGBRed:r / 255.0 green:g / 255.0 blue:b / 255.0 alpha:1.0]; }
static void nvtGlyph(NSString *g, NSRect r, NSColor *col, double fs) {            /* a little label centred in a rect (a button of the find bar, the magnifier, the x, the eye) */
    NSDictionary *a = @{ NSFontAttributeName: [NSFont systemFontOfSize:fs], NSForegroundColorAttributeName: col };
    NSSize sz = [g sizeWithAttributes:a];
    [g drawAtPoint:NSMakePoint(r.origin.x + (r.size.width - sz.width) / 2, r.origin.y + (r.size.height - sz.height) / 2) withAttributes:a];
}
static void nvtFindBarDraw(const NvFindView *f, NSColor *textCol, int dark) {
    NSColor *bg = dark ? [NSColor colorWithWhite:0.18 alpha:0.96] : [NSColor colorWithWhite:0.96 alpha:0.96];
    [bg setFill]; NSRectFill(NSMakeRect(f->x, f->y, f->w, f->h));
    NSColor *field = dark ? [NSColor colorWithWhite:1 alpha:0.10] : [NSColor colorWithWhite:0 alpha:0.07];
    NSColor *accent = [[NSColor controlAccentColor] colorWithAlphaComponent:0.35];
    NSFont *ff = [NSFont systemFontOfSize:12];
    for (int k = 0; k < (f->replace_row ? 2 : 1); k++) {
        double x = k ? f->rx : f->qx, y = k ? f->ry : f->qy, w = k ? f->rw : f->qw, h = k ? f->rh : f->qh;
        [(f->field == k ? accent : field) setFill];
        [[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(x, y, w, h) xRadius:4 yRadius:4] fill];
        const char *t = k ? f->with : f->query;
        NSString *str = [NSString stringWithUTF8String:t ? t : ""];
        [str drawAtPoint:NSMakePoint(x + 5, y + (h - 14) / 2) withAttributes:@{ NSFontAttributeName: ff, NSForegroundColorAttributeName: textCol }];
    }
    NSString *cnt = f->count > 0 ? [NSString stringWithFormat:@"%d/%d", f->index, f->count] : @"0";
    nvtGlyph(cnt, NSMakeRect(f->qx + f->qw - 46, f->qy, 44, f->qh), [textCol colorWithAlphaComponent:0.55], 11);
    const double *bs[7] = { f->bprev, f->bnext, f->bclose, f->bcase, f->bword, f->brepl, f->breplall };
    NSString *lb[7] = { @"\u2191", @"\u2193", @"\u2715", @"Aa", @"ab", @"Replace", @"All" };
    for (int i = 0; i < 7; i++) {
        if (bs[i][2] <= 0) continue;
        NSRect r = NSMakeRect(bs[i][0], bs[i][1], bs[i][2], bs[i][3]);
        if ((i == 3 && f->f_case) || (i == 4 && f->f_word)) { [accent setFill]; [[NSBezierPath bezierPathWithRoundedRect:r xRadius:4 yRadius:4] fill]; }
        nvtGlyph(lb[i], r, textCol, 12);
    }
}

static int nvtKeyName(unsigned short code, const char **name);
@interface NvTextOverlay : NSView <NSTextInputClient>
@end
@implementation NvTextOverlay
- (BOOL)isFlipped { return YES; }
- (NSView *)hitTest:(NSPoint)p { return nil; }       /* the mouse goes through: the monitors read it */

- (void)drawRect:(NSRect)dirty {
    int dark = nvp_system_dark();
    for (int slot = 0; slot < nvt_slots(); slot++) {
        NvTbView v;
        if (!nvt_view(slot, &v)) continue;
        const NvBtn *b = NULL;
        for (int i = 0; i < nvb_n; i++) if (nvb_btns[i].kind == 2 && nvb_btns[i].tb_slot == slot) { b = &nvb_btns[i]; break; }
        if (!b) continue;
        NSColor *textCol = nvtColor(b->ntxt > 0 ? &b->txt[0].color : NULL, dark, dark ? [NSColor whiteColor] : [NSColor colorWithSRGBRed:18 / 255.0 green:18 / 255.0 blue:19 / 255.0 alpha:1.0]);
        NSColor *hintCol = nvtColor(&b->tb_hintcol, dark, [textCol colorWithAlphaComponent:0.45]);
        NSFont *font = nvtFont(v.fs, v.mono);
        NSDictionary *attr = @{ NSFontAttributeName: font, NSForegroundColorAttributeName: textCol };
        double firstY = v.cy + (v.multi ? 0 : (v.ch - v.lh) / 2) - v.sy;     /* a one-line box keeps its line in the middle */

        /* line numbers: outside the clip of the letters, to the left of them, only on the first row of a line */
        if (v.linenos) {
            NSDictionary *na = @{ NSFontAttributeName: nvtFont(v.fs, 1), NSForegroundColorAttributeName: [textCol colorWithAlphaComponent:0.4] };
            [NSGraphicsContext saveGraphicsState];
            [NSBezierPath clipRect:NSMakeRect(v.bx, v.cy, v.cx - v.bx, v.ch)];
            int line = 0;
            for (int r = 0; r < v.nrows; r++) {
                size_t s, e;
                if (!nvt_row(slot, r, &s, &e)) break;
                if (!(s == 0 || v.text[s - 1] == '\n')) continue;
                line++;
                double y = firstY + r * v.lh;
                if (y + v.lh < v.cy || y > v.cy + v.ch) continue;
                NSString *num = [NSString stringWithFormat:@"%d", line];
                NSSize sz = [num sizeWithAttributes:na];
                [num drawAtPoint:NSMakePoint(v.cx - 8 - sz.width, y) withAttributes:na];
            }
            [NSGraphicsContext restoreGraphicsState];
        }

        [NSGraphicsContext saveGraphicsState];
        [NSBezierPath clipRect:NSMakeRect(v.cx, v.cy, v.cw, v.ch)];
        size_t sa = v.caret < v.anchor ? v.caret : v.anchor, sb = v.caret < v.anchor ? v.anchor : v.caret;
        for (int r = 0; r < v.nrows; r++) {
            size_t s, e;
            if (!nvt_row(slot, r, &s, &e)) break;
            double y = firstY + r * v.lh;
            if (y + v.lh < v.cy || y > v.cy + v.ch) continue;
            /* the selection behind the letters of this row (a selected line break shows as a little extra) */
            if (sa != sb && sb > s && sa <= e && !(sa == e && sb == e)) {
                size_t x0o = sa > s ? sa : s, x1o = sb < e ? sb : e;
                double x0 = nvt_width(slot, s, x0o), x1 = nvt_width(slot, s, x1o);
                if (sb > e) x1 += v.fs * 0.4;
                NSColor *sel = v.focused ? [NSColor selectedTextBackgroundColor] : [NSColor unemphasizedSelectedTextBackgroundColor];
                [sel setFill];
                NSRectFill(NSMakeRect(v.cx - v.sx + x0, y, x1 - x0, v.lh));
            }
            /* find matches behind the letters (the current one stronger) */
            for (int mi = 0; mi < v.nmatches && mi < 2000; mi++) {
                size_t ms, me;
                if (!nvt_find_match(slot, mi, &ms, &me) || me <= s || ms >= e) continue;
                size_t a0 = ms > s ? ms : s, a1 = me < e ? me : e;
                double x0 = nvt_width(slot, s, a0), x1 = nvt_width(slot, s, a1);
                [(mi == v.cur_match ? [NSColor colorWithSRGBRed:1.0 green:0.6 blue:0.1 alpha:0.55] : [NSColor colorWithSRGBRed:1.0 green:0.85 blue:0.2 alpha:0.4]) setFill];
                NSRectFill(NSMakeRect(v.cx - v.sx + x0, y, x1 - x0, v.lh));
            }
            if (e > s) {
                if (v.password || (v.secret && !v.revealed)) {
                    NSString *raw = [[NSString alloc] initWithBytes:v.text + s length:e - s encoding:NSUTF8StringEncoding];
                    NSString *row = raw ? [@"" stringByPaddingToLength:raw.length withString:@"\u2022" startingAtIndex:0] : nil;
                    if (row) [row drawAtPoint:NSMakePoint(v.cx - v.sx, y) withAttributes:attr];
                } else {
                    /* the colours: runs of the same token kind (nvt_style_run: the syntax and the program's spans) */
                    NSMutableAttributedString *as = [[NSMutableAttributedString alloc] init];
                    size_t o = s;
                    while (o < e) {
                        int kind = 0, rgb = -1; size_t re = e;
                        if (!nvt_style_run(slot, o, e, &kind, &rgb, &re) || re <= o) { kind = 0; rgb = -1; re = e; }
                        NSString *part = [[NSString alloc] initWithBytes:v.text + o length:re - o encoding:NSUTF8StringEncoding];
                        NSColor *c = textCol;
                        if (rgb >= 0) c = nvtRgb((rgb >> 16) & 255, (rgb >> 8) & 255, rgb & 255);
                        else if (kind > 0) { int r8, g8, b8; nvt_kind_color(kind, dark, &r8, &g8, &b8); c = nvtRgb(r8, g8, b8); }
                        if (part) [as appendAttributedString:[[NSAttributedString alloc] initWithString:part attributes:@{ NSFontAttributeName: font, NSForegroundColorAttributeName: c }]];
                        o = re;
                    }
                    [as drawAtPoint:NSMakePoint(v.cx - v.sx, y)];
                }
            }
            /* a composition (input method) is underlined */
            if (v.marked && v.marked_e > s && v.marked_s < e) {
                size_t a0 = v.marked_s > s ? v.marked_s : s, a1 = v.marked_e < e ? v.marked_e : e;
                double x0 = nvt_width(slot, s, a0), x1 = nvt_width(slot, s, a1);
                [textCol setFill]; NSRectFill(NSMakeRect(v.cx - v.sx + x0, y + v.lh - 2, x1 - x0, 1));
            }
        }
        if (v.len == 0 && v.hint && v.hint[0]) {
            NSString *h = [NSString stringWithUTF8String:v.hint];
            if (h) [h drawAtPoint:NSMakePoint(v.cx - v.sx, firstY) withAttributes:@{ NSFontAttributeName: font, NSForegroundColorAttributeName: hintCol }];
        }
        /* the caret: it blinks while the box has the keyboard and nothing is selected */
        if (v.focused && sa == sb && fmod(CACurrentMediaTime(), 1.0) < 0.62) {
            int row = 0;
            double cx = nvt_caret_x(slot, &row);
            [textCol setFill];
            NSRectFill(NSMakeRect(v.cx - v.sx + cx, firstY + row * v.lh, 1.3, v.lh));
        }
        [NSGraphicsContext restoreGraphicsState];
        /* a Search box: the magnifier on the left, the clear x on the right; a secret box: the eye */
        double iy = v.cy + (v.multi ? 0 : (v.ch - v.lh) / 2), ih = v.lh;
        if (v.search) nvtGlyph(@"\u2315", NSMakeRect(v.bx + 4, iy, 16, ih), [textCol colorWithAlphaComponent:0.55], v.fs + 2);
        if (v.search && v.has_clear) nvtGlyph(@"\u2297", NSMakeRect(v.bx + v.bw - v.right_inset, iy, 16, ih), [textCol colorWithAlphaComponent:0.55], v.fs + 1);
        if (v.secret && v.eye) nvtGlyph(v.revealed ? @"\u25CE" : @"\u25C9", NSMakeRect(v.bx + v.bw - v.right_inset, iy, 16, ih), [textCol colorWithAlphaComponent:0.55], v.fs + 1);
        NvFindView fv;
        if (nvt_findbar_view(slot, &fv) && fv.open) nvtFindBarDraw(&fv, textCol, dark);
    }
}

/* ---- the input method (Hindi, Chinese, Japanese ..): the overlay is the text input client of the focused box (B11, written without a compiler) ---- */
- (BOOL)acceptsFirstResponder { return YES; }
- (BOOL)hasMarkedText { return nvt_marked_active() ? YES : NO; }
- (void)insertText:(id)str replacementRange:(NSRange)r {
    NSString *t = [str isKindOfClass:[NSAttributedString class]] ? [(NSAttributedString *)str string] : (NSString *)str;
    nvt_marked_commit(t.UTF8String ? t.UTF8String : "");
}
- (void)setMarkedText:(id)str selectedRange:(NSRange)sel replacementRange:(NSRange)r {
    NSString *t = [str isKindOfClass:[NSAttributedString class]] ? [(NSAttributedString *)str string] : (NSString *)str;
    NSString *head = sel.location <= t.length ? [t substringToIndex:sel.location] : t;
    NSString *mid = (sel.location <= t.length && sel.location + sel.length <= t.length) ? [t substringWithRange:sel] : @"";
    nvt_marked_set(t.UTF8String ? t.UTF8String : "", [head lengthOfBytesUsingEncoding:NSUTF8StringEncoding], [mid lengthOfBytesUsingEncoding:NSUTF8StringEncoding]);
}
- (void)unmarkText { nvt_marked_unmark(); }
- (void)doCommandBySelector:(SEL)sel { }
- (NSRange)selectedRange { return NSMakeRange(NSNotFound, 0); }
- (NSRange)markedRange { return NSMakeRange(NSNotFound, 0); }
- (NSAttributedString *)attributedSubstringForProposedRange:(NSRange)r actualRange:(NSRangePointer)ar { return nil; }
- (NSArray<NSAttributedStringKey> *)validAttributesForMarkedText { return @[]; }
- (NSUInteger)characterIndexForPoint:(NSPoint)p { return NSNotFound; }
- (NSRect)firstRectForCharacterRange:(NSRange)r actualRange:(NSRangePointer)ar {        /* the little list of the input method opens under the caret */
    double x = 0, y = 0, h = 16;
    nvt_caret_rect(nvt_focus_slot(), &x, &y, &h);
    NSRect wr = [self convertRect:NSMakeRect(x, y, 1, h) toView:nil];
    return self.window ? [self.window convertRectToScreen:wr] : wr;
}
@end

/* nvinput_mac.m asks this before the engine: 1 = the input method took the key (a composition goes on, or a letter of another script came) */
int nvt_mac_ime_key(void *nsevent) {
    NSEvent *e = (__bridge NSEvent *)nsevent;
    if (nvt_focus_slot() < 0 || (e.modifierFlags & (NSEventModifierFlagCommand | NSEventModifierFlagControl))) return 0;
    NSWindow *w = e.window ? e.window : [NSApp keyWindow];
    for (NSView *sv in w.contentView.subviews) {
        if (![sv.identifier isEqual:@"nv.textboxes"]) continue;
        if (w.firstResponder != sv) [w makeFirstResponder:sv];
        const char *nm = NULL;
        if (!nvt_marked_active() && nvtKeyName(e.keyCode, &nm)) return 0;               /* arrows, backspace, enter .. belong to the engine unless a composition is going on */
        return [sv.inputContext handleEvent:e] ? 1 : 0;
    }
    return 0;
}

static int nvtKeyName(unsigned short code, const char **name) {
    switch (code) {
    case 123: *name = "left"; return 1;       case 124: *name = "right"; return 1;     case 125: *name = "down"; return 1;      case 126: *name = "up"; return 1;
    case 51:  *name = "backspace"; return 1;  case 117: *name = "delete"; return 1;    case 36: case 76: *name = "enter"; return 1;
    case 48:  *name = "tab"; return 1;        case 53:  *name = "escape"; return 1;    case 115: *name = "home"; return 1;      case 119: *name = "end"; return 1;
    case 116: *name = "pageup"; return 1;     case 121: *name = "pagedown"; return 1;
    }
    return 0;
}

static id gTextKeyMon, gTextWheelMon;
void nvw_mac_enter(void *nswindow);   /* B9: the window an event belongs to becomes the live one (nvwin_mac.m) */

/* the mouse of the text boxes (called first by the monitor of nvbtn_mac.m): 1 = the event belongs to a text box, swallow it */
int nvt_mac_mouse(int phase, double x, double y, int clicks, int shift) {
    if (phase == 0) { int hit = nvt_hit(x, y); nvt_mouse(0, x, y, clicks, shift); return hit >= 0; }
    if (phase == 1) { if (!nvt_dragging()) return 0; nvt_mouse(1, x, y, clicks, shift); return 1; }
    int was = nvt_dragging();
    nvt_mouse(2, x, y, clicks, shift);
    return was;
}

void nvt_mac_sync(void *nswindow) {
    NSWindow *win = (__bridge NSWindow *)nswindow;
    if (!win) return;
    if (nvt_slots() == 0 && nvt_focus_slot() < 0) {
        for (NSView *s in win.contentView.subviews) if ([s.identifier isEqual:@"nv.textboxes"]) s.hidden = YES;
        return;
    }
    nvt_measure_hook = nvtMeasure;
    nvt_clip_set_hook = nvtClipSet;
    nvt_clip_get_hook = nvtClipGet;
    NvTextOverlay *ov = nil;
    for (NSView *s in win.contentView.subviews) if ([s.identifier isEqual:@"nv.textboxes"]) ov = (NvTextOverlay *)s;
    if (!ov) {
        ov = [[NvTextOverlay alloc] initWithFrame:win.contentView.bounds];
        ov.identifier = @"nv.textboxes";
        ov.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        [win.contentView addSubview:ov positioned:NSWindowAbove relativeTo:nil];
    }
    ov.hidden = NO;
    ov.frame = win.contentView.bounds;
    [ov setNeedsDisplay:YES];
    /* the keys of a TextBox come through nvinput_mac.m (nvi_route_key -> nvt_key / nvt_type), B16 */
    if (!gTextWheelMon) {
        gTextWheelMon = [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskScrollWheel handler:^NSEvent *(NSEvent *e) {
            NSWindow *w = e.window;
            if (!w || !w.contentView) return e;
            nvw_mac_enter((__bridge void *)w);
            NSView *cv = w.contentView;
            NSPoint p = [cv convertPoint:e.locationInWindow fromView:nil];
            double x = p.x, y = cv.isFlipped ? p.y : cv.bounds.size.height - p.y;
            if (nvt_hit(x, y) < 0) return e;
            double k = e.hasPreciseScrollingDeltas ? 1.0 : 10.0;
            nvt_scroll(x, y, e.scrollingDeltaX * k, e.scrollingDeltaY * k);
            return nil;
        }];
    }
}
