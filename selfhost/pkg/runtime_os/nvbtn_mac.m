/* nvbtn_mac.m - draws the buttons of  panel(..).show { Button(..) }  in the real window and feeds the mouse back (Cocoa, ARC).  B3.
   One transparent flipped view (identifier "nv.buttons", y goes down like in nvbtn.c) lies over the window's content; it holds one layer per button
   (fill + stroke + corners, a text layer, an image layer).  The places come from nvb_place (nvbtn.c), the same as the NV_WIN_DUMP text.
   The mouse: a local event monitor finds the button under the pointer (nvb_hit): moving = hovered, press + release on the same button = clicked.
   They are read by  .hovered / .clicked  in the next frame.   Simple on purpose: one stroke width and one radius per button are drawn (the biggest / the
   top left one) when the sides differ.  Written without a Mac at hand (Linux sandbox): the first run on the Mac is the real test - see reports/B3.md.
   BOARD cl: every button is drawn from CAShapeLayers: a fill layer with its own path (a radius per corner: tl tr bl br) and a ring for the stroke (a width per side: top left
   bottom right, a colour per side; one ring when all four are the same, else four rings each cut to its side); all rects are snapped to device pixels (round(v * scale) / scale).
   BOARD cs: a button inside a GroupButtons / SGroup has no glass / blur of its own (one capsule only).  BOARD cm: SButton / SGroup color = the tint of the glass.
   BOARD cw: a Button holds many images and texts, each in its own layer.   */
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>
#include <string.h>
#include "nvbtn.h"
#include "nvinput.h"
void nvi_mac_install(void);

int nvw_mac_gauss_patch(void *layer, double radius);     /* nvwin_mac.m: the V5 gaussian patch of a layer tree */
int  nvt_mac_mouse(int phase, double x, double y, int clicks, int shift);     /* nvtext_mac.m: the text boxes take the mouse first (B7) */
void nvt_mac_sync(void *nswindow);
void nvterm_mac_sync(void *nswindow);                                         /* nvterm_mac.m: draws the Terminal(..) grids, the wheel, the clipboard (B39) */                                            /* nvtext_mac.m: draws the text inside the boxes, feeds the keys (B7) */

static const long *nvbPick(const NvCol *c, int dark) { return dark ? c->d : c->l; }

static CGColorRef nvbCG(const long c[4], double alphaMul) {
    NSColor *n = [NSColor colorWithSRGBRed:c[0] / 255.0 green:c[1] / 255.0 blue:c[2] / 255.0 alpha:(c[3] / 100.0) * alphaMul];
    return n.CGColor;
}

/* default colours (Karan: the same everywhere): light FFFFFF, dark 121213 */
static const long kLightDefault[4] = { 255, 255, 255, 100 };
static const long kDarkDefault[4]  = { 18, 18, 19, 100 };

static NSImage *nvbTinted(NSImage *im, const long c[4]) {
    NSImage *out = [im copy];
    [out lockFocus];
    [nvbCG(c, 1.0) ? [NSColor colorWithCGColor:nvbCG(c, 1.0)] : [NSColor whiteColor] set];
    NSRectFillUsingOperation(NSMakeRect(0, 0, out.size.width, out.size.height), NSCompositingOperationSourceAtop);
    [out unlockFocus];
    return out;
}

static NSFontWeight nvbWeight(int bold) {
    switch (bold) { case 0: return NSFontWeightLight; case 1: return NSFontWeightMedium; case 2: return NSFontWeightSemibold; case 3: return NSFontWeightHeavy; }
    return NSFontWeightRegular;
}

/* device pixel snapping (BOARD cl): a retina window has 2 pixels to a point, so v = 10.25 lies between two pixels and a thin stroke at the edge is cut */
static double nvbSn(double v, double sc) { return round(v * sc) / sc; }
static CGRect nvbSnapRect(CGRect r, double sc) {
    double x0 = nvbSn(r.origin.x, sc), y0 = nvbSn(r.origin.y, sc), x1 = nvbSn(r.origin.x + r.size.width, sc), y1 = nvbSn(r.origin.y + r.size.height, sc);
    return CGRectMake(x0, y0, x1 - x0, y1 - y0);
}

/* the corner radii (tl tr bl br) that fit the rect: when two radii on one side are more than the side, all are made smaller (a radius over half = a circle / pill, never a diamond) */
static void nvbClampRad(CGRect r, const double in[4], double out[4]) {
    double w = r.size.width, h = r.size.height, f = 1.0;
    double sums[4] = { in[0] + in[1], in[2] + in[3], in[0] + in[2], in[1] + in[3] };
    double lens[4] = { w, w, h, h };
    for (int k = 0; k < 4; k++) if (sums[k] > lens[k] && sums[k] > 0) f = MIN(f, lens[k] / sums[k]);
    for (int k = 0; k < 4; k++) out[k] = MAX(in[k] * f, 0.0);
}

/* a rounded rectangle with a radius per corner (y goes down: tl is the top left); the caller releases it */
static CGMutablePathRef nvbRR(CGRect r, const double rad[4]) {
    CGMutablePathRef p = CGPathCreateMutable();
    double x = r.origin.x, y = r.origin.y, w = r.size.width, h = r.size.height;
    CGPathMoveToPoint(p, NULL, x + rad[0], y);
    CGPathAddArcToPoint(p, NULL, x + w, y, x + w, y + rad[1], rad[1]);
    CGPathAddArcToPoint(p, NULL, x + w, y + h, x + w - rad[3], y + h, rad[3]);
    CGPathAddArcToPoint(p, NULL, x, y + h, x, y + h - rad[2], rad[2]);
    CGPathAddArcToPoint(p, NULL, x, y, x + rad[0], y, rad[0]);
    CGPathCloseSubpath(p);
    return p;
}

