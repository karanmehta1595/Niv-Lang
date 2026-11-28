/* nvpanel_mac.m - draws the panels of  nivui { panel(..) }  in the real window (Cocoa, ARC).  B2a.
   One transparent view (identifier "nv.panels") lies over the content of the window; it holds one layer per panel (fill + four stroke edges, cut round by
   the panel's radius).  The places come from nvp_layout (nvpanel.c, the same as the NV_WIN_DUMP text), so the dump and the window agree.
   The window itself rounds its corners with a mask on its frame view (nvwin_mac.m nvShape), so a panel is cut by the window's corners too.
   The panels take no mouse, except the grab strip on the inner edge of a range panel (nvp_edge, 8 pt): dragging it resizes the panel between its
   range (Karan (bv): left panel from its right edge, right from its left, top from its bottom, bottom from its top), also when the panel is empty.
   Everything else goes to what is below.
   Written without a Mac at hand (Linux sandbox): the first run on the Mac is the real test - see selfhost/reports/B2a.md.                              */
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>
#include <string.h>
#include "nvpanel.h"

/* the system light/dark mode, also before an app object exists (Karan's  if is_dark  in nivui runs at the start of the program) */
int nvp_system_dark(void) {
    /* tests: NV_WIN_DARK=0 / 1 forces light / dark (same word as on the other systems); not set = the real system */
    const char *ev = getenv("NV_WIN_DARK");
    if (ev && (ev[0] == '0' || ev[0] == '1')) return ev[0] == '1';
    NSString *s = [[NSUserDefaults standardUserDefaults] stringForKey:@"AppleInterfaceStyle"];
    return (s != nil && [s caseInsensitiveCompare:@"Dark"] == NSOrderedSame) ? 1 : 0;
}

/* a rounded rectangle with 4 radii, clockwise from the top left, in a layer that is NOT flipped (y goes up) */
static CGPathRef nvpPath(CGRect r, CGFloat tl, CGFloat tr, CGFloat br, CGFloat bl) {
    CGMutablePathRef p = CGPathCreateMutable();
    CGFloat minx = CGRectGetMinX(r), miny = CGRectGetMinY(r), maxx = CGRectGetMaxX(r), maxy = CGRectGetMaxY(r);
    CGFloat half = MIN(r.size.width, r.size.height) / 2;
    tl = MIN(tl, half); tr = MIN(tr, half); br = MIN(br, half); bl = MIN(bl, half);
    CGPathMoveToPoint(p, NULL, minx + bl, miny);
    CGPathAddLineToPoint(p, NULL, maxx - br, miny);
    CGPathAddArcToPoint(p, NULL, maxx, miny, maxx, miny + br, br);
    CGPathAddLineToPoint(p, NULL, maxx, maxy - tr);
    CGPathAddArcToPoint(p, NULL, maxx, maxy, maxx - tr, maxy, tr);
    CGPathAddLineToPoint(p, NULL, minx + tl, maxy);
    CGPathAddArcToPoint(p, NULL, minx, maxy, minx, maxy - tl, tl);
    CGPathAddLineToPoint(p, NULL, minx, miny + bl);
    CGPathAddArcToPoint(p, NULL, minx, miny, minx + bl, miny, bl);
    CGPathCloseSubpath(p);
    return p;
}

static NSColor *nvpColor(const long c[4]) {
    return [NSColor colorWithSRGBRed:c[0] / 255.0 green:c[1] / 255.0 blue:c[2] / 255.0 alpha:c[3] / 100.0];
}

void nvw_mac_enter(void *nswindow);   /* B9: the window an event / a draw belongs to becomes the live one (nvwin_mac.m) */
void *nvw_mac_window(int h);               /* nvwin_mac.m: the NSWindow of a handle (nil when it is not open) */
int  nvw_current(void);
@interface NvPanelsView : NSView
- (void)nvLayout;
@end

@implementation NvPanelsView {
    NSMutableDictionary<NSNumber *, CALayer *> *_boxes;      /* panel number -> its container layer (sublayers: fill, top, left, bottom, right) */
    int     _dragPanel;                                      /* the panel whose edge is being dragged, -1 = none */
    CGFloat _dragStartSize;                                  /* its size when the mouse went down */
    NSPoint _dragStartPoint;                                 /* the mouse then (view coordinates, y up) */
}

