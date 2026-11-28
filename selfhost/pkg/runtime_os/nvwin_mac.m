/* nvwin_mac.m - the window layer for the Mac (Cocoa, ARC).  B1: only the WINDOW and the app around it:
   - one process, one Dock icon: New Window (Cmd+N, Window menu, Dock menu) opens another window of the same spec in this process
   - menu bar made by itself: App menu (About, Hide, Hide Others, Show All, Quit Cmd+Q), Window menu (New Window, Minimize, Zoom, window list)
   - Dock menu: New Window (the window list is added by the system)
   - the last window closed ends the app, unless  keep running  was written (then the app stays: Cmd+N / Dock icon open a window again)
   Written without a Mac at hand (Linux sandbox): the first run on the Mac is the real test - see selfhost/reports/B1.md.            */
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#import <objc/runtime.h>
#include <string.h>
#include "nvwin.h"
#include "nvpanel.h"
#include "nvbtn.h"                /* B2a: the panels of nivui { } */
#include "nvmac.h"                /* B14: Mac mel (menu bar, Dock menu, drop ...) */
void nvm_mac_window_made(void *nswindow);
int  nvm_mac_drag_ok(id info);
int  nvm_mac_drag_take(id info);
void nvm_mac_dock_extend(NSMenu *m);

static NvWinSpec gSpec;                 /* the spec of the window being made / handled right now (a copy of nvw_specs[h]; nvUse(win) sets it) */
static NSPoint gCascade = {0, 0};
static int gOpened = 0;

/* ---- B9: many windows.  Written WITHOUT a Mac / compiler to try it (Linux build only): a person runs tests/os/gui/multiwin_check.niv on the Mac. ----
   Every real window of a handle h (nvw_specs[h], nvwin_core.c) has the identifier "nvw.<h>" and is kept in gWins.  The core keeps the state of each window apart
   (nvw_enter(h)); here an event / a draw first enters the window it belongs to (nvw_mac_enter), and gSpec is the spec of that window (nvUse). */
long nv_win_user_closed(long h);        /* nvwin_core.c: the person closed the real window */
long nv_win_open(const char *name);     /* nvwin_core.c: open the window of that name (a new one when it has many windows) */
int  nvw_core_blocked(int w);           /* nvwin_core.c: 1 = a modal child is open above window w */
static NSMutableDictionary *gWins;      /* @(handle) -> NSWindow */
static int gFrameMode = 0;              /* 1 = the program runs the frame loop (while win_frame ..): the core opens / closes the windows */

static int nvHandleOf(NSWindow *w) {
    NSString *i = w ? w.identifier : nil;
    return (i && [i hasPrefix:@"nvw."]) ? [[i substringFromIndex:4] intValue] : -1;
}
static void nvUse(NSWindow *w) { int h = nvHandleOf(w); if (h >= 0 && h < NVW_MAX && nvw_specs[h].used) gSpec = nvw_specs[h]; }
void *nvw_mac_window(int h) { return (__bridge void *)[gWins objectForKey:@(h)]; }
void nvw_mac_enter(void *p) { int h = nvHandleOf((__bridge NSWindow *)p); if (h >= 0) nvw_enter(h); }
int nvw_mac_blocked(void *p) { int h = nvHandleOf((__bridge NSWindow *)p); return h >= 0 && nvw_core_blocked(h); }

static NSString *nvStr(const char *s) {
    NSString *r = s ? [NSString stringWithUTF8String:s] : nil;
    return r ? r : @"";
}

static NSString *nvAppName(void) {
    NSString *p = [[NSProcessInfo processInfo] processName];
    if ([p hasPrefix:@"niv-run-"] || [p length] == 0) {
        NSString *t = nvStr(nvw_specs[0].title);
        return [t length] ? t : @"Niv App";
    }
    return p;
}

static NSColor *nvColor(const char *hex, CGFloat alpha, NSColor *fallback) {
    double r, g, b;
    if (hex && nvw_parse_hex(hex, &r, &g, &b)) return [NSColor colorWithSRGBRed:r green:g blue:b alpha:alpha];
    return fallback;
}