/* the path of Ellipse / Triangle / Star (B8) in the box lr (0, 0, w, h); the caller releases it.  Core Graphics, y goes down */
static CGMutablePathRef nvbShape(const NvBtn *b, CGRect lr) {
    CGMutablePathRef p = CGPathCreateMutable();
    double W = lr.size.width, H = lr.size.height;
    if (b->shape == 2) CGPathAddEllipseInRect(p, NULL, lr);
    else if (b->shape == 4) { CGPathMoveToPoint(p, NULL, W / 2, 0); CGPathAddLineToPoint(p, NULL, W, H); CGPathAddLineToPoint(p, NULL, 0, H); CGPathCloseSubpath(p); }
    else if (b->shape == 5) {
        int n = (int)((b->pts >= 0 ? b->pts : 500) / 100); if (n < 3) n = 3;
        double inner = (b->inner >= 0 ? b->inner : 4000) / 10000.0;
        for (int i = 0; i < 2 * n; i++) {
            double a = -M_PI / 2 + i * M_PI / n, k = (i % 2 == 0) ? 1.0 : inner;
            CGPoint q = CGPointMake(W / 2 + cos(a) * k * W / 2, H / 2 + sin(a) * k * H / 2);
            if (i == 0) CGPathMoveToPoint(p, NULL, q.x, q.y); else CGPathAddLineToPoint(p, NULL, q.x, q.y);
        }
        CGPathCloseSubpath(p);
    }
    return p;
}

/* the line of a Line (B8): from its first end to its second, inside its box (the numbers come from nvbtn.c, the same as the dump) */
static CGMutablePathRef nvbLinePath(const NvBtn *b, double scale) {
    double bw, bh, sx, sy, ex, ey;
    nvb_line_ends(b, &bw, &bh, &sx, &sy, &ex, &ey);
    CGMutablePathRef p = CGPathCreateMutable();
    CGPathMoveToPoint(p, NULL, sx * scale, sy * scale);
    CGPathAddLineToPoint(p, NULL, ex * scale, ey * scale);
    return p;
}

static CALayer *nvbFind(CALayer *box, NSString *name) {
    for (CALayer *s in box.sublayers) if ([s.name isEqualToString:name]) return s;
    return nil;
}

/* blur N of a Button: a real NSVisualEffectView (the thing that is known to blur, like the window's V5) whose backdrop layers get the gaussianBlur and whose
   material colour layers are hidden (nvwin_mac.m nvw_mac_gauss_patch).  While the layer tree is not built / has no backdrop layer the view just shows the
   material (= the blur without a number): the fallback.  blur (no number) uses a plain NSVisualEffectView, material HUDWindow like the window. */
@interface NvBtnFx : NSVisualEffectView
@property (nonatomic) double gaussRadius;
- (void)nvPatch;
@end
@implementation NvBtnFx
- (void)nvPatch { if (self.layer && self.gaussRadius > 0) nvw_mac_gauss_patch((__bridge void *)self.layer, self.gaussRadius); }
- (void)viewDidMoveToWindow { [super viewDidMoveToWindow]; [self nvPatch]; }
- (void)layout { [super layout]; [self nvPatch]; }
- (void)updateLayer { [super updateLayer]; [self nvPatch]; }
- (void)viewDidChangeEffectiveAppearance { [super viewDidChangeEffectiveAppearance]; [self nvPatch]; }
@end

/* the place of the effect views: lies below the buttons' view, the same size, never takes the mouse */
@interface NvFxHost : NSView
@end
@implementation NvFxHost
- (BOOL)isFlipped { return YES; }
- (NSView *)hitTest:(NSPoint)p { return nil; }
@end

@interface NvBtnsView : NSView
@property (nonatomic) int downBtn;
@property (nonatomic, weak) NSView *fxHost;
@end

@implementation NvBtnsView {
    NSMutableArray<CALayer *> *_boxes;
    NSMutableArray<CALayer *> *_cap, *_sel, *_pill;   /* per group (GroupButtons / SGroup): the capsule (fill + stroke), the selected fill, the hover pill (all below the buttons' layers) */
    NSMutableArray *_mat, *_gau, *_glass;            /* per button: its material / gaussian effect view, or NSNull (made when the button needs it) */
}
- (BOOL)isFlipped { return YES; }
- (NSView *)hitTest:(NSPoint)p { return nil; }       /* the mouse goes through: the monitor below reads it */
- (instancetype)initWithFrame:(NSRect)f {
    self = [super initWithFrame:f];
    if (self) {
        _boxes = [NSMutableArray array];
        _cap = [NSMutableArray array]; _sel = [NSMutableArray array]; _pill = [NSMutableArray array];
        _mat = [NSMutableArray array]; _gau = [NSMutableArray array]; _glass = [NSMutableArray array];
        _downBtn = -1;
        self.wantsLayer = YES;
        self.identifier = @"nv.buttons";
        self.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    }
    return self;
}

/* the effect view of button i: kind 0 material, 1 gaussian, 2 the system's Liquid Glass (NSGlassEffectView, macOS 26); made only when create is YES.
   Kind 2 is nil when this macOS has no NSGlassEffectView (looked up by name at run time): the SButton is then drawn like a normal button. */
