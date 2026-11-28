/* nvterm_mac.m - draws the Terminal(..) grids of  panel(..).show { }  in the real window (B39).  Cocoa, ARC.  Written WITHOUT a Mac and WITHOUT a compiler at hand (Linux sandbox):
   the first run on the Mac is the real test - see reports/B39.md.  Everything that decides what is shown (the grid, colours, cursor, selection, scroll back) is in nvterm.c, the same
   numbers as the NV_WIN_DUMP text.  The box itself (fill, border, round corners) is drawn by nvbtn_mac.m like a button (kind 4).  This file only:
     - draws the cells (background rectangles, then the letters of each run of equal style, underline / strike, the selection, the cursor) in one transparent flipped view "nv.terminals",
     - tells the engine the size of one cell (monospaced system font) and the clipboard (NSPasteboard),
     - turns the mouse wheel over a terminal into nvterm_scroll.
   The keys and the mouse buttons come through nvinput_mac.m (nvi_route_key -> nvterm_key / nvterm_type, nvi_mouse_event -> nvterm_mouse), like the TextBox.
   Not done: input methods (composition), the I-beam pointer, blinking text (NVA_BLINK is drawn as plain).                                                                      */
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>
#include "nvbtn.h"
#include "nvterm.h"

int nvp_system_dark(void);
void nvw_mac_enter(void *nswindow);

static NSFont *nvxFont(double fs, int bold, int italic) {
    NSFont *f = [NSFont monospacedSystemFontOfSize:fs weight:bold ? NSFontWeightBold : NSFontWeightRegular];
    if (italic) f = [[NSFontManager sharedFontManager] convertFont:f toHaveTrait:NSItalicFontMask];
    return f;
}
static void nvxCell(double fs, double *cw, double *ch) {
    NSFont *f = nvxFont(fs, 0, 0);
    *cw = [@"M" sizeWithAttributes:@{ NSFontAttributeName: f }].width;
    *ch = ceil(f.ascender - f.descender + f.leading);
}
static void nvxClipSet(const char *s) {
    NSPasteboard *pb = [NSPasteboard generalPasteboard];
    [pb clearContents];
    NSString *str = [NSString stringWithUTF8String:s ? s : ""];
    if (str) [pb setString:str forType:NSPasteboardTypeString];
}
static const char *nvxClipGet(void) {
    NSString *s = [[NSPasteboard generalPasteboard] stringForType:NSPasteboardTypeString];
    return s ? s.UTF8String : NULL;
}
static NSColor *nvxRgb(uint32_t spec, int is_fg, int dark) {
    unsigned char c[3];
    nvterm_rgb(spec, is_fg, dark, c);
    return [NSColor colorWithSRGBRed:c[0] / 255.0 green:c[1] / 255.0 blue:c[2] / 255.0 alpha:1.0];
}

@interface NvTermOverlay : NSView
@end
@implementation NvTermOverlay
- (BOOL)isFlipped { return YES; }
- (NSView *)hitTest:(NSPoint)p { return nil; }       /* the mouse goes through: nvinput_mac.m reads it */