/* a rounded rectangle with 4 radii (clockwise from the top left), in the coordinates of a view that is not flipped (y goes up) */
static CGPathRef nvRoundedPath(CGRect r, CGFloat tl, CGFloat tr, CGFloat br, CGFloat bl) {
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

/* the three window buttons: hidden, or moved (top / left from the window's edges, like Electron's trafficLightPosition) */
static void nvButtons(NSWindow *win) {
    NSButton *c = [win standardWindowButton:NSWindowCloseButton];
    NSButton *m = [win standardWindowButton:NSWindowMiniaturizeButton];
    NSButton *z = [win standardWindowButton:NSWindowZoomButton];
    NSArray *all = @[c, m, z];
    for (NSButton *b in all) [b setHidden:!gSpec.buttons];
    /* !minimise_button / !maximise_button / !close_button: only that one is hidden.  The buttons stay in their places (also with
       window buttons top / left): the system lays the three out in a row, and a hidden one leaves its gap, as in every Mac app that
       hides one of them.  The position code below still moves all three, so the shown ones keep the same distance. */
    if (gSpec.buttons) {
        if (gSpec.hide_close == 2) [c setHidden:YES]; else if (gSpec.hide_close) [c setEnabled:NO];
        if (gSpec.hide_min == 2) [m setHidden:YES]; else if (gSpec.hide_min) [m setEnabled:NO];
        if (gSpec.hide_max == 2) [z setHidden:YES]; else if (gSpec.hide_max) [z setEnabled:NO];
    }
    if (!gSpec.buttons || (gSpec.btop < 0 && gSpec.bleft < 0)) return;
    NSView *bar = c.superview.superview;           /* the title bar container (top of the window) */
    if (!bar || !bar.superview) return;
    CGFloat bh = c.frame.size.height, step = m.frame.origin.x - c.frame.origin.x;
    CGFloat left = gSpec.bleft >= 0 ? gSpec.bleft / 100.0 : c.frame.origin.x;
    CGFloat top = gSpec.btop >= 0 ? gSpec.btop / 100.0 : (bar.frame.size.height - bh) / 2;
    CGFloat height = bh + top * 2;
    NSRect pf = bar.superview.bounds;
    [bar setFrame:NSMakeRect(0, pf.size.height - height, pf.size.width, height)];
    CGFloat x = left;
    for (NSButton *b in all) {
        [b setFrameOrigin:NSMakePoint(x, (height - bh) / 2)];
        x += step;
    }
}

/* the corners (mask) and the border, after every size change */
static void nvShape(NSWindow *win) {
    NSView *frame = win.contentView.superview;
    if (!frame) return;
    if (gSpec.has_radius || gSpec.border_mode == 2) {
        frame.wantsLayer = YES;
        CGRect b = frame.bounds;
        CGFloat tl = 10, tr = 10, br = 10, bl = 10;          /* about the radius the system gives a window */
        if (gSpec.has_radius) { tl = gSpec.radius[0] / 100.0; tr = gSpec.radius[1] / 100.0; br = gSpec.radius[2] / 100.0; bl = gSpec.radius[3] / 100.0; }
        if (gSpec.has_radius) {
            CAShapeLayer *mask = [CAShapeLayer layer];
            CGPathRef path = nvRoundedPath(b, tl, tr, br, bl);
            mask.path = path; CGPathRelease(path);
            frame.layer.mask = mask;
        }
        CAShapeLayer *line = nil;
        for (CALayer *l in frame.layer.sublayers) if ([[l name] isEqualToString:@"nv.border"]) line = (CAShapeLayer *)l;
        if (gSpec.border_mode == 2) {
            if (!line) { line = [CAShapeLayer layer]; line.name = @"nv.border"; line.fillColor = NULL; line.zPosition = 1000; [frame.layer addSublayer:line]; }
            CGFloat w = gSpec.border_w / 100.0;
            CGRect in = CGRectInset(b, w / 2, w / 2);
            CGPathRef path = nvRoundedPath(in, MAX(tl - w / 2, 0), MAX(tr - w / 2, 0), MAX(br - w / 2, 0), MAX(bl - w / 2, 0));
            line.path = path; CGPathRelease(path);
            line.lineWidth = w;
            NSColor *col = nvColor(gSpec.border_color, 1.0, [NSColor colorWithWhite:0.5 alpha:0.6]);
            line.strokeColor = col.CGColor;
            line.frame = b;
        } else if (line) {
            [line removeFromSuperlayer];
        }
    }
    [win invalidateShadow];
}


/* ---- B1c: drag zones, remember size / position ------------------------------------------------------------------------------------------------------
   The logic that can be tested without a Mac is in nvwin_core.c (nvw_drag_hit, nvw_clamp_pos); here only what needs Cocoa.
   remember: the user defaults of the app (key nivwin.<app name>.size = "w,h" of the content, .pos = "x,y" of the window frame, Cocoa coordinates). */
static NSString *nvKey(NSString *what) {
    if (gSpec.name && gSpec.name[0] && strcmp(gSpec.name, "main")) return [NSString stringWithFormat:@"nivwin.%@.%s.%@", nvAppName(), gSpec.name, what];    /* B9: each kind of window remembers its own */
    return [NSString stringWithFormat:@"nivwin.%@.%@", nvAppName(), what];
}

/* the visible area of every screen, y DOWN from the top of the main screen (the coordinates nvw_clamp_pos wants) */
static int nvScreens(double *out, int max, double *primary_h) {
    NSArray *all = [NSScreen screens];
    if ([all count] == 0) return 0;
    double ph = [[all objectAtIndex:0] frame].size.height;
    if (primary_h) *primary_h = ph;
    int n = 0;
    for (NSScreen *sc in all) {
        if (n >= max) break;
        NSRect vf = sc.visibleFrame;
        out[4 * n] = vf.origin.x; out[4 * n + 1] = ph - (vf.origin.y + vf.size.height); out[4 * n + 2] = vf.size.width; out[4 * n + 3] = vf.size.height;
        n++;
    }
    return n;
}

/* a remembered (or any) frame origin, pulled back only when the title bar cannot be grabbed on any screen */
static NSPoint nvClampOrigin(NSRect fr) {
    double scr[4 * 16], ph = 0;
    int n = nvScreens(scr, 16, &ph);
    double ox, oy;
    nvw_clamp_pos(fr.origin.x, ph - (fr.origin.y + fr.size.height), fr.size.width, fr.size.height, scr, n, nvw_bar(&gSpec), &ox, &oy);
    return NSMakePoint(ox, ph - oy - fr.size.height);
}

static void nvRemember(NSWindow *win) {
    if (!win || (!gSpec.remember_size && !gSpec.remember_pos)) return;
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    if (gSpec.remember_size) { NSSize cs = win.contentView.frame.size; [d setObject:[NSString stringWithFormat:@"%.2f,%.2f", cs.width, cs.height] forKey:nvKey(@"size")]; }
    if (gSpec.remember_pos) { NSPoint o = win.frame.origin; [d setObject:[NSString stringWithFormat:@"%.2f,%.2f", o.x, o.y] forKey:nvKey(@"pos")]; }
}

static BOOL nvRead2(NSString *key, double *a, double *b) {
    NSString *t = [[NSUserDefaults standardUserDefaults] stringForKey:key];
    if (!t) return NO;
    NSArray *p = [t componentsSeparatedByString:@","];
    if ([p count] != 2) return NO;
    *a = [[p objectAtIndex:0] doubleValue]; *b = [[p objectAtIndex:1] doubleValue];
    return YES;
}

/* drag: a press in a zone of  drag  moves the window; a double click zooms (unless !maximise_button).  Buttons and the grab strip of a range panel keep their mouse. */
static id gDragMon;
static void nvDragMonitor(void) {
    if (gDragMon || !gSpec.drag_set) return;
    gDragMon = [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskLeftMouseDown handler:^NSEvent *(NSEvent *e) {
        NSWindow *w = e.window;
        if (!w || !w.contentView) return e;
        nvUse(w); nvw_mac_enter((__bridge void *)w);
        NSView *cv = w.contentView;
        NSPoint p = [cv convertPoint:e.locationInWindow fromView:nil];
        double x = p.x, y = cv.bounds.size.height - p.y;
        if (!nvw_drag_hit(&gSpec, cv.bounds.size.width, cv.bounds.size.height, x, y)) return e;
        { double W = cv.bounds.size.width, H = cv.bounds.size.height, m = 8;            /* the edge and the corners of the window belong to the resize, never to the drag */
          if (w.styleMask & NSWindowStyleMaskResizable) if (x < m || x > W - m || y < m || y > H - m) return e; }
        if (nvb_has_widgets && nvb_hit(x, y) >= 0) return e;                       /* a button of the program */
        NSView *hv = [cv.superview hitTest:e.locationInWindow];
        if (hv && [NSStringFromClass([hv class]) isEqualToString:@"NvPanelsView"]) return e;     /* the grab strip of a range panel */
        for (NSView *q = hv; q; q = q.superview) if ([q isKindOfClass:[NSButton class]]) return e;   /* the window buttons (close, minimise, zoom) keep their mouse */
        for (NSView *q = hv; q; q = q.superview) if ([NSStringFromClass([q class]) rangeOfString:@"Glass"].location != NSNotFound) return e;   /* an SButton / SGroup (Liquid Glass view) keeps its mouse */
        if (nvb_has_widgets && getenv("NV_DEBUG")) fprintf(stderr, "drag: press at %.0f,%.0f is not on a button (hit view %s)\n", x, y, hv ? [NSStringFromClass([hv class]) UTF8String] : "none");
        if (e.clickCount >= 2) { if (gSpec.hide_max == 0) [w performZoom:nil]; return nil; }
        [w performWindowDragWithEvent:e];
        return nil;
    }];
}

/* the app icon: the light one or the dark one, by the theme of the window (appicon light "a.png" dark "b.png"); one picture = both themes */
static void nvIcon(NSWindow *win) {
    const char *l = gSpec.icon_light, *d = gSpec.icon_dark;
    if (!l && !d) return;
    NSAppearance *ap = win ? win.effectiveAppearance : NSApp.effectiveAppearance;
    NSAppearanceName n = [ap bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]];
    BOOL dark = [n isEqualToString:NSAppearanceNameDarkAqua];
    const char *use = dark ? (d ? d : l) : (l ? l : d);
    NSImage *im = [[NSImage alloc] initWithContentsOfFile:nvStr(use)];
    if (im) [NSApp setApplicationIconImage:im];
    else fprintf(stderr, "appicon: cannot open the picture %s\n", use);
}

/* ---- blur (B1 fix) --------------------------------------------------------------------------------------------
   Why the old code showed a SHARP background: the blur view was a SUBVIEW of the window's content view and its alphaValue was
   turned down to "weaken" the blur. A behind-window NSVisualEffectView is composited by the window server: it only blurs when it
   is fully opaque (alphaValue 1) and it is the thing the window draws on. With alpha < 1 (or buried inside a layer-backed content
   view) the system just fades the effect out - you see the desktop through the window, unblurred.
   What Apple's own apps do (Finder sidebar, Terminal, Notes): the window's contentView IS the NSVisualEffectView
   (blendingMode BehindWindow, state Active, alphaValue 1, window.opaque = NO, backgroundColor = clear). The window colour and
   "opacity" are a separate coloured view ON TOP of it; the blur strength is chosen by the material, not by alpha.
   macOS 26 (Tahoe) also has NSGlassEffectView (Liquid Glass). It is looked up at run time (NSClassFromString), so this file still
   builds and runs on older macOS / older SDKs. It is OFF by default (a glass lens is not a blur of the desktop; I could not test
   it from Linux): start the app with NIV_MAC_GLASS=1 to put it in as well.                                                    */
static BOOL nvDebug(void) { return getenv("NIV_DEBUG") != NULL; }

/* blur N (0..100): the system gives only a few blur strengths (materials), so N picks the nearest:
     1..30  light   - NSVisualEffectMaterialSidebar   (soft, see-through)
    31..70  medium  - NSVisualEffectMaterialPopover   (clearly blurred)
    71..100 deep    - NSVisualEffectMaterialHUDWindow (strongest blur, darkest) */