- (NSView *)nvFx:(int)i kind:(int)k create:(BOOL)create {
    NSMutableArray *arr = k == 0 ? _mat : k == 1 ? _gau : _glass;
    while ((int)arr.count <= i) [arr addObject:[NSNull null]];
    id cur = arr[i];
    if (cur != [NSNull null]) return cur;
    if (!create || !self.fxHost) return nil;
    NSView *view = nil;
    if (k == 2) {
        Class gc = NSClassFromString(@"NSGlassEffectView");
        if (!gc) return nil;
        view = [[gc alloc] initWithFrame:NSZeroRect];
        if (!view) return nil;
    } else {
        NSVisualEffectView *fx = k == 1 ? [[NvBtnFx alloc] initWithFrame:NSZeroRect] : [[NSVisualEffectView alloc] initWithFrame:NSZeroRect];
        fx.blendingMode = NSVisualEffectBlendingModeBehindWindow;     /* the desktop behind the window, like the window's blur */
        fx.state = NSVisualEffectStateActive;
        fx.material = NSVisualEffectMaterialHUDWindow;
        fx.wantsLayer = YES;
        view = fx;
    }
    [self.fxHost addSubview:view];
    arr[i] = view;
    return view;
}

/* blur of button i: bl = -1 none (and 0), -200 the material, 1..10000 gaussian (N x100), -300 the system's glass (SButton).  The view takes the button's
   rect (a hover pop too) and its corner radii (tl tr bl br; the glass view has one radius: the biggest).  tint = the colour of the glass (SButton / SGroup color), nil = none. */
- (void)nvBlur:(int)i value:(long)bl rect:(CGRect)r radii:(const double *)rad4 tint:(NSColor *)tint {
    NSView *want = nil;
    int wk = -1;
    if (bl == -300) { wk = 2; want = [self nvFx:i kind:2 create:YES]; }
    else if (bl == -200) { wk = 0; want = [self nvFx:i kind:0 create:YES]; }
    else if (bl > 0) { wk = 1; want = [self nvFx:i kind:1 create:YES]; }
    for (int k = 0; k < 3; k++) {
        NSView *v = [self nvFx:i kind:k create:NO];
        if (v) v.hidden = (v != want);
    }
    if (!want) return;
    want.frame = r;
    double rad = MAX(MAX(rad4[0], rad4[1]), MAX(rad4[2], rad4[3]));
    if (wk == 2) {
        /* NSGlassEffectView: cornerRadius and tintColor are its own properties; they are set by key so this file builds with an older SDK as well */
        @try { [want setValue:@(rad) forKey:@"cornerRadius"]; }
        @catch (NSException *e) { }
        @try { [want setValue:tint forKey:@"tintColor"]; }
        @catch (NSException *e) { }
        return;
    }
    BOOL same = rad4[0] == rad4[1] && rad4[1] == rad4[2] && rad4[2] == rad4[3];
    if (same) {
        want.layer.mask = nil;
        want.layer.cornerRadius = rad;
        want.layer.masksToBounds = YES;
    } else {
        /* a radius per corner: a mask of the shape (the view is not flipped: its y goes up, so the top corners are the last two) */
        want.layer.cornerRadius = 0;
        want.layer.masksToBounds = NO;
        double rr[4] = { rad4[2], rad4[3], rad4[0], rad4[1] };
        CAShapeLayer *m = [CAShapeLayer layer];
        CGMutablePathRef pth = nvbRR(CGRectMake(0, 0, r.size.width, r.size.height), want.isFlipped ? rad4 : rr);
        m.path = pth; CGPathRelease(pth);
        want.layer.mask = m;
    }
    if (@available(macOS 10.15, *)) want.layer.cornerCurve = kCACornerCurveCircular;
    if (wk == 1) {
        NvBtnFx *gf = (NvBtnFx *)want;
        double radius = bl / 100.0 * 0.4;                         /* the same as the window: N * 0.4 pt */
        if (fabs(gf.gaussRadius - radius) > 0.001) gf.gaussRadius = radius;
        [gf nvPatch];
    }
}

- (double)nvScale { double sc = self.window ? self.window.backingScaleFactor : 2.0; return sc < 1.0 ? 1.0 : sc; }

/* the colour a SButton / SGroup tints its glass with: color (hover color while hovered), its alpha times opacity; nil = no colour written */
static NSColor *nvbTintOf(const NvCol *c, long opacity, int dark) {
    if (!c || !c->mode) return nil;
    const long *v = nvbPick(c, dark);
    double a = (v[3] / 100.0) * (opacity >= 0 ? opacity / 10000.0 : 1.0);
    return [NSColor colorWithSRGBRed:v[0] / 255.0 green:v[1] / 255.0 blue:v[2] / 255.0 alpha:a];
}

/* GroupButtons(..) / SGroup(..) (BOARD cj, ck): one capsule behind the buttons of the group.  GroupButtons = Niv's own glass (blur N / the material + a fill),
   SGroup = the system's Liquid Glass (NSGlassEffectView looked up by name at run time; older macOS: a plain capsule like GroupButtons without blur).
   Behind the buttons: the selected button gets a light round fill, the hovered one a round highlight (a pill).  The layers sit below the buttons' own layers. */
