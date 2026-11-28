/* nvmac_mac.m - the Mac mel (B14), the Cocoa part (small).  Written WITHOUT a compiler (the Linux sandbox has no Cocoa): the first `bash selfhost/pkg/tools/build_os.sh` on the Mac
   is its first test.  What it shows is decided in nvmac.c (the same C everywhere); this file only turns it into AppKit:
   - menu bar: the program's menus go between the app menu and the Window menu (nvm_menu_plan), Help goes last;  Cmd+N of the Window menu gives its key up when the program uses it
   - Dock menu: the program's items above New Window (called from applicationDockMenu: of nvwin_mac.m)
   - open / save panels (NSOpenPanel / NSSavePanel), recent documents, drag and drop (the window's delegate calls nvm_mac_drag_*), drag out of a file
   - full screen, cursor, share (NSSharingServicePicker), Quick Look (QLPreviewPanel), toast (a small HUD), notification (UserNotifications; osascript when the program has no bundle)
   - the Document: the dot in the close button and the proxy icon of the window                                                                                              */
#import <Cocoa/Cocoa.h>
#import <Quartz/Quartz.h>
#import <UserNotifications/UserNotifications.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include "nvwin.h"
#include "nvmac.h"

void *nvw_mac_window(int h);        /* nvwin_mac.m */