static NSVisualEffectMaterial nvBlurMaterial(long n) {
    if (n <= 30) return NSVisualEffectMaterialSidebar;
    if (n <= 70) return NSVisualEffectMaterialPopover;
    return NSVisualEffectMaterialHUDWindow;
}


static NSVisualEffectView *nvBlurView(NSRect frame, long n) {
    NSVisualEffectView *fx = [[NSVisualEffectView alloc] initWithFrame:frame];
    fx.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    fx.blendingMode = NSVisualEffectBlendingModeBehindWindow;     /* the desktop behind the window */
    fx.state = NSVisualEffectStateActive;                         /* also blur when the window is not the front one */
    fx.material = nvBlurMaterial(n);
    fx.alphaValue = 1.0;                                          /* never below 1: alpha < 1 switches the blur off */
    return fx;
}

/* ---- blur N: the GAUSSIAN blur (Karan, Nov 26) -------------------------------------------------------------------
   The two forms:   blur     = the material blur above (NSVisualEffectView, HUDWindow)         - nothing changed there
                    blur N   = a gaussian blur of the desktop behind the window: a CABackdropLayer with one CAFilter "gaussianBlur".
   N (0..100) -> inputRadius N * 0.4 points (blur 100 = 40 pt).
   CABackdropLayer and CAFilter are PRIVATE API of QuartzCore: they are looked up at run time (NSClassFromString) and every call that
   could fail sits in @try.  When something is missing the window gets the material blur instead and  NIV_DEBUG=1  says so.
   This form has NO material colour at all: the colour comes only from the theme + opacity tint view above it, so opacity and blur
   work apart (opacity 20 + blur 40 = a see-through colour over a blurred desktop).                                              */
/* ---- the 2 forms of blur N (B1b fix, 26 Nov: Karan chose V5 as the default and V3 as the fallback; V1, V2, V4 are gone) ----------
   Karan's real Mac (macOS 27.2.1): a CABackdropLayer that is the content view's OWN layer (old V1/V2/V4) did not blur the desktop.
   The design stays: blur N = CABackdropLayer + CAFilter gaussianBlur, radius N * 0.4 pt.  Only how the layer is built is tried in 2 ways:
     V5  (default) the content view IS a real NSVisualEffectView (the thing that is known to blur); once its own layer tree exists every
         CABackdropLayer in it gets filters = [gaussianBlur N*0.4] and the material's colour layers are hidden (re-done on layout / appearance change)
     V3  (fallback) a plain content view with a separate subview (holder) whose layer is a plain CALayer and the CABackdropLayer is its SUBLAYER
         (how NSVisualEffectView builds it); after the window is shown the properties of the real NSVisualEffectView backdrop layer (a probe view)
         are copied onto ours
   The fallback happens by itself: V5 cannot be made at all (no CABackdropLayer / CAFilter class) -> V3 at once;  V5 is made but its layer tree has no
   CABackdropLayer (0.4 s after the window is shown) -> V3 is put in its place.  V3 cannot be made either -> the material blur (blur without number)
   and NIV_DEBUG=1 says so.   Debug: NIV_GAUSS_VARIANT=3 forces V3 (anything else = V5).
   NIV_DEBUG=1 also prints the layer tree of a real NSVisualEffectView and the property names of CABackdropLayer.                        */
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"

static int nvGaussVariant(void) {
    const char *e = getenv("NIV_GAUSS_VARIANT");
    return (e && atoi(e) == 3) ? 3 : 5;                             /* default: 5; 3 only when forced (it is also the automatic fallback) */
}

static void nvSetKV(id o, NSString *k, id v) {
    @try { [o setValue:v forKey:k]; }
    @catch (NSException *e) { if (nvDebug()) fprintf(stderr, "nvwin:   setValue for key %s refused: %s\n", [k UTF8String], [[e reason] UTF8String]); }
}
static id nvGetKV(id o, NSString *k) {
    @try { return [o valueForKey:k]; }
    @catch (NSException *e) { return nil; }
}

/* one CAFilter "gaussianBlur" with the radius, or nil (reason in *why) */
static id nvMakeGaussFilter(CGFloat radius, NSString **why) {
    Class cf = NSClassFromString(@"CAFilter");
    SEL mk = NSSelectorFromString(@"filterWithType:");
    if (!cf) { if (why) *why = @"class CAFilter not found"; return nil; }
    if (![cf respondsToSelector:mk]) { if (why) *why = @"CAFilter has no filterWithType:"; return nil; }
    @try {
        id f = [cf performSelector:mk withObject:@"gaussianBlur"];
        if (!f) { if (why) *why = @"CAFilter gaussianBlur could not be made"; return nil; }
        nvSetKV(f, @"name", @"gaussianBlur");
        nvSetKV(f, @"inputRadius", @(radius));
        nvSetKV(f, @"inputNormalizeEdges", @YES);                     /* no dark rim where the blur reaches the window edge */
        return f;
    } @catch (NSException *e) {
        if (why) *why = [NSString stringWithFormat:@"private API refused: %@", e.reason];
        return nil;
    }
}

/* our own CABackdropLayer with the filter (V3), or nil (reason in *why) */
static CALayer *nvMakeBackdropLayer(CGFloat radius, NSString **why) {
    Class bd = NSClassFromString(@"CABackdropLayer");
    if (!bd) { if (why) *why = @"class CABackdropLayer not found"; return nil; }
    id f = nvMakeGaussFilter(radius, why);
    if (!f) return nil;
    @try {
        CALayer *l = [[bd alloc] init];
        l.filters = @[f];
        nvSetKV(l, @"windowServerAware", @YES);                       /* the layer reads the desktop behind the window */
        nvSetKV(l, @"groupName", [@"niv.gauss." stringByAppendingString:[[NSUUID UUID] UUIDString]]);
        nvSetKV(l, @"scale", @1.0);
        nvSetKV(l, @"captureOnly", @NO);
        return l;
    } @catch (NSException *e) {
        if (why) *why = [NSString stringWithFormat:@"private API refused: %@", e.reason];
        return nil;
    }
}

static void nvFitLayer(CALayer *l, NSRect r) {
    if (!l) return;
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    l.frame = r;
    l.bounds = NSMakeRect(0, 0, r.size.width, r.size.height);
    [CATransaction commit];
}

/* V3: a plain view; the CABackdropLayer is its SUBLAYER */
@interface NvHolderView : NSView
@property (nonatomic, strong) CALayer *bd;
@end

@implementation NvHolderView
- (void)nvFit { if (self.bd) nvFitLayer(self.bd, self.bounds); }
- (void)viewDidMoveToWindow { [super viewDidMoveToWindow]; [self nvFit]; }
- (void)layout { [super layout]; [self nvFit]; }
- (void)setFrameSize:(NSSize)s { [super setFrameSize:s]; [self nvFit]; }
@end