- (void)nvGroups:(int)dark {
    int g = 0;
    for (int k = 0; k < nvb_nl; k++) {
        const NvLay *l = &nvb_lays[k];
        if (!l->kind) continue;
        while ((int)_cap.count <= g) {
            CALayer *c = [CALayer layer], *sl = [CALayer layer], *p = [CALayer layer];
            [self.layer insertSublayer:p atIndex:0]; [self.layer insertSublayer:sl atIndex:0]; [self.layer insertSublayer:c atIndex:0];
            [_cap addObject:c]; [_sel addObject:sl]; [_pill addObject:p];
        }
        CALayer *c = _cap[g], *sl = _sel[g], *p = _pill[g];
        double sc = [self nvScale];
        CGRect r = nvbSnapRect(CGRectMake(l->x, l->y, l->w, l->h), sc);
        double half = MIN(r.size.width, r.size.height) / 2;
        double rad = l->radius >= 0 ? l->radius / 100.0 : half;           /* no radius written = a full capsule */
        if (rad > half) rad = half;
        int fxi = NVB_MAX + g;
        c.hidden = NO; c.frame = r; c.cornerRadius = rad;
        if (@available(macOS 10.15, *)) c.cornerCurve = kCACornerCurveCircular;
        if (l->kind == 2) {
            double rad4[4] = { rad, rad, rad, rad };
            [self nvBlur:fxi value:-300 rect:r radii:rad4 tint:nvbTintOf(&l->color, l->opacity, dark)];
            c.borderWidth = 0;
            /* no NSGlassEffectView on this macOS: a plain capsule with the default colour at opacity 30 */
            c.backgroundColor = [self nvFx:fxi kind:2 create:NO] ? NULL : nvbCG(dark ? kDarkDefault : kLightDefault, 0.3);
        } else {
            long bl = l->blur != -1 ? l->blur : 4000;                    /* a GroupButtons without blur written has blur 40 */
            double rad4[4] = { rad, rad, rad, rad };
            [self nvBlur:fxi value:(bl == 0 ? -1 : bl) rect:r radii:rad4 tint:nil];
            const long *fc = l->color.mode ? nvbPick(&l->color, dark) : (dark ? kDarkDefault : kLightDefault);
            c.backgroundColor = nvbCG(fc, (l->opacity >= 0 ? l->opacity : 3000) / 10000.0);
            double sw = l->stroke >= 0 ? l->stroke / 100.0 : 0;
            c.borderWidth = sw;
            c.borderColor = sw > 0 ? nvbCG(l->scol.mode ? nvbPick(&l->scol, dark) : (dark ? kLightDefault : kDarkDefault), 1.0) : NULL;
        }
        /* the selected button and the hovered button: a round fill behind them (light on dark, dark on light) */
        int si = l->selected >= 1 ? nvb_group_member(k, (int)l->selected - 1) : -1, hi = -1;
        for (int i = 0; i < nvb_n; i++) if (nvb_btns[i].lay == k && nvb_hovered[i]) hi = i;
        sl.hidden = si < 0; p.hidden = hi < 0;
        if (si >= 0) {
            const NvBtn *b = &nvb_btns[si];
            sl.frame = nvbSnapRect(CGRectMake(b->x, b->y, b->rw, b->rh), sc);
            sl.cornerRadius = MIN(b->rw, b->rh) / 2;
            sl.backgroundColor = dark ? [NSColor colorWithWhite:1.0 alpha:0.18].CGColor : [NSColor colorWithWhite:0.0 alpha:0.10].CGColor;
        }
        if (hi >= 0) {
            const NvBtn *b = &nvb_btns[hi];
            p.frame = nvbSnapRect(CGRectMake(b->x, b->y, b->rw, b->rh), sc);
            p.cornerRadius = MIN(b->rw, b->rh) / 2;
            p.backgroundColor = dark ? [NSColor colorWithWhite:1.0 alpha:0.12].CGColor : [NSColor colorWithWhite:0.0 alpha:0.07].CGColor;
        }
        g++;
    }
    for (; g < (int)_cap.count; g++) {
        _cap[g].hidden = YES; _sel[g].hidden = YES; _pill[g].hidden = YES;
        double z4[4] = { 0, 0, 0, 0 };
        [self nvBlur:NVB_MAX + g value:-1 rect:CGRectZero radii:z4 tint:nil];
    }
}