- (void)drawRect:(NSRect)dirty {
    int dark = nvp_system_dark();
    for (int slot = 0; slot < NVTERM_MAX; slot++) {
        NvTermView v;
        if (!nvterm_view(slot, &v)) continue;
        [NSGraphicsContext saveGraphicsState];
        [NSBezierPath clipRect:NSMakeRect(v.cx, v.cy, v.cw, v.ch)];
        for (int r = 0; r < v.rows; r++) {
            double y = v.cy + r * v.cellh;
            /* 1. backgrounds, selection, reverse video */
            for (int c = 0; c < v.cols; c++) {
                const NvCell *cell = nvterm_cell(slot, r, c);
                if (!cell || (cell->attr & NVA_CONT)) continue;
                int inv = (cell->attr & NVA_INV) != 0;
                int wide = (cell->attr & NVA_WIDE) != 0;
                double x = v.cx + c * v.cellw, w = v.cellw * (wide ? 2 : 1);
                if (nvterm_selected(slot, r, c)) {
                    [(v.focused ? [NSColor selectedTextBackgroundColor] : [NSColor unemphasizedSelectedTextBackgroundColor]) setFill];
                    NSRectFill(NSMakeRect(x, y, w, v.cellh));
                } else if (inv) {
                    [nvxRgb(cell->fg, 1, dark) setFill];
                    NSRectFill(NSMakeRect(x, y, w, v.cellh));
                } else if (cell->bg != 0) {
                    [nvxRgb(cell->bg, 0, dark) setFill];
                    NSRectFill(NSMakeRect(x, y, w, v.cellh));
                }
            }
            /* 2. the letters, cell by cell (monospaced: the place of a letter is its column) */
            for (int c = 0; c < v.cols; c++) {
                const NvCell *cell = nvterm_cell(slot, r, c);
                if (!cell || (cell->attr & (NVA_CONT | NVA_HIDDEN))) continue;
                double x = v.cx + c * v.cellw, w = v.cellw * ((cell->attr & NVA_WIDE) ? 2 : 1);
                int inv = (cell->attr & NVA_INV) != 0;
                NSColor *fg = inv ? nvxRgb(cell->bg, 0, dark) : nvxRgb(cell->fg, 1, dark);
                if (inv && cell->bg == 0) fg = dark ? [NSColor blackColor] : [NSColor whiteColor];
                if (cell->attr & NVA_DIM) fg = [fg colorWithAlphaComponent:0.55];
                if (cell->cp > 32) {
                    UTF32Char u = cell->cp;
                    NSString *s = [[NSString alloc] initWithBytes:&u length:4 encoding:NSUTF32LittleEndianStringEncoding];
                    if (s) [s drawAtPoint:NSMakePoint(x, y) withAttributes:@{ NSFontAttributeName: nvxFont(v.fs, (cell->attr & NVA_BOLD) != 0, (cell->attr & NVA_ITALIC) != 0), NSForegroundColorAttributeName: fg }];
                }
                if (cell->attr & NVA_UNDER) { [fg setFill]; NSRectFill(NSMakeRect(x, y + v.cellh - 2, w, 1)); }
                if (cell->attr & NVA_STRIKE) { [fg setFill]; NSRectFill(NSMakeRect(x, y + v.cellh / 2, w, 1)); }
            }
        }
        /* 3. the cursor: a block (the letter stays readable), a bar or an underline; an outline when the terminal does not have the keyboard */
        if (v.cur_visible && v.cury >= 0 && v.cury < v.rows && (!v.cur_blink || !v.focused || fmod(CACurrentMediaTime(), 1.0) < 0.62)) {
            double x = v.cx + v.curx * v.cellw, y = v.cy + v.cury * v.cellh;
            NSRect r = v.cur_style == 1 ? NSMakeRect(x, y, 2, v.cellh) : v.cur_style == 2 ? NSMakeRect(x, y + v.cellh - 2, v.cellw, 2) : NSMakeRect(x, y, v.cellw, v.cellh);
            NSColor *cc = nvxRgb(0, 1, dark);
            if (v.focused || v.cur_style != 0) { [[cc colorWithAlphaComponent:v.cur_style == 0 ? 0.6 : 1.0] setFill]; NSRectFill(r); }
            else { [cc setStroke]; NSFrameRect(r); }
        }
        [NSGraphicsContext restoreGraphicsState];
    }
}
@end

static id gTermWheelMon;

void nvterm_mac_sync(void *nswindow) {
    NSWindow *win = (__bridge NSWindow *)nswindow;
    if (!win) return;
    if (nvterm_count() == 0) {
        for (NSView *s in win.contentView.subviews) if ([s.identifier isEqual:@"nv.terminals"]) s.hidden = YES;
        return;
    }
    nvterm_cell_hook = nvxCell;
    nvterm_clip_set_hook = nvxClipSet;
    nvterm_clip_get_hook = nvxClipGet;
    NvTermOverlay *ov = nil;
    for (NSView *s in win.contentView.subviews) if ([s.identifier isEqual:@"nv.terminals"]) ov = (NvTermOverlay *)s;
    if (!ov) {
        ov = [[NvTermOverlay alloc] initWithFrame:win.contentView.bounds];
        ov.identifier = @"nv.terminals";
        ov.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        [win.contentView addSubview:ov positioned:NSWindowAbove relativeTo:nil];
    }
    ov.hidden = NO;
    ov.frame = win.contentView.bounds;
    [ov setNeedsDisplay:YES];
    if (!gTermWheelMon) {
        gTermWheelMon = [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskScrollWheel handler:^NSEvent *(NSEvent *e) {
            NSWindow *w = e.window;
            if (!w || !w.contentView) return e;
            nvw_mac_enter((__bridge void *)w);
            NSView *cv = w.contentView;
            NSPoint p = [cv convertPoint:e.locationInWindow fromView:nil];
            double x = p.x, y = cv.isFlipped ? p.y : cv.bounds.size.height - p.y;
            if (nvterm_hit(x, y) < 0) return e;
            double k = e.hasPreciseScrollingDeltas ? 1.0 : 10.0;
            nvterm_scroll(x, y, e.scrollingDeltaX * k, e.scrollingDeltaY * k);
            return nil;
        }];
    }
}