/* ---- logging of layer trees (NIV_DEBUG=1) ---- */
static NSString *nvDescribeValue(id v) {
    if (!v) return @"(nil)";
    NSString *d = [v description];
    if ([d length] > 120) d = [[d substringToIndex:120] stringByAppendingString:@"..."];
    return [d stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
}

static void nvLogFilters(NSString *what, NSArray *fs, int depth) {
    if (![fs isKindOfClass:[NSArray class]] || [fs count] == 0) return;
    for (id f in fs) {
        NSMutableString *line = [NSMutableString string];
        [line appendFormat:@"%@ %@ name=%@", what, NSStringFromClass([f class]), nvDescribeValue(nvGetKV(f, @"name"))];
        id keys = nvGetKV(f, @"inputKeys");
        if ([keys isKindOfClass:[NSArray class]])
            for (id k in keys) [line appendFormat:@" %@=%@", k, nvDescribeValue(nvGetKV(f, k))];
        fprintf(stderr, "nvwin:   %*s%s\n", depth * 2, "", [line UTF8String]);
    }
}

static void nvLogLayerTree(CALayer *l, int depth) {
    NSString *cn = NSStringFromClass([l class]);
    fprintf(stderr, "nvwin:   %*s- %s frame=%s hidden=%d opacity=%.2f delegate=%s\n", depth * 2, "", [cn UTF8String],
            [NSStringFromRect(NSRectFromCGRect(l.frame)) UTF8String], (int)l.hidden, (double)l.opacity,
            l.delegate ? [NSStringFromClass([(id)l.delegate class]) UTF8String] : "nil");
    nvLogFilters(@"filter", l.filters, depth + 2);
    nvLogFilters(@"backgroundFilter", l.backgroundFilters, depth + 2);
    if (l.compositingFilter) fprintf(stderr, "nvwin:   %*scompositingFilter %s\n", depth * 2 + 4, "", [nvDescribeValue(l.compositingFilter) UTF8String]);
    if ([cn rangeOfString:@"Backdrop"].location != NSNotFound) {
        NSArray *keys = @[@"groupName", @"scale", @"zoom", @"bleedAmount", @"captureOnly", @"allowsGroupBlending", @"allowsInPlaceFiltering",
                          @"statisticsType", @"statisticsInterval", @"reducesCaptureBitDepth", @"ignoresScreenClip",
                          @"marksSublayersAsBackdropContent", @"windowServerAware", @"enabled", @"backdropRect"];
        NSMutableString *line = [NSMutableString stringWithString:@"backdrop keys:"];
        for (NSString *k in keys) [line appendFormat:@" %@=%@", k, nvDescribeValue(nvGetKV(l, k))];
        fprintf(stderr, "nvwin:   %*s%s\n", depth * 2 + 4, "", [line UTF8String]);
    }
    for (CALayer *s in [l.sublayers copy]) nvLogLayerTree(s, depth + 1);
}

static void nvLogClassProps(NSString *name) {
    Class c = NSClassFromString(name);
    if (!c) { fprintf(stderr, "nvwin:   class %s: not found\n", [name UTF8String]); return; }
    NSMutableString *line = [NSMutableString string];
    for (Class k = c; k && k != [CALayer class] && k != [NSObject class]; k = class_getSuperclass(k)) {
        unsigned n = 0;
        objc_property_t *p = class_copyPropertyList(k, &n);
        [line appendFormat:@" [%s:", class_getName(k)];
        for (unsigned i = 0; i < n; i++) [line appendFormat:@" %s", property_getName(p[i])];
        [line appendString:@"]"];
        free(p);
    }
    fprintf(stderr, "nvwin:   properties of %s:%s\n", [name UTF8String], [line UTF8String]);
}

/* ---- V5: patch the layer tree of a real NSVisualEffectView ---- */
static const char kNvPatched = 0;

static BOOL nvHasBackdrop(CALayer *l) {
    if ([NSStringFromClass([l class]) rangeOfString:@"Backdrop"].location != NSNotFound) return YES;
    for (CALayer *s in l.sublayers) if (![s.delegate isKindOfClass:[NSView class]] && nvHasBackdrop(s)) return YES;
    return NO;
}

/* every backdrop layer: filters = [gaussianBlur radius];  every colour layer of the material (no backdrop below it): hidden.
   Layers that belong to a view (their delegate is an NSView, e.g. our tint) are left alone.  Returns how many backdrop layers it patched.  */
static int nvPatchTree(CALayer *l, CGFloat radius, int depth) {
    int n = 0;
    BOOL isBd = [NSStringFromClass([l class]) rangeOfString:@"Backdrop"].location != NSNotFound;
    for (CALayer *s in [l.sublayers copy]) {
        if ([s.delegate isKindOfClass:[NSView class]]) continue;
        n += nvPatchTree(s, radius, depth + 1);
    }
    if (isBd) {
        NSNumber *done = objc_getAssociatedObject(l, &kNvPatched);
        if (!done || fabs([done doubleValue] - radius) > 0.001) {
            id f = nvMakeGaussFilter(radius, NULL);
            if (f) {
                l.filters = @[f];
                objc_setAssociatedObject(l, &kNvPatched, @(radius), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }
        }
        if (objc_getAssociatedObject(l, &kNvPatched)) n++;
    } else if (depth > 0 && !nvHasBackdrop(l)) {
        l.hidden = YES;                                               /* the material's own colour / tint layer */
    }
    return n;
}

@interface NvFxView : NSVisualEffectView
@property (nonatomic, assign) CGFloat gaussRadius;
@property (nonatomic, assign) int patched;
@end

@implementation NvFxView
- (void)nvPatch {
    if (!self.layer) return;
    @try { self.patched = nvPatchTree(self.layer, self.gaussRadius, 0); }
    @catch (NSException *e) { if (nvDebug()) fprintf(stderr, "nvwin: V5 patch refused: %s\n", [[e reason] UTF8String]); }
}
- (void)viewDidMoveToWindow { [super viewDidMoveToWindow]; [self nvPatch]; }
- (void)layout { [super layout]; [self nvPatch]; }
- (void)updateLayer { [super updateLayer]; [self nvPatch]; }
- (void)viewDidChangeEffectiveAppearance { [super viewDidChangeEffectiveAppearance]; [self nvPatch]; }
@end

/* B3: the same V5 patch (gaussianBlur on every CABackdropLayer, material colour layers hidden) for the NSVisualEffectView of ONE Button with blur N
   (nvbtn_mac.m).  layer = the NSVisualEffectView's layer; returns how many backdrop layers were patched (0 = the layer tree is not built yet / has none). */
int nvw_mac_gauss_patch(void *layer, double radius) {
    CALayer *l = (__bridge CALayer *)layer;
    if (!l) return 0;
    @try { return nvPatchTree(l, (CGFloat)radius, 0); }
    @catch (NSException *e) { return 0; }
}

/* The view that becomes the window's contentView for blur N: V5 (variant 5) or V3 (variant 3), or nil (reason in *why).
   V3 returns a plain clear view; nvGaussAttach (after win.contentView = it) adds the holder with the backdrop layer. */
static const char kNvHolder = 0;

static NSView *nvGaussView(NSRect frame, CGFloat radius, int variant, NSString **why) {
    if (variant == 5) {
        NvFxView *fx = [[NvFxView alloc] initWithFrame:frame];
        fx.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        fx.blendingMode = NSVisualEffectBlendingModeBehindWindow;
        fx.state = NSVisualEffectStateActive;
        fx.material = NSVisualEffectMaterialHUDWindow;
        fx.alphaValue = 1.0;
        fx.gaussRadius = radius;
        fx.wantsLayer = YES;
        if (!NSClassFromString(@"CABackdropLayer")) { if (why) *why = @"class CABackdropLayer not found"; return nil; }
        id f = nvMakeGaussFilter(radius, why);                       /* only to find out early that CAFilter is missing */
        if (!f) return nil;
        return fx;
    }
    CALayer *bd = nvMakeBackdropLayer(radius, why);                   /* V3 */
    if (!bd) return nil;
    NvHolderView *holder = [[NvHolderView alloc] initWithFrame:frame];
    holder.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    holder.wantsLayer = YES;
    holder.bd = bd;
    [holder.layer addSublayer:bd];
    nvFitLayer(bd, holder.bounds);
    NSView *root = [[NSView alloc] initWithFrame:frame];
    root.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    root.wantsLayer = YES;
    objc_setAssociatedObject(root, &kNvHolder, holder, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return root;
}

/* V3: put the holder in place.  root is already the window's contentView. */
static void nvGaussAttach(NSView *root) {
    NSView *holder = objc_getAssociatedObject(root, &kNvHolder);
    if (!holder) return;
    holder.frame = root.bounds;
    [root addSubview:holder positioned:NSWindowBelow relativeTo:nil];
}

/* copy what the real backdrop layer of an NSVisualEffectView has (V3), onto our layer */
static void nvCopyBackdropProps(CALayer *from, CALayer *to) {
    NSArray *keys = @[@"groupName", @"scale", @"zoom", @"bleedAmount", @"captureOnly", @"allowsGroupBlending", @"allowsInPlaceFiltering",
                      @"statisticsType", @"statisticsInterval", @"reducesCaptureBitDepth", @"ignoresScreenClip",
                      @"marksSublayersAsBackdropContent", @"windowServerAware", @"enabled"];
    for (NSString *k in keys) {
        id v = nvGetKV(from, k);
        if (!v) continue;
        nvSetKV(to, k, v);
        if (nvDebug()) fprintf(stderr, "nvwin:   V3: copied %s = %s\n", [k UTF8String], [nvDescribeValue(v) UTF8String]);
    }
}

static CALayer *nvFirstBackdrop(CALayer *l) {
    if ([NSStringFromClass([l class]) rangeOfString:@"Backdrop"].location != NSNotFound) return l;
    for (CALayer *s in l.sublayers) { CALayer *r = nvFirstBackdrop(s); if (r) return r; }
    return nil;
}

/* V5 -> V3 at run time: the NSVisualEffectView of V5 has no CABackdropLayer in its layer tree (fx.patched == 0).  Its own material layers are
   hidden and a V3 holder (our own CABackdropLayer in a sublayer) goes in below the tint.  Returns the holder's backdrop layer, or nil. */
static CALayer *nvFallbackToV3(NvFxView *fx) {
    NSString *why = nil;
    CALayer *bd = nvMakeBackdropLayer(fx.gaussRadius, &why);
    if (!bd) { if (nvDebug()) fprintf(stderr, "nvwin: FALLBACK: V3 cannot be made either (%s) -> the material blur stays\n", [why UTF8String]); return nil; }
    NvHolderView *holder = [[NvHolderView alloc] initWithFrame:fx.bounds];
    holder.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    holder.wantsLayer = YES;
    holder.bd = bd;
    [holder.layer addSublayer:bd];
    nvFitLayer(bd, holder.bounds);
    for (CALayer *l in [fx.layer.sublayers copy])
        if (![l.delegate isKindOfClass:[NSView class]]) l.hidden = YES;   /* the material's own layers (blur + colour); our tint view's layer stays */
    [fx addSubview:holder positioned:NSWindowBelow relativeTo:nil];
    objc_setAssociatedObject(fx, &kNvHolder, holder, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return bd;
}

/* after the window is on the screen: the late work of V3 and V5 (including the V5 -> V3 fallback), and the layer-tree log (NIV_DEBUG=1) */
static void nvGaussLate(NSWindow *win, NSView *root, int variant) {
    __weak NSWindow *w = win;
    __weak NSView *r = root;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSWindow *win2 = w; NSView *root2 = r;
        if (!win2 || !root2) return;
        if (variant == 5) {
            NvFxView *fx = (NvFxView *)root2;
            [fx nvPatch];
            if (nvDebug()) {
                fprintf(stderr, "nvwin: --- V5: layer tree of our NSVisualEffectView after the patch (%d backdrop layer(s) patched) ---\n", fx.patched);
                if (fx.layer) nvLogLayerTree(fx.layer, 0);
                nvLogClassProps(@"CABackdropLayer");
            }
            if (fx.patched == 0) {
                if (nvDebug()) fprintf(stderr, "nvwin: FALLBACK: V5 found no CABackdropLayer in the NSVisualEffectView layer tree -> V3 (own CABackdropLayer in a holder view)\n");
                if (!nvFallbackToV3(fx)) return;
                if (nvDebug()) fprintf(stderr, "nvwin: now V3 (fallback)\n");
            } else return;
        }
        /* V3 and the log: a probe NSVisualEffectView, so its layer tree gets built */
        if (variant != 3 && variant != 5 && !nvDebug()) return;
        NSVisualEffectView *probe = [[NSVisualEffectView alloc] initWithFrame:NSMakeRect(0, 0, 4, 4)];
        probe.blendingMode = NSVisualEffectBlendingModeBehindWindow;
        probe.state = NSVisualEffectStateActive;
        probe.material = NSVisualEffectMaterialHUDWindow;
        probe.wantsLayer = YES;
        [win2.contentView addSubview:probe positioned:NSWindowBelow relativeTo:nil];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (nvDebug()) {
                fprintf(stderr, "nvwin: --- layer tree of a real NSVisualEffectView (material HUDWindow) ---\n");
                if (probe.layer) nvLogLayerTree(probe.layer, 0);
                nvLogClassProps(@"CABackdropLayer");
            }
            {   /* V3 (forced, or the fallback of V5) */
                CALayer *real = probe.layer ? nvFirstBackdrop(probe.layer) : nil;
                NvHolderView *holder = objc_getAssociatedObject(root2, &kNvHolder);
                if (real && holder.bd) nvCopyBackdropProps(real, holder.bd);
                else if (nvDebug()) fprintf(stderr, "nvwin: V3: no CABackdropLayer found in the NSVisualEffectView tree - our own layer keeps its own keys\n");
            }
            [probe removeFromSuperview];
        });
    });
}