- (void)nvSync {
    int dark = nvp_system_dark();
    double sc = [self nvScale];
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    while ((int)_boxes.count < nvb_n) {
        CALayer *box = [CALayer layer];
        CAShapeLayer *fill = [CAShapeLayer layer]; fill.name = @"fill";
        [box addSublayer:fill];
        for (int q = 0; q < 4; q++) {
            CAShapeLayer *ring = [CAShapeLayer layer]; ring.name = [NSString stringWithFormat:@"s%d", q];
            ring.fillRule = kCAFillRuleEvenOdd;
            [box addSublayer:ring];
        }
        [self.layer addSublayer:box];
        [_boxes addObject:box];
    }
    double zero4[4] = { 0, 0, 0, 0 };
    for (int i = 0; i < (int)_boxes.count; i++) {
        CALayer *box = _boxes[i];
        if (i >= nvb_n) { box.hidden = YES; [self nvBlur:i value:-1 rect:CGRectZero radii:zero4 tint:nil]; continue; }
        const NvBtn *b = &nvb_btns[i];
        BOOL hov = nvb_hovered[i] != 0;
        BOOL ingroup = b->lay >= 0 && b->lay < nvb_nl && nvb_lays[b->lay].kind != 0;
        double om = b->opacity >= 0 ? b->opacity / 10000.0 : 1.0;
        if (hov && b->hopacity >= 0) om = b->hopacity / 10000.0;
        BOOL prs = b->has_press && nvi_down_widget() == i;                  /* clicked(..): the look while the mouse button is down (B16) */
        if (prs && b->popacity >= 0) om = b->popacity / 10000.0;
        CGRect r = CGRectMake(b->x, b->y, b->rw, b->rh);
        if (hov && b->pop > 0) {
            if (b->pop_px) r = CGRectInset(r, -b->pop / 100.0, -b->pop / 100.0);
            else { double k = b->pop / 100.0; r = CGRectInset(r, -(r.size.width * (k - 1)) / 2, -(r.size.height * (k - 1)) / 2); }
        }
        if (prs && b->ppush > 0) r = CGRectInset(r, b->ppush / 100.0, b->ppush / 100.0);
        r = nvbSnapRect(r, sc);                                  /* the frame lies on whole device pixels, after a hover pop too (BOARD cl) */
        double raw[4], rr[4];
        for (int k = 0; k < 4; k++) raw[k] = b->has_radius ? b->radius[k] / 100.0 : 0;
        BOOL isShape = b->kind == 3 && b->shape >= 2;                       /* Ellipse / Line / Triangle / Star: a path of their own (B8) */
        BOOL isLine = b->kind == 3 && b->shape == 3;
        if (b->kind == 3 && b->shape == 1) { for (int k = 0; k < 4; k++) raw[k] = MIN(r.size.width, r.size.height) / 2; }     /* a Circle is a Rect with the radius of half its size */
        nvbClampRad(r, raw, rr);
        box.hidden = NO;
        box.transform = CATransform3DIdentity;
        box.frame = r;
        box.contentsScale = sc;                              /* S40: every drawing layer of the button has the window's scale (a layer made by hand starts at 1) */
        for (CALayer *sub in box.sublayers) sub.contentsScale = sc;
        /* B6: a button of a Scroll is hidden when it is out of the area, and cut away outside the area and under the holds of its Scroll (a mask in the box's own coordinates) */
        if (b->scr1 > 0) {
            const NvScr *sc = &nvb_scrs[b->scr1 - 1];
            if (!nvb_visible(i)) box.hidden = YES;
            CGMutablePathRef cp = CGPathCreateMutable();
            CGPathAddRect(cp, NULL, CGRectMake(sc->ax - r.origin.x, sc->ay - r.origin.y, sc->aw, sc->ah));
            for (int q = 0; q < sc->nhold; q++) if (sc->hpanel[q] >= 0) CGPathAddRect(cp, NULL, CGRectMake(sc->hx[q] - r.origin.x, sc->hy[q] - r.origin.y, sc->hw[q], sc->hh[q]));
            CAShapeLayer *cm = [CAShapeLayer layer];
            cm.path = cp; cm.fillRule = kCAFillRuleEvenOdd; CGPathRelease(cp);
            box.mask = cm;
        } else box.mask = nil;
        if (b->kind == 3 && b->has_angle && !isLine) box.transform = CATransform3DMakeRotation(b->angle / 100.0 * M_PI / 180.0, 0, 0, 1);    /* turned round its middle, clockwise */
        CGRect lr = CGRectMake(0, 0, r.size.width, r.size.height);
        /* the fill: its own shape (a radius per corner).  An SButton has no fill of its own: its color is the tint of the glass */
        CAShapeLayer *fill = (CAShapeLayer *)nvbFind(box, @"fill");
        const NvCol *fc = (prs && b->pcolor.mode) ? &b->pcolor : (hov && b->hcolor.mode) ? &b->hcolor : &b->color;
        BOOL paint = !b->sys && (fc->mode || (b->kind == 3 && b->shape >= 1)) && !isLine;      /* a shape without color is drawn in the text colour */
        fill.hidden = !paint;
        if (paint) {
            CGMutablePathRef fp = isShape ? nvbShape(b, lr) : nvbRR(lr, rr);
            fill.path = fp; CGPathRelease(fp);
            fill.fillColor = nvbCG(fc->mode ? nvbPick(fc, dark) : (dark ? kLightDefault : kDarkDefault), om);
        }
        /* the stroke (S40, the way of Figma).  b->salign: where the line lies on the frame - inside (the default) | center | outside.  A width per side (top left bottom right), a colour per side.
           The numbers (the ring, the centre line, the radii) come from nvb_stroke_geom_of (= nvb_stroke_geom, nvstroke.h, tested on Linux).  Three ways:
           - four equal widths and one colour: ONE stroked path (lineWidth = the width, the centre line moved half a width in / out).  Nothing is cut, nothing is joined, so a 0.1 px line is
             only light (anti-aliased), never torn;
           - widths differ, one colour: ONE filled ring (outer minus inner), no mask;
           - colours differ: a ring for each side, cut to its side by a mask (the corner is a slanted line, as in Figma).
           Every layer has the window's contentsScale (before, the stroke layers were rasterized at 1x and stretched: thin lines were pixelated).  Only the FRAME lies on whole device pixels
           (above); a width is never rounded.  The words are in UI_WORDS.md (hairline / stroke inside|center|outside). */
        BOOL anyStroke = NO;
        double swr[4];
        for (int k = 0; k < 4; k++) { swr[k] = b->stroke[k] > 0 ? b->stroke[k] / 100.0 : 0; if (swr[k] > 0) anyStroke = YES; }
        int al = b->salign < 0 ? 0 : b->salign;
        NvStrokeGeom sg;
        nvb_stroke_geom_of(lr.size.width, lr.size.height, rr, swr, al, &sg);
        double *sw = sg.w;                                   /* the widths made smaller where they do not fit */
        if (isShape) anyStroke = NO;                         /* a path shape has one line round it, drawn below */
        long scl[4][4];
        for (int k = 0; k < 4; k++) {
            const NvCol *c = (hov && b->hscol.mode) ? &b->hscol : (b->sside[k].mode ? &b->sside[k] : &b->scol);
            const long *v = c->mode ? nvbPick(c, dark) : (dark ? kDarkDefault : kLightDefault);
            for (int q = 0; q < 4; q++) scl[k][q] = v[q];
        }
        BOOL sameCol = YES;
        for (int k = 1; k < 4; k++) for (int q = 0; q < 4; q++) if (scl[k][q] != scl[0][q]) sameCol = NO;
        for (int q = 0; q < 4; q++) { CAShapeLayer *ring0 = (CAShapeLayer *)nvbFind(box, [NSString stringWithFormat:@"s%d", q]); ring0.hidden = YES; ring0.mask = nil; }
        if (anyStroke && sameCol && sg.uniform) {
            CAShapeLayer *ring = (CAShapeLayer *)nvbFind(box, @"s0");
            CGRect mr = CGRectMake(sg.mx0, sg.my0, sg.mx1 - sg.mx0, sg.my1 - sg.my0);
            double mrad[4];
            nvbClampRad(mr, sg.mrad, mrad);
            CGMutablePathRef mp = nvbRR(mr, mrad);
            ring.path = mp; CGPathRelease(mp);
            ring.fillColor = NULL; ring.strokeColor = nvbCG(scl[0], 1.0); ring.lineWidth = sw[0];
            ring.lineJoin = kCALineJoinMiter; ring.lineCap = kCALineCapButt;
            ring.hidden = NO;
        } else if (anyStroke) {
            CGRect orr = CGRectMake(sg.ox0, sg.oy0, sg.ox1 - sg.ox0, sg.oy1 - sg.oy0), irr = CGRectMake(sg.ix0, sg.iy0, sg.ix1 - sg.ix0, sg.iy1 - sg.iy0);
            double orad[4], irad[4];
            nvbClampRad(orr, sg.orad, orad); nvbClampRad(irr, sg.irad, irad);
            CGMutablePathRef outer = nvbRR(orr, orad), inner = nvbRR(irr, irad), ringPath = CGPathCreateMutable();
            CGPathAddPath(ringPath, NULL, outer); CGPathAddPath(ringPath, NULL, inner);
            CGPathRelease(outer); CGPathRelease(inner);
            double ox0 = sg.ox0, oy0 = sg.oy0, ox1 = sg.ox1, oy1 = sg.oy1, ix0 = sg.ix0, iy0 = sg.iy0, ix1 = sg.ix1, iy1 = sg.iy1;
            CGPoint poly[4][4] = {
                { {ox0, oy0}, {ox1, oy0}, {ix1, iy0}, {ix0, iy0} },                     /* top */
                { {ox0, oy0}, {ix0, iy0}, {ix0, iy1}, {ox0, oy1} },                     /* left */
                { {ox0, oy1}, {ix0, iy1}, {ix1, iy1}, {ox1, oy1} },                     /* bottom */
                { {ox1, oy0}, {ox1, oy1}, {ix1, iy1}, {ix1, iy0} }                      /* right */
            };
            for (int q = 0; q < 4; q++) {
                CAShapeLayer *ring = (CAShapeLayer *)nvbFind(box, [NSString stringWithFormat:@"s%d", q]);
                BOOL on = sameCol ? q == 0 : sw[q] > 0;
                if (!on) continue;
                ring.hidden = NO;
                ring.strokeColor = NULL; ring.lineWidth = 0;
                ring.path = ringPath;
                ring.fillColor = nvbCG(scl[q], 1.0);
                if (!sameCol) {
                    CAShapeLayer *m = [CAShapeLayer layer];
                    m.contentsScale = sc;
                    CGMutablePathRef mp = CGPathCreateMutable();
                    CGPathAddLines(mp, NULL, poly[q], 4);
                    CGPathCloseSubpath(mp);
                    m.path = mp; CGPathRelease(mp);
                    ring.mask = m;
                }
            }
            CGPathRelease(ringPath);
        }
        if (isShape) {                                       /* Ellipse / Triangle / Star: a line round the path (stroke N);  Line: the line itself, in its color */
            CAShapeLayer *r0 = (CAShapeLayer *)nvbFind(box, @"s0");
            double lw = isLine ? (b->thick >= 0 ? b->thick / 100.0 : 2.0) : swr[0];
            r0.hidden = !(isLine || lw > 0);
            r0.mask = nil;
            if (!r0.hidden) {
                double ks = b->rw > 0 ? r.size.width / b->rw : 1.0;
                CGMutablePathRef sp = isLine ? nvbLinePath(b, ks) : nvbShape(b, lr);
                r0.path = sp;
                r0.fillColor = NULL;
                const long *scv = isLine ? (fc->mode ? nvbPick(fc, dark) : (dark ? kLightDefault : kDarkDefault)) : scl[0];
                r0.strokeColor = nvbCG(scv, isLine ? om : 1.0);
                r0.lineWidth = lw;
                r0.lineCap = (isLine && b->round_ends) ? kCALineCapRound : kCALineCapButt;
                r0.lineJoin = kCALineJoinRound;
                if (!isLine && al != 1) {
                    /* inside / outside (S40): the line is drawn twice as wide round the path and only the inner (the outer) half is kept by a mask (the shape; or a big rect minus the shape) */
                    r0.lineWidth = lw * 2;
                    CAShapeLayer *m = [CAShapeLayer layer];
                    m.contentsScale = sc;
                    CGMutablePathRef mk = CGPathCreateMutable();
                    if (al == 2) CGPathAddRect(mk, NULL, CGRectInset(lr, -lw * 2 - 2, -lw * 2 - 2));
                    CGPathAddPath(mk, NULL, sp);
                    m.path = mk; CGPathRelease(mk);
                    m.fillRule = kCAFillRuleEvenOdd;
                    r0.mask = m;
                }
                CGPathRelease(sp);
            }
        }
        /* blur N / blur: inside hover(..) the hover value counts while the pointer is on the button.  An SButton: the system's glass, tinted by its color (hover color while hovered);
           an SButton or a Button inside a GroupButtons / SGroup has no glass / blur of its own - the capsule of the group is the only one (BOARD cs) */
        long bv = b->sys ? -300 : ((hov && b->hblur != -1) ? b->hblur : b->blur);
        if (ingroup) bv = -1;
        [self nvBlur:i value:bv rect:r radii:rr tint:(b->sys ? nvbTintOf(fc, b->opacity, dark) : nil)];
        /* the images: every image(..) has its own layer (BOARD cw); they pop with the button */
        for (int q = 0; q < NVB_IMGS; q++) {
            NSString *nm = [NSString stringWithFormat:@"im%d", q];
            CALayer *iml = nvbFind(box, nm);
            if (q >= b->nimg) { if (iml) iml.hidden = YES; continue; }
            if (!iml) { iml = [CALayer layer]; iml.name = nm; iml.contentsGravity = kCAGravityResizeAspect; iml.contentsScale = sc; [box addSublayer:iml]; }
            const NvImg *im = &b->img[q];
            const char *ipath = dark ? (im->d ? im->d : im->l) : (im->l ? im->l : im->d);
            iml.contents = nil;
            iml.hidden = YES;
            if (ipath) {
                NSImage *pic = [[NSImage alloc] initWithContentsOfFile:[NSString stringWithUTF8String:ipath]];
                if (pic) {
                    if (im->color.mode) pic = nvbTinted(pic, nvbPick(&im->color, dark));
                    iml.contents = pic;
                    iml.hidden = NO;
                    double ks = b->rw > 0 ? r.size.width / b->rw : 1.0;   /* the picture pops with the button (hover pop) */
                    double iw = im->w >= 0 ? im->w / 100.0 * ks : r.size.width / 2, ih = im->h >= 0 ? im->h / 100.0 * ks : iw;
                    /* where it sits (BOARD ci): left / right N px from that side, top / bottom N px; nothing written = the middle */
                    double ix = (r.size.width - iw) / 2, iy = (r.size.height - ih) / 2;
                    if (im->pl[0] == 1) ix = im->po[0] / 100.0 * ks; else if (im->pl[0] == 2) ix = r.size.width - iw - im->po[0] / 100.0 * ks;
                    if (im->pl[1] == 1) iy = im->po[1] / 100.0 * ks; else if (im->pl[1] == 2) iy = r.size.height - ih - im->po[1] / 100.0 * ks;
                    iml.frame = CGRectMake(ix, iy, iw, ih);
                }
            }
        }
        /* the texts: every text(..) has its own layer (BOARD cw) */
        for (int q = 0; q < NVB_TXTS; q++) {
            NSString *nm = [NSString stringWithFormat:@"tx%d", q];
            CATextLayer *tl = (CATextLayer *)nvbFind(box, nm);
            if (q >= b->ntxt || !b->txt[q].s) { if (tl) tl.hidden = YES; continue; }
            if (!tl) { tl = [CATextLayer layer]; tl.name = nm; tl.alignmentMode = kCAAlignmentCenter; tl.contentsScale = sc; [box addSublayer:tl]; }
            const NvTxt *t = &b->txt[q];
            tl.hidden = NO;
            /* B11 (written without a compiler): heading / small / mono / italic / underline / strike / link colour; the same sizes as nvbtn.c (heading 22, small 11) */
            double fs = t->size >= 0 ? t->size / 100.0 : (t->style & 1) ? 22.0 : (t->style & 2) ? 11.0 : 13.0;
            NSFontWeight wt = ((t->style & 1) && t->bold < 0) ? NSFontWeightSemibold : nvbWeight(t->bold);
            NSFont *f = (t->style & 4) ? [NSFont monospacedSystemFontOfSize:fs weight:wt] : [NSFont systemFontOfSize:fs weight:wt];
            if (t->style & 8) f = [[NSFontManager sharedFontManager] convertFont:f toHaveTrait:NSItalicFontMask];
            /* an unwritten text colour is  default: 121213 on light, FFFFFF on dark (BOARD bz); a link has its own blue (0A5FFF light, 6CB6FF dark) */
            static const long kLinkL[4] = { 10, 95, 255, 100 }, kLinkD[4] = { 108, 182, 255, 100 };
            const long *tc = t->color.mode ? nvbPick(&t->color, dark) : (b->url ? (dark ? kLinkD : kLinkL) : (dark ? kLightDefault : kDarkDefault));
            NSMutableDictionary *at = [NSMutableDictionary dictionaryWithObjectsAndKeys:f, NSFontAttributeName, [NSColor colorWithCGColor:nvbCG(tc, 1.0)], NSForegroundColorAttributeName, nil];
            if ((t->style & 16) || b->url) at[NSUnderlineStyleAttributeName] = @(NSUnderlineStyleSingle);
            if (t->style & 64) at[NSStrikethroughStyleAttributeName] = @(NSUnderlineStyleSingle);
            tl.string = [[NSAttributedString alloc] initWithString:[NSString stringWithUTF8String:t->s] attributes:at];
            double lh = fs * 1.25, tx = 0, tw = r.size.width, ty = (r.size.height - lh) / 2;
            /* where the text sits (BOARD ci): left / right N px (the text is aligned to that side), top / bottom N px; nothing written = the middle */
            tl.alignmentMode = kCAAlignmentCenter;
            if (t->align == 0) tl.alignmentMode = kCAAlignmentLeft; else if (t->align == 2) tl.alignmentMode = kCAAlignmentRight;
            if (t->pl[0] == 1) { tx = t->po[0] / 100.0; tw = r.size.width - tx; tl.alignmentMode = kCAAlignmentLeft; }
            else if (t->pl[0] == 2) { tw = r.size.width - t->po[0] / 100.0; tl.alignmentMode = kCAAlignmentRight; }
            if (t->pl[1] == 1) ty = t->po[1] / 100.0; else if (t->pl[1] == 2) ty = r.size.height - lh - t->po[1] / 100.0;
            tl.frame = CGRectMake(tx, ty, tw, lh);
        }
    }
    [self nvGroups:dark];
    [CATransaction commit];
    /* the tooltip of the hovered button */
    NSString *tip = nil;
    for (int i = 0; i < nvb_n; i++) if (nvb_hovered[i] && nvb_btns[i].hover_text) tip = [NSString stringWithUTF8String:nvb_btns[i].hover_text];
    self.toolTip = tip;
}
@end

