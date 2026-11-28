/* nvinput_mac.m - keys of the Mac (B16): ONE local monitor turns NSEvent key events into nvi_route_key (nvinput.c): the focused TextBox gets what it can use, Tab moves the focus,
   and what is left is what Key(..).pressed / .released / .held hear.  Also the modifier keys (flagsChanged) and the wheel.  The mouse is in nvbtn_mac.m (it already owns that monitor).
   Written WITHOUT a compiler (Linux has no Cocoa): the first build_os.sh on the Mac decides.                                                                                        */
#import <Cocoa/Cocoa.h>
#include "nvinput.h"
void nvw_mac_enter(void *nswindow);   /* B9: the window an event belongs to becomes the live one (nvwin_mac.m) */

/* kVK_ANSI_* / kVK_* of Carbon -> nvkeys.h */
static const int nvMac2Key[128] = {
    [0] = NVK_A,
    [1] = NVK_S,
    [2] = NVK_D,
    [3] = NVK_F,
    [4] = NVK_H,
    [5] = NVK_G,
    [6] = NVK_Z,
    [7] = NVK_X,
    [8] = NVK_C,
    [9] = NVK_V,
    [11] = NVK_B,
    [12] = NVK_Q,
    [13] = NVK_W,
    [14] = NVK_E,
    [15] = NVK_R,
    [16] = NVK_Y,
    [17] = NVK_T,
    [18] = NVK_Num1,
    [19] = NVK_Num2,
    [20] = NVK_Num3,
    [21] = NVK_Num4,
    [22] = NVK_Num6,
    [23] = NVK_Num5,
    [24] = NVK_Equals,
    [25] = NVK_Num9,
    [26] = NVK_Num7,
    [27] = NVK_Minus,
    [28] = NVK_Num8,
    [29] = NVK_Num0,
    [30] = NVK_RightBracket,
    [31] = NVK_O,
    [32] = NVK_U,
    [33] = NVK_LeftBracket,
    [34] = NVK_I,
    [35] = NVK_P,
    [36] = NVK_Enter,
    [37] = NVK_L,
    [38] = NVK_J,
    [39] = NVK_Quote,
    [40] = NVK_K,
    [41] = NVK_Semicolon,
    [42] = NVK_Backslash,
    [43] = NVK_Comma,
    [44] = NVK_Slash,
    [45] = NVK_N,
    [46] = NVK_M,
    [47] = NVK_Dot,
    [48] = NVK_Tab,
    [49] = NVK_Space,
    [50] = NVK_Backtick,
    [51] = NVK_Backspace,
    [53] = NVK_Escape,
    [57] = NVK_CapsLock,
    [64] = NVK_F17,
    [65] = NVK_PadDot,
    [67] = NVK_PadStar,
    [69] = NVK_PadPlus,
    [71] = NVK_PadClear,
    [75] = NVK_PadSlash,
    [76] = NVK_PadEnter,
    [78] = NVK_PadMinus,
    [79] = NVK_F18,
    [80] = NVK_F19,
    [81] = NVK_PadEquals,
    [82] = NVK_Pad0,
    [83] = NVK_Pad1,
    [84] = NVK_Pad2,
    [85] = NVK_Pad3,
    [86] = NVK_Pad4,
    [87] = NVK_Pad5,
    [88] = NVK_Pad6,
    [89] = NVK_Pad7,
    [90] = NVK_F20,
    [91] = NVK_Pad8,
    [92] = NVK_Pad9,
    [96] = NVK_F5,
    [97] = NVK_F6,
    [98] = NVK_F7,
    [99] = NVK_F3,
    [100] = NVK_F8,
    [101] = NVK_F9,
    [103] = NVK_F11,
    [105] = NVK_F13,
    [106] = NVK_F16,
    [107] = NVK_F14,
    [109] = NVK_F10,
    [111] = NVK_F12,
    [113] = NVK_F15,
    [115] = NVK_Home,
    [116] = NVK_PageUp,
    [117] = NVK_Delete,
    [118] = NVK_F4,
    [119] = NVK_End,
    [120] = NVK_F2,
    [121] = NVK_PageDown,
    [122] = NVK_F1,
    [123] = NVK_Left,
    [124] = NVK_Right,
    [125] = NVK_Down,
    [126] = NVK_Up
};

static int nvModsOf(NSEventModifierFlags f) {
    int m = 0;
    if (f & NSEventModifierFlagCommand) m |= NVK_CMD;
    if (f & NSEventModifierFlagShift) m |= NVK_SHIFT;
    if (f & NSEventModifierFlagOption) m |= NVK_ALT;
    if (f & NSEventModifierFlagControl) m |= NVK_CTRL;
    return m;
}

int nvt_mac_ime_key(void *nsevent);   /* nvtext_mac.m */
static id gInKeyMon;
void nvi_mac_install(void) {
    if (gInKeyMon) return;
    gInKeyMon = [NSEvent addLocalMonitorForEventsMatchingMask:(NSEventMaskKeyDown | NSEventMaskKeyUp | NSEventMaskFlagsChanged | NSEventMaskScrollWheel)
                                                      handler:^NSEvent *(NSEvent *e) {
        { NSWindow *w0 = e.window ? e.window : [NSApp keyWindow]; if (w0) nvw_mac_enter((__bridge void *)w0); }       /* B9: the keys / wheel go to the window that has them */
        if (e.type == NSEventTypeScrollWheel) { nvi_scroll_event(e.scrollingDeltaX, e.scrollingDeltaY); return e; }
        int mods = nvModsOf(e.modifierFlags);
        if (e.type == NSEventTypeFlagsChanged) { nvi_mods_event(mods); return e; }
        int code = e.keyCode < 128 ? nvMac2Key[e.keyCode] : 0;
        if (e.type == NSEventTypeKeyUp) { nvi_route_key(code, 0, 0, mods, ""); return e; }
        if (nvt_mac_ime_key((__bridge void *)e)) return nil;       /* B11: an input method (Hindi ..) took the key */
        NSString *chars = e.characters;
        int taken = nvi_route_key(code, 1, e.isARepeat ? 1 : 0, mods, chars.length ? chars.UTF8String : "");
        return taken ? nil : e;      /* what a TextBox or the Tab focus used is not passed on; Cmd+Q, Cmd+W ... stay with the app */
    }];
}