/* what this Mac is, for the log:  NIV_DEBUG=1 ./app   (the same as  sw_vers  in Terminal) */
static void nvLogSystem(void) {
    if (!nvDebug()) return;
    NSOperatingSystemVersion v = [[NSProcessInfo processInfo] operatingSystemVersion];
    fprintf(stderr, "nvwin: macOS %ld.%ld.%ld (%s)  NSGlassEffectView: %s\n", (long)v.majorVersion, (long)v.minorVersion, (long)v.patchVersion,
            [[[NSProcessInfo processInfo] operatingSystemVersionString] UTF8String], NSClassFromString(@"NSGlassEffectView") ? "yes" : "no");
}

/* ---- theme (B1b) ---------------------------------------------------------------------------------------------------------
   theme "hex" / rgb / rgba : one colour.   theme default : 1C1C1E in a dark system, FFFFFF in a light one.   theme invert : the opposite.
   theme light(..) dark(..) : one colour per mode.   The colour that is shown comes from nvw_theme_colour() (nvwin_core.c, same C on every system),
   so the same rule is tested by tests/os without a Mac.
   Live change: this app watches NSApp.effectiveAppearance (the SYSTEM's light/dark mode; a window whose own .appearance we force, below, does not
   change it) and calls nvApplyTheme() for every window, which sets the colour again and the window's own appearance (so the title, the three
   buttons and the system controls get the look that fits the colour: dark colour -> dark controls, light colour -> light controls).
   Where the colour goes:  - a window with blur or opacity or a colour with alpha < 100: the "nv.tint" view on top of the blur view (alpha of the
   colour x opacity); - a plain solid window: window.backgroundColor.   Transparency is only the word  opacity  (and the alpha of a written rgba).   */
static BOOL nvSystemDark(void) {
    /* S39 (4): NV_WIN_DARK=0 / 1 is a TEST flag (the panels / buttons / text already follow it in nvp_system_dark); the window colour ignored it, so on a dark Mac NV_WIN_DARK=0 gave light
       widgets on a dark window.  Not set (the real use) = the system, as before. */
    const char *ev = getenv("NV_WIN_DARK");
    if (ev && (ev[0] == '0' || ev[0] == '1')) return ev[0] == '1';
    NSAppearanceName n = [NSApp.effectiveAppearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]];
    return [n isEqualToString:NSAppearanceNameDarkAqua];
}

/* a written colour with alpha < 100 needs a see-through window, even without opacity / blur */
static BOOL nvThemeSeeThrough(const NvWinSpec *s) {
    if (s->theme_mode == 1) return s->theme_l[3] < 100;
    if (s->theme_mode == 4) return s->theme_l[3] < 100 || s->theme_d[3] < 100;
    return NO;
}

/* opacity x100 (0..10000) as the window shows it: written, else 80 when blur is written (nv_win_run sets it too), else -1 (opaque) */
static long nvOpacity(const NvWinSpec *s) {
    return s->opacity >= 0 ? s->opacity : (s->blur_mode ? 8000 : -1);
}

static NSView *nvFindTint(NSWindow *win) {
    for (NSView *v in win.contentView.subviews) if ([v.identifier isEqualToString:@"nv.tint"]) return v;
    return nil;
}