/* B11: a Link opens its page with the default browser (nvbtn.c calls nvb_url_hook; without it a test run prints "link opened") */
static void nvbOpenUrl(const char *url) {
    NSString *u = [NSString stringWithUTF8String:url ? url : ""];
    NSURL *nu = u.length ? [NSURL URLWithString:u] : nil;
    if (nu) [[NSWorkspace sharedWorkspace] openURL:nu];
}
static id gMon;
void nvw_mac_enter(void *nswindow);   /* B9: the window an event belongs to becomes the live one (nvwin_mac.m) */
int  nvw_mac_blocked(void *nswindow);  /* B9: 1 = a modal child window is open above this one: it takes no mouse */
static NvBtnsView *nvbFindView(NSWindow *w) {
    if (!w || !w.contentView) return nil;
    for (NSView *s in w.contentView.subviews) if ([s.identifier isEqual:@"nv.buttons"]) return (NvBtnsView *)s;
    return nil;
}

void nvb_mac_sync(void *nswindow) {
    nvb_url_hook = nvbOpenUrl;
    NSWindow *win = (__bridge NSWindow *)nswindow;
    if (!win) { for (NSWindow *w in [NSApp windows]) { if (w.contentView) { win = w; break; } } }
    if (!win) return;
    NSView *root = win.contentView.superview ?: win.contentView;
    NvBtnsView *v = nil;
    for (NSView *s in win.contentView.subviews) if ([s.identifier isEqual:@"nv.buttons"]) v = (NvBtnsView *)s;
    if (!v) {
        v = [[NvBtnsView alloc] initWithFrame:win.contentView.bounds];
        [win.contentView addSubview:v positioned:NSWindowAbove relativeTo:nil];
        NvFxHost *host = [[NvFxHost alloc] initWithFrame:win.contentView.bounds];      /* the blur views of the buttons go below the buttons' view */
        host.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        host.identifier = @"nv.buttons.fx";
        [win.contentView addSubview:host positioned:NSWindowBelow relativeTo:v];
        v.fxHost = host;
        win.acceptsMouseMovedEvents = YES;
    }
    (void)root;
    if (!gMon) {
        gMon = [NSEvent addLocalMonitorForEventsMatchingMask:(NSEventMaskMouseMoved | NSEventMaskLeftMouseDown | NSEventMaskLeftMouseUp | NSEventMaskLeftMouseDragged | NSEventMaskRightMouseDown | NSEventMaskRightMouseUp | NSEventMaskRightMouseDragged | NSEventMaskOtherMouseDown | NSEventMaskOtherMouseUp | NSEventMaskOtherMouseDragged)
                                                     handler:^NSEvent *(NSEvent *e) {
            NvBtnsView *view = nvbFindView(e.window);                       /* B9: the buttons of the window the event came from */
            if (!view) return e;
            if (nvw_mac_blocked((__bridge void *)e.window)) return (e.type == NSEventTypeMouseMoved) ? e : nil;     /* a modal window is open: this one takes no mouse */
            nvw_mac_enter((__bridge void *)e.window);
            NSPoint p = [view convertPoint:e.locationInWindow fromView:nil];
            {   /* a TextBox under the pointer (or being dragged) takes the mouse (B7, nvtext_mac.m); a click anywhere else takes the keyboard away from it */
                int ph = e.type == NSEventTypeLeftMouseDown ? 0 : e.type == NSEventTypeLeftMouseDragged ? 1 : e.type == NSEventTypeLeftMouseUp ? 2 : -1;
                if (ph >= 0 && nvt_mac_mouse(ph, p.x, p.y, (int)e.clickCount, (e.modifierFlags & NSEventModifierFlagShift) != 0)) {
                    if (ph == 0 && !view.window.isKeyWindow) [view.window makeKeyAndOrderFront:nil];
                    memset(nvb_hovered, 0, sizeof nvb_hovered);
                    return nil;
                }
            }
            /* B16: every mouse event goes to nvinput.c (hit test with turned shapes, the flags .clicked .right_clicked .double_clicked .pressed .released .dragged .hovered) */
            int kind = e.type == NSEventTypeMouseMoved ? 0
                     : (e.type == NSEventTypeLeftMouseDown || e.type == NSEventTypeRightMouseDown || e.type == NSEventTypeOtherMouseDown) ? 1
                     : (e.type == NSEventTypeLeftMouseUp || e.type == NSEventTypeRightMouseUp || e.type == NSEventTypeOtherMouseUp) ? 2 : 3;
            int btn = (e.type == NSEventTypeRightMouseDown || e.type == NSEventTypeRightMouseUp || e.type == NSEventTypeRightMouseDragged) ? 1
                    : (e.type == NSEventTypeOtherMouseDown || e.type == NSEventTypeOtherMouseUp || e.type == NSEventTypeOtherMouseDragged) ? 2 : 0;
            int eat = nvi_mouse_event(kind, btn, p.x, p.y, (int)e.clickCount);
            /* a left press on a widget: AppKit would start its own window move on a press in the title-bar strip and eat the mouse-up, so the press is taken here */
            if (kind == 1 && eat) {
                if (!view.window.isKeyWindow) [view.window makeKeyAndOrderFront:nil];
                return nil;
            }
            return e;
        }];
    }
    nvi_mac_install();
    static id gScrMon;                  /* B6: the wheel / two fingers move the Scroll under the pointer (nvbtn.c nvb_scroll_by) */
    if (!gScrMon) {
        __weak NvBtnsView *wv2 = v;
        gScrMon = [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskScrollWheel handler:^NSEvent *(NSEvent *e) {
            NvBtnsView *view = wv2;
            if (!view || e.window != view.window) return e;
            NSPoint p = [view convertPoint:e.locationInWindow fromView:nil];
            double k = e.hasPreciseScrollingDeltas ? 1.0 : 10.0;
            return nvb_scroll_by(p.x, p.y, -e.scrollingDeltaY * k) ? nil : e;
        }];
    }
    [v nvSync];
    nvt_mac_sync((__bridge void *)win);
    nvterm_mac_sync((__bridge void *)win);
}