/* ------------------------------------------------------------------------------------------------------------------------------------------------------- */
@interface NvmTarget : NSObject <NSDraggingSource>
- (void)picked:(NSMenuItem *)sender;
- (void)dockPicked:(NSMenuItem *)sender;
@end
@implementation NvmTarget
- (void)picked:(NSMenuItem *)sender { nvm_menu_click((int)sender.tag); }
- (void)dockPicked:(NSMenuItem *)sender { nvm_dock_click((int)sender.tag); }
- (NSDragOperation)draggingSession:(NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context { (void)session; (void)context; return NSDragOperationCopy; }
@end
static NvmTarget *gTarget;
static NvmTarget *nvmTarget(void) { if (!gTarget) gTarget = [[NvmTarget alloc] init]; return gTarget; }

static NSString *S(const char *s) { NSString *r = s ? [NSString stringWithUTF8String:s] : nil; return r ? r : @""; }
static void copyOut(NSString *s, char *out, size_t cap) { if (cap == 0) return; snprintf(out, cap, "%s", s ? [s UTF8String] : ""); }

/* ------------------------------------------------------------------------------------------------------------------------------------------------------- */
/* shortcut -> key equivalent */
static NSString *nvmKeyString(unsigned key) {
    if (key >= 0xF700) return [NSString stringWithFormat:@"%C", (unichar)key];
    if (key == 0x0D) return @"\r";
    if (key == 0x1B) return @"\x1b";
    if (key == 0x09) return @"\t";
    if (key == 0x7F) return [NSString stringWithFormat:@"%C", (unichar)0x08];     /* the Delete key (backspace) */
    return [[NSString stringWithFormat:@"%C", (unichar)key] lowercaseString];
}
static NSEventModifierFlags nvmMask(int mods) {
    NSEventModifierFlags m = 0;
    if (mods & 1) m |= NSEventModifierFlagCommand;
    if (mods & 2) m |= NSEventModifierFlagShift;
    if (mods & 4) m |= NSEventModifierFlagOption;
    if (mods & 8) m |= NSEventModifierFlagControl;
    return m;
}
static NSMenuItem *nvmMakeItem(const NvmItem *it, int idx, SEL action) {
    if (it->kind == 1) return [NSMenuItem separatorItem];
    NSMenuItem *mi = [[NSMenuItem alloc] initWithTitle:S(it->title) action:action keyEquivalent:(it->key ? nvmKeyString(it->key) : @"")];
    mi.target = nvmTarget();
    mi.tag = idx;
    mi.enabled = it->enabled != 0;
    if (it->key) mi.keyEquivalentModifierMask = nvmMask(it->mods);
    if (it->kind == 2) mi.state = it->checked ? NSControlStateValueOn : NSControlStateValueOff;
    return mi;
}

/* ------------------------------------------------------------------------------------------------------------------------------------------------------- */
/* the menu bar */
static NSMutableArray<NSMenuItem *> *gProgramMenus;     /* the top-level items we put into the main menu (taken out again before a rebuild) */
static int gBuiltVer = -1;

static void nvmRebuildMenus(void) {
    NSMenu *bar = NSApp.mainMenu;
    if (!bar) return;
    for (NSMenuItem *old in gProgramMenus) [bar removeItem:old];
    gProgramMenus = [NSMutableArray array];
    NvmOp ops[NVM_PLAN]; int n = nvm_menu_plan(ops, NVM_PLAN);
    NSMenu *stack[5] = {nil, nil, nil, nil, nil};      /* stack[d] = the menu that holds the things of depth d (d = 0: the menu bar, kept in `top`) */
    NSMutableArray<NSMenuItem *> *top = [NSMutableArray array];
    NSMenuItem *help = nil;
    for (int i = 0; i < n; i++) {
        int d = ops[i].depth; if (d > 3) continue;
        if (ops[i].op == 0) {
            NSMenuItem *host = [[NSMenuItem alloc] initWithTitle:S(ops[i].name) action:nil keyEquivalent:@""];
            NSMenu *sub = [[NSMenu alloc] initWithTitle:S(ops[i].name)];
            sub.autoenablesItems = NO;
            host.submenu = sub;
            if (d == 0) { if ([S(ops[i].name) isEqualToString:@"Help"]) help = host; else [top addObject:host]; }
            else if (stack[d]) [stack[d] addItem:host];
            stack[d + 1] = sub;
        } else if (d >= 1 && stack[d]) {
            [stack[d] addItem:nvmMakeItem(&nvm_menu[ops[i].idx], ops[i].idx, @selector(picked:))];
        }
    }
    NSInteger at = 1;                                   /* after the app menu, before the Window menu */
    NSMenu *wm = NSApp.windowsMenu;
    for (NSInteger k = 0; k < (NSInteger)bar.numberOfItems; k++) if (wm && [bar itemAtIndex:k].submenu == wm) { at = k; break; }
    for (NSMenuItem *m in top) { [bar insertItem:m atIndex:at++]; [gProgramMenus addObject:m]; }
    if (help) { [bar addItem:help]; [gProgramMenus addObject:help]; NSApp.helpMenu = help.submenu; }
    /* Cmd+N: when the program has its own item for it, the New Window item of the Window menu keeps no key (one key, one thing) */
    if (wm) for (NSMenuItem *it in wm.itemArray) if (it.action == NSSelectorFromString(@"newWindow:")) {
        if (nvm_shortcut_taken('n', 1)) it.keyEquivalent = @""; else { it.keyEquivalent = @"n"; it.keyEquivalentModifierMask = NSEventModifierFlagCommand; }
    }
}

/* the Dock menu: called from applicationDockMenu: (nvwin_mac.m) with the menu that holds New Window */
void nvm_mac_dock_extend(NSMenu *m) {
    NSInteger at = 0;
    for (int i = 0; i < nvm_dock_n; i++) { [m insertItem:nvmMakeItem(&nvm_dock[i], i, @selector(dockPicked:)) atIndex:at++]; }
    if (nvm_dock_n > 0 && m.numberOfItems > at) [m insertItem:[NSMenuItem separatorItem] atIndex:at];
    if (!nvm_dock_newwin) for (NSMenuItem *it in m.itemArray) if (it.action == NSSelectorFromString(@"newWindow:")) { [m removeItem:it]; break; }
}

/* ------------------------------------------------------------------------------------------------------------------------------------------------------- */
/* panels */
static void nvmTypes(NSSavePanel *p, const char *types) {
    if (!types || !*types) return;
    NSMutableArray *a = [NSMutableArray array];
    for (NSString *t in [S(types) componentsSeparatedByString:@","]) if (t.length) [a addObject:t];
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    if (a.count) p.allowedFileTypes = a;
#pragma clang diagnostic pop
}
int nvm_backend_alert(const char *title, const char *msg, const char *buttons, int style) {      /* B13 SAlert: NSAlert; the last label is the default (first added = right) */
    @autoreleasepool {
        NSAlert *a = [[NSAlert alloc] init];
        a.messageText = S(title); a.informativeText = S(msg);
        a.alertStyle = style == 1 ? NSAlertStyleCritical : style == 2 ? NSAlertStyleWarning : NSAlertStyleInformational;
        NSMutableArray *labels = [NSMutableArray array];
        for (NSString *b in [S(buttons) componentsSeparatedByString:@"\n"]) if (b.length) [labels addObject:b];
        if (labels.count == 0) [labels addObject:@"OK"];
        for (NSInteger i = (NSInteger)labels.count - 1; i >= 0; i--) [a addButtonWithTitle:labels[i]];
        [NSApp activateIgnoringOtherApps:YES];
        NSInteger r = [a runModal] - NSAlertFirstButtonReturn;
        return (int)((NSInteger)labels.count - 1 - r);
    }
}
int nvm_backend_open_panel(const char *title, const char *types, int mode, char *out, size_t cap) {
    @autoreleasepool {
        NSOpenPanel *p = [NSOpenPanel openPanel];
        if (title && *title) p.message = S(title);
        p.canChooseFiles = mode != 1;
        p.canChooseDirectories = mode == 1;
        p.allowsMultipleSelection = mode == 2;
        if (mode != 1) nvmTypes(p, types);
        [NSApp activateIgnoringOtherApps:YES];
        if ([p runModal] != NSModalResponseOK) { if (cap) out[0] = 0; return 0; }
        NSMutableArray *paths = [NSMutableArray array];
        for (NSURL *u in p.URLs) if (u.path) [paths addObject:u.path];
        copyOut([paths componentsJoinedByString:@"\n"], out, cap);
        return paths.count > 0;
    }
}
int nvm_backend_save_panel(const char *title, const char *name, const char *types, char *out, size_t cap) {
    @autoreleasepool {
        NSSavePanel *p = [NSSavePanel savePanel];
        if (title && *title) p.message = S(title);
        if (name && *name) p.nameFieldStringValue = S(name);
        nvmTypes(p, types);
        p.canCreateDirectories = YES;
        [NSApp activateIgnoringOtherApps:YES];
        if ([p runModal] != NSModalResponseOK || !p.URL.path) { if (cap) out[0] = 0; return 0; }
        copyOut(p.URL.path, out, cap);
        return 1;
    }
}
void nvm_backend_note_recent(const char *path) {
    if (!path || !*path) return;
    [[NSDocumentController sharedDocumentController] noteNewRecentDocumentURL:[NSURL fileURLWithPath:S(path)]];
}

/* ------------------------------------------------------------------------------------------------------------------------------------------------------- */
/* drag and drop: the window forwards draggingEntered: / performDragOperation: to its delegate (nvwin_mac.m) */
void nvm_mac_window_made(void *p) {
    NSWindow *w = (__bridge NSWindow *)p;
    [w registerForDraggedTypes:@[NSPasteboardTypeFileURL, NSPasteboardTypeString]];
}
int nvm_mac_drag_ok(id info) {
    NSPasteboard *pb = [info draggingPasteboard];
    return [pb canReadObjectForClasses:@[[NSURL class], [NSString class]] options:nil] ? 1 : 0;
}
int nvm_mac_drag_take(id info) {
    NSPasteboard *pb = [info draggingPasteboard];
    NSArray *urls = [pb readObjectsForClasses:@[[NSURL class]] options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}];
    if (urls.count) {
        NSMutableArray *paths = [NSMutableArray array];
        for (NSURL *u in urls) if (u.path) [paths addObject:u.path];
        nvm_drop_files([[paths componentsJoinedByString:@"\n"] UTF8String]);
        return 1;
    }
    NSString *t = [pb stringForType:NSPasteboardTypeString];
    if (t.length) { nvm_drop_text([t UTF8String]); return 1; }
    return 0;
}
static void nvmDragOut(const char *path) {
    NSWindow *w = NSApp.keyWindow ? NSApp.keyWindow : NSApp.mainWindow;
    NSEvent *ev = NSApp.currentEvent;
    if (!w || !ev || !w.contentView) return;
    NSURL *u = [NSURL fileURLWithPath:S(path)];
    NSDraggingItem *di = [[NSDraggingItem alloc] initWithPasteboardWriter:u];
    NSPoint pt = [w.contentView convertPoint:ev.locationInWindow fromView:nil];
    [di setDraggingFrame:NSMakeRect(pt.x - 16, pt.y - 16, 32, 32) contents:[[NSWorkspace sharedWorkspace] iconForFile:S(path)]];
    [w.contentView beginDraggingSessionWithItems:@[di] event:ev source:nvmTarget()];
}