static void nvApplyTheme(NSWindow *win) {
    const NvWinSpec *s = &gSpec;
    BOOL dark = nvSystemDark();
    long c[4];
    nvw_theme_colour(s, dark, c);
    BOOL has = c[3] >= 0;
    if (has) {
        double lum = (0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]) / 255.0;
        win.appearance = [NSAppearance appearanceNamed:(lum < 0.5 ? NSAppearanceNameDarkAqua : NSAppearanceNameAqua)];
    } else {
        const char *tf = getenv("NV_WIN_DARK");       /* S39 (4): the test flag also sets the look of the system window (no colour written) */
        if (tf && (tf[0] == '0' || tf[0] == '1')) win.appearance = [NSAppearance appearanceNamed:(tf[0] == '1' ? NSAppearanceNameDarkAqua : NSAppearanceNameAqua)];
    }
    long opct = nvOpacity(s);
    CGFloat alpha = (has ? c[3] / 100.0 : 1.0) * (opct >= 0 ? opct / 10000.0 : 1.0);
    NSColor *base = has ? [NSColor colorWithSRGBRed:c[0] / 255.0 green:c[1] / 255.0 blue:c[2] / 255.0 alpha:1.0] : [NSColor windowBackgroundColor];
    NSView *tint = nvFindTint(win);
    [win.effectiveAppearance performAsCurrentDrawingAppearance:^{
        NSColor *col = [base colorWithAlphaComponent:alpha];
        if (tint) tint.layer.backgroundColor = col.CGColor;
        else if (has) win.backgroundColor = col;
    }];
    if (nvDebug())
        fprintf(stderr, "nvwin: theme mode %d, system %s -> %s %ld,%ld,%ld alpha %.0f%%  window appearance %s\n", s->theme_mode, dark ? "dark" : "light",
                has ? "colour" : "system colour", has ? c[0] : -1L, has ? c[1] : -1L, has ? c[2] : -1L, alpha * 100.0,
                win.appearance ? [win.appearance.name UTF8String] : "system");
}

@interface NvDelegate : NSObject <NSApplicationDelegate, NSWindowDelegate>
- (void)newWindow:(id)sender;
- (NSWindow *)makeWindowFor:(int)h;
@end

@implementation NvDelegate

/* Dock "New Window" / Cmd+N.  With the frame loop the core makes the window (a new "main" window, or only a raise when the main window is "only one window");
   without it (the old nv_win_run) the window is made here from the same spec, as before. */
- (void)newWindow:(id)sender {
    (void)sender;
    if (gFrameMode && gOpened > 0) { nv_win_open("main"); return; }
    [self makeWindowFor:(gOpened == 0 ? 0 : -1)];
}

/* h >= 0: the real window of handle h (gSpec is its spec already); h < 0: one more window of the old path (no handle) */
- (NSWindow *)makeWindowFor:(int)h {
    NvWinSpec *s = &gSpec;
    BOOL see = s->opacity >= 0 || s->blur_mode != 0 || nvThemeSeeThrough(s);                /* a see-through window needs the content under the title bar */
    NSWindowStyleMask mask = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable;
    if (!s->titlebar || see || s->has_radius || s->btop >= 0) mask |= NSWindowStyleMaskFullSizeContentView;
    NSRect rect = NSMakeRect(0, 0, s->w / 100.0, s->h / 100.0);
    if (s->remember_size && gOpened == 0) {                 /* remember size: the size of the last run (kept inside min / max size) */
        double rw, rh;
        if (nvRead2(nvKey(@"size"), &rw, &rh) && rw > 0 && rh > 0) {
            if (s->minw >= 0) { rw = MAX(rw, s->minw / 100.0); rh = MAX(rh, s->minh / 100.0); }
            if (s->maxw >= 0) { rw = MIN(rw, s->maxw / 100.0); rh = MIN(rh, s->maxh / 100.0); }
            rect = NSMakeRect(0, 0, rw, rh);
        }
    }
    NSWindow *win = [[NSWindow alloc] initWithContentRect:rect styleMask:mask backing:NSBackingStoreBuffered defer:NO];
    [win setReleasedWhenClosed:NO];
    [win setDelegate:self];
    [win setTitle:nvStr(s->title)];
    if (!s->titlebar) {
        win.titleVisibility = NSWindowTitleHidden;
        win.titlebarAppearsTransparent = YES;
    } else if (see || s->has_radius) {
        win.titlebarAppearsTransparent = YES;
    }
    if (s->minw >= 0) win.contentMinSize = NSMakeSize(s->minw / 100.0, s->minh / 100.0);
    if (s->maxw >= 0) win.contentMaxSize = NSMakeSize(s->maxw / 100.0, s->maxh / 100.0);

    /* colour: see nvApplyTheme (theme) - set after the views are made, and again when the system light/dark mode changes */
    /* opacity: how much of the theme colour covers what is behind (0..100).  blur: the desktop behind, blurred.
       blur written (either form) but opacity not written -> opacity 80 (nv_win_run sets it), otherwise the colour would hide the blur.
       Neither written -> fully opaque.  blur_mode: 1 = material (blur), 2 = gaussian (blur N).                                    */
    int gaussV = 0;                       /* the variant (5 or 3) of blur N that is really used, 0 = none (blur N not written, or the fallback) */
    NSView *gaussRoot = nil;
    long opct = nvOpacity(s);                                                    /* x100 */
    CGFloat alpha = opct >= 0 ? opct / 10000.0 : 1.0;
    BOOL tinted = opct >= 0 || nvThemeSeeThrough(s);      /* a colour with alpha < 100 is see-through even without opacity */
    if (s->blur_mode != 0 || tinted) {
        win.opaque = NO;
        win.backgroundColor = [NSColor clearColor];
        win.hasShadow = YES;
        NSView *root = nil;
        const char *how = "none";
        char howbuf[160];
        if (s->blur_mode != 0) {
            NSRect fr = NSMakeRect(0, 0, rect.size.width, rect.size.height);
            NSView *bv = nil;
            if (s->blur_mode == 2) {
                CGFloat radius = (s->blur / 100.0) * 0.4;                   /* N 0..100 -> 0..40 points */
                NSString *why = nil;
                gaussV = nvGaussVariant();                                  /* 5 by default, 3 when NIV_GAUSS_VARIANT=3 (see the block above) */
                bv = nvGaussView(fr, radius, gaussV, &why);
                if (!bv && gaussV == 5) {                                   /* V5 cannot be made -> V3 */
                    if (nvDebug()) fprintf(stderr, "nvwin: FALLBACK: V5 cannot be made (%s) -> V3\n", [why UTF8String]);
                    why = nil; gaussV = 3;
                    bv = nvGaussView(fr, radius, gaussV, &why);
                }
                if (bv) { snprintf(howbuf, sizeof howbuf, "gaussian V%d (%s)", gaussV, gaussV == 5 ? "NSVisualEffectView's own backdrop layer, filters -> CAFilter gaussianBlur; V3 if it has none" : "CABackdropLayer + CAFilter gaussianBlur"); how = howbuf; }
                else { gaussV = 0; if (nvDebug()) fprintf(stderr, "nvwin: FALLBACK: blur %.1f wanted the gaussian blur (V5 and V3), but %s -> the material blur is used\n", s->blur / 100.0, [why UTF8String]); }
            }
            if (!bv) {
                /* blur (no number): the content view IS the blur view (see the long comment above); also the fallback of blur N */
                bv = nvBlurView(fr, 80);                                    /* 80 -> NSVisualEffectMaterialHUDWindow */
                how = s->blur_mode == 2 ? "material HUDWindow (fallback)" : "material HUDWindow";
                Class glass = NSClassFromString(@"NSGlassEffectView");
                if (glass && getenv("NIV_MAC_GLASS")) {              /* macOS 26: optional Liquid Glass lens over the blur, below the tint */
                    NSView *g = [[glass alloc] initWithFrame:bv.bounds];
                    g.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
                    [bv addSubview:g];
                }
            }
            win.contentView = bv;
            if (gaussV == 3) nvGaussAttach(bv);
            gaussRoot = bv;
            root = bv;
        } else {
            root = win.contentView;
            root.wantsLayer = YES;
        }
        if (tinted) {
            /* the colour on top, a plain view: it never touches the blur view's own alpha; it is the ONLY colour of the gaussian form.
               nvApplyTheme sets its colour (theme colour alpha x opacity) now and again when the system light/dark mode changes */
            NSView *tint = [[NSView alloc] initWithFrame:root.bounds];
            tint.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
            tint.wantsLayer = YES;
            tint.identifier = @"nv.tint";
            [root addSubview:tint positioned:NSWindowAbove relativeTo:nil];
        }
        if (nvDebug())
            fprintf(stderr, "nvwin: window %d  blur %s  opacity %.0f%%%s  appearance %s\n", gOpened + 1, how, alpha * 100.0,
                    s->opacity_auto ? " (default 80, only blur was written)" : "",
                    win.appearance ? [win.appearance.name UTF8String] : "system");
    }
    nvApplyTheme(win);

    /* where: the first window in the middle, the next ones step down and right */
    if (gOpened == 0) {
        double rx = 0, ry = 0;
        BOOL have_pos = s->remember_pos && nvRead2(nvKey(@"pos"), &rx, &ry);     /* read BEFORE center: center moves the window and windowDidMove saves the place */
        [win center];
        if (have_pos) {       /* remember position: where it was, pulled back only when its title bar cannot be grabbed on any screen */
            NSRect fr = win.frame; fr.origin = NSMakePoint(rx, ry);
            [win setFrameOrigin:nvClampOrigin(fr)];
        }
        const char *slot = getenv("NIV_WIN_SLOT");                    /* glass_check_variants.sh: 2 programs side by side instead of on top of each other */
        if (slot && atoi(slot) > 0) {
            int k = atoi(slot) - 1;
            NSRect vf = [[NSScreen mainScreen] visibleFrame];
            [win setFrameOrigin:NSMakePoint(vf.origin.x + 30 + (k % 3) * (win.frame.size.width + 20), NSMaxY(vf) - 30 - (k / 3 + 1) * (win.frame.size.height + 20))];
        }
        gCascade = NSMakePoint(NSMinX(win.frame), NSMaxY(win.frame));
    }
    else { gCascade = [win cascadeTopLeftFromPoint:gCascade]; }
    gOpened++;
    [win makeKeyAndOrderFront:nil];
    if (gaussV != 0 && gaussRoot) nvGaussLate(win, gaussRoot, gaussV);
    nvButtons(win);
    nvShape(win);
    nvIcon(win);
    nvDragMonitor();
    if (h >= 0) {                                   /* B9: the handle of this window, and what only Window(..) can say */
        win.identifier = [NSString stringWithFormat:@"nvw.%d", h];
        if (!gWins) gWins = [NSMutableDictionary dictionary];
        [gWins setObject:win forKey:@(h)];
        nvm_mac_window_made((__bridge void *)win);       /* B14: drag and drop on the window */
        if (s->floating) win.level = NSFloatingWindowLevel;
        if (s->parent >= 0 && s->parent != h) {
            NSWindow *pw = [gWins objectForKey:@(s->parent)];
            if (pw) [pw addChildWindow:win ordered:NSWindowAbove];            /* moves with the parent, stays above it */
        }
        NSArray *screens = [NSScreen screens];
        if (s->screen > 0 && (NSUInteger)s->screen <= [screens count]) {       /* on screen N: in the middle of that screen */
            NSRect vf = [[screens objectAtIndex:s->screen - 1] visibleFrame];
            [win setFrameOrigin:NSMakePoint(NSMidX(vf) - win.frame.size.width / 2, NSMidY(vf) - win.frame.size.height / 2)];
        }
    }
    nvp_mac_attach((__bridge void *)win);          /* B2a: the panels of nivui { panel(..) } */
    return win;
}