- (instancetype)initWithFrame:(NSRect)f {
    self = [super initWithFrame:f];
    if (self) {
        _boxes = [NSMutableDictionary dictionary];
        _dragPanel = -1;
        self.wantsLayer = YES;
        self.identifier = @"nv.panels";
        self.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    }
    return self;
}

/* the panel whose grab strip is at p (view coordinates, y up), or -1 */
- (int)nvEdgeAt:(NSPoint)p {
    CGFloat H = self.bounds.size.height;
    NvPRect r[NVP_MAX];
    nvp_layout(self.bounds.size.width, H, r);
    for (int i = NVP_MAX - 1; i >= 0; i--) {                /* the last panel drawn is on top */
        if (!nvp_resizable(&nvp_panels[i]) || !nvp_shown(i)) continue;      /* a hidden panel has no grab strip */
        NvPRect e; nvp_edge(i, &r[i], &e);
        if (p.x >= e.x && p.x <= e.x + e.w && (H - p.y) >= e.y && (H - p.y) <= e.y + e.h) return i;
    }
    return -1;
}

/* only the grab strips take the mouse: everything else under the panels keeps working */
- (NSView *)hitTest:(NSPoint)p {
    NSPoint q = [self convertPoint:p fromView:self.superview];
    return [self nvEdgeAt:q] >= 0 ? self : nil;
}

- (BOOL)mouseDownCanMoveWindow { return NO; }
- (BOOL)acceptsFirstMouse:(NSEvent *)e { (void)e; return YES; }

- (void)resetCursorRects {
    nvw_mac_enter((__bridge void *)self.window);
    CGFloat H = self.bounds.size.height;
    NvPRect r[NVP_MAX];
    nvp_layout(self.bounds.size.width, H, r);
    for (int i = 0; i < NVP_MAX; i++) {
        if (!nvp_resizable(&nvp_panels[i]) || !nvp_shown(i)) continue;
        NvPRect e; nvp_edge(i, &r[i], &e);
        NSCursor *c = (nvp_panels[i].side == NVP_LEFT || nvp_panels[i].side == NVP_RIGHT) ? [NSCursor resizeLeftRightCursor] : [NSCursor resizeUpDownCursor];
        [self addCursorRect:NSMakeRect(e.x, H - e.y - e.h, e.w, e.h) cursor:c];
    }
}

- (void)mouseDown:(NSEvent *)ev {
    nvw_mac_enter((__bridge void *)self.window);
    NSPoint q = [self convertPoint:ev.locationInWindow fromView:nil];
    _dragPanel = [self nvEdgeAt:q];
    if (_dragPanel >= 0) { _dragStartSize = nvp_size_of(_dragPanel); _dragStartPoint = q; }
}

- (void)mouseDragged:(NSEvent *)ev {
    nvw_mac_enter((__bridge void *)self.window);
    if (_dragPanel < 0) return;
    NSPoint q = [self convertPoint:ev.locationInWindow fromView:nil];
    nvp_set_size(_dragPanel, _dragStartSize);                /* from the size it had at the start, so going back gives the same size */
    nvp_drag_by(_dragPanel, q.x - _dragStartPoint.x, _dragStartPoint.y - q.y);     /* the view is not flipped: down is -y */
    [self nvLayout];
}

- (void)mouseUp:(NSEvent *)ev { (void)ev; _dragPanel = -1; }

- (void)setFrameSize:(NSSize)s { [super setFrameSize:s]; [self nvLayout]; }

- (void)viewDidChangeEffectiveAppearance { [self nvLayout]; }

- (BOOL)nvDark {
    NSAppearance *a = self.window ? self.window.effectiveAppearance : self.effectiveAppearance;
    NSAppearanceName n = [a bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]];
    return [n isEqualToString:NSAppearanceNameDarkAqua];
}

- (CALayer *)nvBox:(int)i {
    NSNumber *key = @(i);
    CALayer *box = _boxes[key];
    if (box) return box;
    box = [CALayer layer];
    for (int k = 0; k < 5; k++) {                      /* 0 fill, 1 top, 2 left, 3 bottom, 4 right */
        CALayer *l = [CALayer layer];
        l.anchorPoint = CGPointMake(0, 0);
        [box addSublayer:l];
    }
    [self.layer addSublayer:box];
    _boxes[key] = box;
    return box;
}