/* ------------------------------------------------------------------------------------------------------------------------------------------------------- */
/* cursor */
static NSCursor *nvmCursor(const char *name) {
    if (!strcmp(name, "text")) return NSCursor.IBeamCursor;
    if (!strcmp(name, "hand")) return NSCursor.pointingHandCursor;
    if (!strcmp(name, "grab")) return NSCursor.openHandCursor;
    if (!strcmp(name, "grabbing")) return NSCursor.closedHandCursor;
    if (!strcmp(name, "crosshair")) return NSCursor.crosshairCursor;
    if (!strcmp(name, "not_allowed")) return NSCursor.operationNotAllowedCursor;
    if (!strcmp(name, "resize_left_right")) return NSCursor.resizeLeftRightCursor;
    if (!strcmp(name, "resize_up_down")) return NSCursor.resizeUpDownCursor;
    if (!strcmp(name, "resize_left")) return NSCursor.resizeLeftCursor;
    if (!strcmp(name, "resize_right")) return NSCursor.resizeRightCursor;
    if (!strcmp(name, "resize_up")) return NSCursor.resizeUpCursor;
    if (!strcmp(name, "resize_down")) return NSCursor.resizeDownCursor;
    if (!strcmp(name, "hidden")) { static NSCursor *none; if (!none) none = [[NSCursor alloc] initWithImage:[[NSImage alloc] initWithSize:NSMakeSize(1, 1)] hotSpot:NSZeroPoint]; return none; }
    return NSCursor.arrowCursor;
}