- (void)observeValueForKeyPath:(NSString *)k ofObject:(id)o change:(NSDictionary *)c context:(void *)x {
    (void)k; (void)o; (void)c; (void)x;
    nvIcon(nil);                 /* the system theme changed */
    for (NSWindow *w in [NSApp windows]) if (w.delegate == self) { nvUse(w); nvApplyTheme(w); nvp_mac_theme((__bridge void *)w); nvButtons(w); nvShape(w); NSWindow *ww = w; dispatch_async(dispatch_get_main_queue(), ^{ nvButtons(ww); nvShape(ww); }); dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ nvButtons(ww); nvShape(ww); }); }        /* default / invert / light+dark: the colour follows the system live */
}

- (void)windowDidResize:(NSNotification *)n {
    NSWindow *w = n.object;
    nvUse(w);
    nvButtons(w);
    nvShape(w);
    nvRemember(w);
}

/* the green button's full screen: AppKit builds the title bar again (after the resize notices), and the three buttons are back at the system's place, half outside
   the window.  So they are put where the program asked for after the change, and once more a moment later (the animation is over then). */
static void nvButtonsLater(NSWindow *w) {
    nvButtons(w); nvShape(w);
    for (NSNumber *d in @[@0.05, @0.3, @0.8]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)([d doubleValue] * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ nvButtons(w); nvShape(w); });
    }
}
- (void)windowDidExitFullScreen:(NSNotification *)n { nvButtonsLater(n.object); }
- (void)windowDidEnterFullScreen:(NSNotification *)n { nvButtonsLater(n.object); }
- (void)windowDidEndLiveResize:(NSNotification *)n { nvButtonsLater(n.object); }

- (void)windowDidMove:(NSNotification *)n {
    nvUse(n.object);
    nvRemember(n.object);
}

/* the person closed a window (the red button, Cmd+W): the core hears it (closes with parent, quit when closed ..).  A window that the program closed itself
   (nvw_backend_close) is out of gWins already, so it is not told again. */
- (void)windowWillClose:(NSNotification *)n {
    NSWindow *w = n.object;
    nvUse(w);
    nvRemember(w);
    int h = nvHandleOf(w);
    if (h >= 0 && [gWins objectForKey:@(h)] == w) { [gWins removeObjectForKey:@(h)]; nv_win_user_closed(h); }
}

- (NSMenu *)applicationDockMenu:(NSApplication *)sender {
    (void)sender;
    NSMenu *m = [[NSMenu alloc] initWithTitle:@""];
    NSMenuItem *it = [m addItemWithTitle:@"New Window" action:@selector(newWindow:) keyEquivalent:@""];
    it.target = self;
    nvm_mac_dock_extend(m);                                   /* B14: the program's own Dock items go above (SDockItem), New Window can be switched off (SDockOptions) */
    return m;
}

/* B14: drag and drop of files / text on a window (the window forwards these to its delegate; nvmac_mac.m reads the pasteboard) */
- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)sender { return nvm_mac_drag_ok(sender) ? NSDragOperationCopy : NSDragOperationNone; }
- (BOOL)performDragOperation:(id<NSDraggingInfo>)sender { return nvm_mac_drag_take(sender) ? YES : NO; }

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    (void)sender;
    return !gSpec.keep_running;
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)flag {
    (void)sender;
    if (!flag && gSpec.keep_running) [self newWindow:nil];
    return YES;
}

@end

static NvDelegate *gDelegate;

static void nvMenus(NvDelegate *del) {
    NSString *name = nvAppName();
    NSMenu *bar = [[NSMenu alloc] initWithTitle:@""];

    NSMenuItem *appItem = [[NSMenuItem alloc] initWithTitle:@"" action:nil keyEquivalent:@""];
    [bar addItem:appItem];
    NSMenu *app = [[NSMenu alloc] initWithTitle:name];
    appItem.submenu = app;
    [app addItemWithTitle:[@"About " stringByAppendingString:name] action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@""];
    [app addItem:[NSMenuItem separatorItem]];
    [app addItemWithTitle:[@"Hide " stringByAppendingString:name] action:@selector(hide:) keyEquivalent:@"h"];
    NSMenuItem *others = [app addItemWithTitle:@"Hide Others" action:@selector(hideOtherApplications:) keyEquivalent:@"h"];
    others.keyEquivalentModifierMask = NSEventModifierFlagCommand | NSEventModifierFlagOption;
    [app addItemWithTitle:@"Show All" action:@selector(unhideAllApplications:) keyEquivalent:@""];
    [app addItem:[NSMenuItem separatorItem]];
    [app addItemWithTitle:[@"Quit " stringByAppendingString:name] action:@selector(terminate:) keyEquivalent:@"q"];

    NSMenuItem *winItem = [[NSMenuItem alloc] initWithTitle:@"Window" action:nil keyEquivalent:@""];
    [bar addItem:winItem];
    NSMenu *wm = [[NSMenu alloc] initWithTitle:@"Window"];
    winItem.submenu = wm;
    NSMenuItem *nw = [wm addItemWithTitle:@"New Window" action:@selector(newWindow:) keyEquivalent:@"n"];
    nw.target = del;
    [wm addItem:[NSMenuItem separatorItem]];
    [wm addItemWithTitle:@"Minimize" action:@selector(performMiniaturize:) keyEquivalent:@"m"];
    [wm addItemWithTitle:@"Zoom" action:@selector(performZoom:) keyEquivalent:@""];
    [wm addItem:[NSMenuItem separatorItem]];
    [wm addItemWithTitle:@"Bring All to Front" action:@selector(arrangeInFront:) keyEquivalent:@""];
    [NSApp setWindowsMenu:wm];       /* the system adds the list of the open windows here */
    [NSApp setMainMenu:bar];
}