- (void)nvLayout {
    if (!self.layer) return;
    nvw_mac_enter((__bridge void *)self.window);
    CGFloat W = self.bounds.size.width, H = self.bounds.size.height;
    NvPRect r[NVP_MAX];
    nvp_layout(W, H, r);
    int dark = [self nvDark] ? 1 : 0;
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    for (int i = 0; i < NVP_MAX; i++) {
        const NvPanel *p = &nvp_panels[i];
        if (!p->used) continue;
        CALayer *box = [self nvBox:i];
        CGFloat w = r[i].w, h = r[i].h;
        /* the view is not flipped: y goes up, so the top of the panel (r.y from the top) is H - y - h from the bottom */
        box.anchorPoint = CGPointMake(0, 0);
        box.frame = CGRectMake(r[i].x, H - r[i].y - h, w, h);
        box.opacity = (p->opacity >= 0) ? (float)(p->opacity / 10000.0) : 1.0f;
        box.hidden = (w <= 0 || h <= 0);
        if (p->has_radius) {
            CAShapeLayer *mask = [CAShapeLayer layer];
            CGPathRef path = nvpPath(CGRectMake(0, 0, w, h), p->radius[0] / 100.0, p->radius[1] / 100.0, p->radius[3] / 100.0, p->radius[2] / 100.0);
            mask.path = path;
            CGPathRelease(path);
            box.mask = mask;
        } else {
            box.mask = nil;
        }
        long fill[4], line[4];
        nvp_pick(p, dark, fill, line);
        NSArray<CALayer *> *parts = box.sublayers;
        CALayer *f = parts[0];
        f.frame = CGRectMake(0, 0, w, h);
        NSColor *fcol = (fill[3] >= 0) ? nvpColor(fill) : nil;                      /* no colour written: no fill, the panel is transparent */
        f.backgroundColor = fcol ? fcol.CGColor : NULL;
        /* the stroke lies inside the panel, on its edges; stroke[]: top, left, bottom, right (x100) */
        CGFloat st[4];
        for (int k = 0; k < 4; k++) st[k] = (p->stroke[k] > 0) ? p->stroke[k] / 100.0 : 0;
        NSColor *lcol = (line[3] >= 0) ? nvpColor(line) : [NSColor colorWithWhite:0.5 alpha:0.6];     /* no stroke colour written: a soft grey */
        CGColorRef lc = lcol.CGColor;
        CGRect edge[4] = {
            CGRectMake(0, h - st[0], w, st[0]),     /* top */
            CGRectMake(0, 0, st[1], h),             /* left */
            CGRectMake(0, 0, w, st[2]),             /* bottom */
            CGRectMake(w - st[3], 0, st[3], h)      /* right */
        };
        for (int k = 0; k < 4; k++) {
            CALayer *e = parts[1 + k];
            e.frame = edge[k];
            e.backgroundColor = lc;
            e.hidden = (st[k] <= 0);
        }
    }
    [CATransaction commit];
    [self.window invalidateCursorRectsForView:self];
}
@end

static NvPanelsView *nvpFind(NSWindow *win) {
    for (NSView *v in win.contentView.subviews) if ([v isKindOfClass:[NvPanelsView class]]) return (NvPanelsView *)v;
    return nil;
}

/* a new window: the panels go into it (nothing when the program wrote no panel) */
void nvp_mac_attach(void *nswindow) {
    NSWindow *win = (__bridge NSWindow *)nswindow;
    if (!win || nvp_count() == 0 || nvpFind(win)) return;
    NSView *cv = win.contentView;
    NvPanelsView *v = [[NvPanelsView alloc] initWithFrame:cv.bounds];
    [cv addSubview:v positioned:NSWindowAbove relativeTo:nil];
    [v nvLayout];
}

/* the system (or the window's theme) changed between light and dark: new colours */
void nvp_mac_theme(void *nswindow) {
    NSWindow *win = (__bridge NSWindow *)nswindow;
    if (!win) return;
    NvPanelsView *v = nvpFind(win);
    if (v) [v nvLayout];
}

/* after a frame: a panel's visible changed (Panel(.., visible x)): every window draws the panels again (a hidden panel gets an empty rect from nvp_layout) */
void nvp_mac_refresh(void) {        /* B9: the live window only (nvwin_mac.m calls this once per open window, after nvw_enter) */
    if (!nvp_take_changed()) return;
    NSWindow *w = (__bridge NSWindow *)nvw_mac_window(nvw_current());
    NvPanelsView *v = w ? nvpFind(w) : nil;
    if (v) [v nvLayout];
}