/* ------------------------------------------------------------------------------------------------------------------------------------------------------- */
/* share, Quick Look */
@interface NvmQuickLook : NSObject <QLPreviewPanelDataSource>
@property(nonatomic, strong) NSURL *url;
@end
@implementation NvmQuickLook
- (NSInteger)numberOfPreviewItemsInPreviewPanel:(QLPreviewPanel *)panel { (void)panel; return self.url ? 1 : 0; }
- (id<QLPreviewItem>)previewPanel:(QLPreviewPanel *)panel previewItemAtIndex:(NSInteger)index { (void)panel; (void)index; return self.url; }
@end
static NvmQuickLook *gQL;
static NSSharingServicePicker *gPicker;

static void nvmShare(int isFile, const char *what) {
    NSWindow *w = NSApp.keyWindow ? NSApp.keyWindow : NSApp.mainWindow;
    NSView *v = w.contentView; if (!v) return;
    id item = isFile ? (id)[NSURL fileURLWithPath:S(what)] : (id)S(what);
    gPicker = [[NSSharingServicePicker alloc] initWithItems:@[item]];
    NSPoint pt = [v convertPoint:[w mouseLocationOutsideOfEventStream] fromView:nil];
    [gPicker showRelativeToRect:NSMakeRect(pt.x, pt.y, 1, 1) ofView:v preferredEdge:NSRectEdgeMinY];
}
static void nvmQuickLook(const char *path) {
    if (!gQL) gQL = [[NvmQuickLook alloc] init];
    gQL.url = [NSURL fileURLWithPath:S(path)];
    QLPreviewPanel *p = [QLPreviewPanel sharedPreviewPanel];
    p.dataSource = gQL;
    [p reloadData];
    [p makeKeyAndOrderFront:nil];
}