/* bring the app and its window to the front at launch.  Since macOS 14 activateIgnoringOtherApps: alone may be ignored when the program was started from a terminal
   (the window then stays "inactive": grey window buttons).  So: the new cooperative call (macOS 14+) or the old ones, and the window made key again. */
static void nvActivateApp(void) {
    /* macOS 14 and newer: the cooperative [NSApp activate] and NSApplicationActivateAllWindows (the "ignoring other apps" words are deprecated there, S39); older systems keep the old calls */
    if (@available(macOS 14.0, *)) {
        [NSApp activate];
        [[NSRunningApplication currentApplication] activateWithOptions:NSApplicationActivateAllWindows];
    } else {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        [NSApp activateIgnoringOtherApps:YES];
        [[NSRunningApplication currentApplication] activateWithOptions:(NSApplicationActivateAllWindows | NSApplicationActivateIgnoringOtherApps)];
#pragma clang diagnostic pop
    }
    for (NSWindow *w in [NSApp windows]) if (w.visible && w.canBecomeKeyWindow) { [w makeKeyAndOrderFront:nil]; if (w.canBecomeMainWindow) [w makeMainWindow]; break; }
    if (getenv("NV_DEBUG"))
        for (NSWindow *w in [NSApp windows]) if (w.visible) {
            NSButton *c = [w standardWindowButton:NSWindowCloseButton];
            fprintf(stderr, "activate: appActive=%d key=%d main=%d closeEnabled=%d closeHidden=%d alpha=%.2f class=%s\n", (int)NSApp.isActive, (int)w.isKeyWindow,
                    (int)w.isMainWindow, (int)c.isEnabled, (int)c.isHidden, (double)w.alphaValue, class_getName([w class]));
        }
}

int nvw_backend_run(NvWinSpec *first) {
    @autoreleasepool {
        gSpec = *first;
        nvLogSystem();
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        gDelegate = [[NvDelegate alloc] init];
        [NSApp setDelegate:gDelegate];
        [NSApp addObserver:gDelegate forKeyPath:@"effectiveAppearance" options:0 context:NULL];
        nvMenus(gDelegate);
        [gDelegate newWindow:nil];
        nvActivateApp();
        [NSApp run];
    }
    return 0;
}

/* OutPanel opened / closed: the window grows (shrinks) by dl / dr / dt / db on the left / right / top / bottom.  The content keeps its place: a left or bottom strip
   moves the window origin (Cocoa y goes up).  It stays inside the screen: when it cannot grow as far as wanted it takes what the screen allows, and the content
   gets less (nvp_layout carves the strips from the real window size).  Written without a Mac to run it on (Linux build): Mac test is the person's. */
int nvw_backend_grow(NvWinSpec *first, double dl, double dr, double dt, double db) {
    (void)first;
    @autoreleasepool {
        NSWindow *win = (__bridge NSWindow *)nvw_mac_window(nvw_current());     /* B9: the window the core is on (nvw_enter) */
        if (!win) win = [NSApp mainWindow];
        if (!win) win = [NSApp keyWindow];
        if (!win) win = [[NSApp windows] firstObject];
        if (!win) return 0;
        NSRect f = win.frame, nf = f;
        nf.size.width += dl + dr;
        nf.size.height += dt + db;
        nf.origin.x -= dl;
        nf.origin.y -= db;
        NSScreen *sc = win.screen ? win.screen : [NSScreen mainScreen];
        NSRect vf = sc.visibleFrame;
        if (nf.size.width > vf.size.width) { nf.size.width = vf.size.width; }
        if (nf.size.height > vf.size.height) { nf.size.height = vf.size.height; }
        if (nf.origin.x < vf.origin.x) nf.origin.x = vf.origin.x;
        if (nf.origin.y < vf.origin.y) nf.origin.y = vf.origin.y;
        if (NSMaxX(nf) > NSMaxX(vf)) nf.origin.x = NSMaxX(vf) - nf.size.width;
        if (NSMaxY(nf) > NSMaxY(vf)) nf.origin.y = NSMaxY(vf) - nf.size.height;
        [win setFrame:nf display:YES animate:NO];
    }
    return 1;
}

/* B9: the core opens / closes / raises the real window of a handle (nv_win_frame, once per frame) */
int nvw_backend_open(int h, NvWinSpec *s) {
    @autoreleasepool {
        if (!gDelegate || (gWins && [gWins objectForKey:@(h)])) return 0;
        gSpec = *s;
        NSWindow *w = [gDelegate makeWindowFor:h];
        if (s->modal) { [w makeKeyAndOrderFront:nil]; }
    }
    return 1;
}
int nvw_backend_close(int h) {
    NSWindow *w = [gWins objectForKey:@(h)];
    if (!w) return 0;
    [gWins removeObjectForKey:@(h)];                  /* first: windowWillClose then does not tell the core */
    NSWindow *pw = w.parentWindow; if (pw) [pw removeChildWindow:w];
    [w close];
    return 1;
}
int nvw_backend_focus(int h) {
    NSWindow *w = [gWins objectForKey:@(h)];
    if (!w) return 0;
    [NSApp activateIgnoringOtherApps:YES];
    [w makeKeyAndOrderFront:nil];
    return 1;
}
int nvw_backend_content_size_of(int h, double *cw, double *ch) {
    NSWindow *w = [gWins objectForKey:@(h)];
    if (!w || !w.contentView) return 0;
    NSSize sz = w.contentView.bounds.size;
    if (sz.width < 1 || sz.height < 1) return 0;
    *cw = sz.width; *ch = sz.height;
    return 1;
}

/* the content size of the window NOW (the user resized it or went full screen): the buttons are placed for this size, not for the one the program asked for */
int nvw_backend_content_size(double *w, double *h) {
    NSWindow *win = [NSApp mainWindow];
    if (!win) for (NSWindow *q in [NSApp windows]) if (q.visible && q.contentView) { win = q; break; }
    if (!win || !win.contentView) return 0;
    NSSize s = win.contentView.bounds.size;
    if (s.width < 1 || s.height < 1) return 0;
    *w = s.width; *h = s.height;
    return 1;
}

/* B3: one pass of the frame loop  while win_frame(..) { .. }  (nvwin_core.c nv_win_frame).  The first pass opens the window like nvw_backend_run, but does not
   enter [NSApp run]: each pass draws the buttons of the frame that ended, then waits up to 16 ms for one event and hands it to the app (so the loop runs on
   every event and about 60 times a second at most).  The app ends the way it does in nvw_backend_run (the delegate / Cmd+Q call exit). */
int nvw_backend_frame(NvWinSpec *first, int is_first) {
    @autoreleasepool {
        if (is_first) {
            gSpec = *first;
            gFrameMode = 1;
            nvLogSystem();
            [NSApplication sharedApplication];
            [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
            gDelegate = [[NvDelegate alloc] init];
            [NSApp setDelegate:gDelegate];
            [NSApp addObserver:gDelegate forKeyPath:@"effectiveAppearance" options:0 context:NULL];
            nvMenus(gDelegate);
            [gDelegate newWindow:nil];
            nvActivateApp();
            [NSApp finishLaunching];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ nvActivateApp(); });
            return 1;
        }
        for (NSNumber *k in [gWins allKeys]) {                 /* B9: every open window draws the buttons / text boxes / panels of its own state */
            NSWindow *w = [gWins objectForKey:k];
            if (!w) continue;
            nvw_enter([k intValue]);
            nvb_mac_sync((__bridge void *)w);
            nvp_mac_refresh();
        }
        NSEvent *e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:[NSDate dateWithTimeIntervalSinceNow:0.016] inMode:NSDefaultRunLoopMode dequeue:YES];
        if (e) [NSApp sendEvent:e];
        [NSApp updateWindows];
    }
    return 1;
}