/* ------------------------------------------------------------------------------------------------------------------------------------------------------- */
/* toast (a small HUD at the bottom of the window), notification */
static int gToasts = 0;
static void nvmToast(const char *text, int ms) {
    NSWindow *host = NSApp.keyWindow ? NSApp.keyWindow : NSApp.mainWindow;
    if (!host) return;
    NSTextField *label = [NSTextField labelWithString:S(text)];
    label.font = [NSFont systemFontOfSize:13 weight:NSFontWeightMedium];
    label.textColor = NSColor.whiteColor;
    NSSize ls = label.fittingSize;
    NSSize size = NSMakeSize(ls.width + 32, ls.height + 18);
    NSPanel *p = [[NSPanel alloc] initWithContentRect:NSMakeRect(0, 0, size.width, size.height) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO];
    p.opaque = NO; p.backgroundColor = NSColor.clearColor; p.hasShadow = YES; p.ignoresMouseEvents = YES; p.releasedWhenClosed = NO;
    NSVisualEffectView *bg = [[NSVisualEffectView alloc] initWithFrame:NSMakeRect(0, 0, size.width, size.height)];
    bg.material = NSVisualEffectMaterialHUDWindow; bg.blendingMode = NSVisualEffectBlendingModeBehindWindow; bg.state = NSVisualEffectStateActive;
    bg.wantsLayer = YES; bg.layer.cornerRadius = 10; bg.layer.masksToBounds = YES;
    label.frame = NSMakeRect(16, 9, ls.width, ls.height);
    [bg addSubview:label];
    p.contentView = bg;
    NSRect hf = host.frame;
    CGFloat y = hf.origin.y + 36 + gToasts * (size.height + 8);
    [p setFrameOrigin:NSMakePoint(hf.origin.x + (hf.size.width - size.width) / 2, y)];
    p.alphaValue = 0;
    [host addChildWindow:p ordered:NSWindowAbove];
    gToasts++;
    [NSAnimationContext runAnimationGroup:^(NSAnimationContext *c) { c.duration = 0.15; p.animator.alphaValue = 1; } completionHandler:nil];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)ms * (int64_t)NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        [NSAnimationContext runAnimationGroup:^(NSAnimationContext *c) { c.duration = 0.3; p.animator.alphaValue = 0; }
                            completionHandler:^{ [host removeChildWindow:p]; [p orderOut:nil]; if (gToasts > 0) gToasts--; }];
    });
}
static NSString *nvmEscape(NSString *s) { return [[s stringByReplacingOccurrencesOfString:@"\\" withString:@"\\\\"] stringByReplacingOccurrencesOfString:@"\"" withString:@"\\\""]; }
static void nvmNotify(const char *title, const char *body) {
    if ([NSBundle mainBundle].bundleIdentifier.length) {          /* an app bundle: the real Notification Center */
        UNUserNotificationCenter *c = [UNUserNotificationCenter currentNotificationCenter];
        NSString *t = S(title), *b = S(body);
        [c requestAuthorizationWithOptions:(UNAuthorizationOptionAlert | UNAuthorizationOptionSound) completionHandler:^(BOOL granted, NSError *err) {
            (void)err; if (!granted) return;
            UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
            content.title = t; content.body = b;
            UNNotificationRequest *r = [UNNotificationRequest requestWithIdentifier:[[NSUUID UUID] UUIDString] content:content trigger:nil];
            [c addNotificationRequest:r withCompletionHandler:nil];
        }];
        return;
    }
    /* `niv run` is not an app bundle: UserNotifications would stop the program, so the same message goes through osascript */
    NSString *script = [NSString stringWithFormat:@"display notification \"%@\" with title \"%@\"", nvmEscape(S(body)), nvmEscape(S(title))];
    NSTask *task = [[NSTask alloc] init];
    task.executableURL = [NSURL fileURLWithPath:@"/usr/bin/osascript"];
    task.arguments = @[@"-e", script];
    NSError *err = nil; [task launchAndReturnError:&err];
}

/* ------------------------------------------------------------------------------------------------------------------------------------------------------- */
/* one pass after the body of a frame (nvwin_core.c): applies everything the program asked of the Mac */
static int gFsPending[NVW_MAX];
void nvm_backend_sync(void) {
    @autoreleasepool {
        if (!NSApp || !NSApp.mainMenu) return;                                      /* the first frame: the application is not made yet */
        if (nvm_menu_ver != gBuiltVer) { gBuiltVer = nvm_menu_ver; nvmRebuildMenus(); }
        /* the cursor: only touched when the program asked for one (or just stopped asking) */
        static char last[24] = "arrow";
        if (strcmp(nvm_cursor, "arrow") != 0 || strcmp(last, "arrow") != 0) { [nvmCursor(nvm_cursor) set]; snprintf(last, sizeof last, "%s", nvm_cursor); }
        /* full screen */
        for (int h = 0; h < NVW_MAX; h++) {
            NSWindow *w = (__bridge NSWindow *)nvw_mac_window(h);
            if (!w) continue;
            int now = (w.styleMask & NSWindowStyleMaskFullScreen) ? 1 : 0;
            int want = nvm_fullscreen_wanted(h);
            if (want >= 0 && want != now) { if (gFsPending[h] != want + 1) { gFsPending[h] = want + 1; [w toggleFullScreen:nil]; } }
            else { gFsPending[h] = 0; nvm_fullscreen_seen(h, now); }
        }
        /* the Document: the dot in the close button and the file icon of the window */
        char *dp = NULL; int edited = 0;
        if (nvm_doc_state(&dp, &edited)) {
            NSWindow *w = (__bridge NSWindow *)nvw_mac_window(0);
            if (w) { w.representedFilename = S(dp); w.documentEdited = edited != 0; }
        }
        char buf[2048], buf2[1024]; int ms, isFile;
        while (nvm_toast_next(buf, sizeof buf, &ms)) nvmToast(buf, ms);
        while (nvm_notify_next(buf, sizeof buf, buf2, sizeof buf2)) nvmNotify(buf, buf2);
        if (nvm_share_next(&isFile, buf, sizeof buf)) nvmShare(isFile, buf);
        if (nvm_quicklook_next(buf, sizeof buf)) nvmQuickLook(buf);
        if (nvm_dragout_next(buf, sizeof buf)) nvmDragOut(buf);
    }
}
