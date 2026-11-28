/* nvkeys.h - THE list of key names (B16).  One enum for every platform: a key is a PHYSICAL key (Num5 is the 5 of the top row whatever is printed on it);
   the letter a person typed (%, a Hindi letter) comes through typed text, not through Key.  Code = position in this list + 1 (0 = no key).  The Niv side
   (src/uiwords.niv kw_key_names) has the same list in the same order: tests/os/key_names_check.sh compares the two.  Modifiers are not keys: Cmd Shift Alt Ctrl. */
#ifndef NVKEYS_H
#define NVKEYS_H
#define NVK_CMD 1
#define NVK_SHIFT 2
#define NVK_ALT 4
#define NVK_CTRL 8
#define NVK_LIST(X) \
    X(A) X(B) X(C) X(D) X(E) X(F) X(G) X(H) X(I) X(J) \
    X(K) X(L) X(M) X(N) X(O) X(P) X(Q) X(R) X(S) X(T) \
    X(U) X(V) X(W) X(X) X(Y) X(Z) X(Num0) X(Num1) X(Num2) X(Num3) \
    X(Num4) X(Num5) X(Num6) X(Num7) X(Num8) X(Num9) X(Pad0) X(Pad1) X(Pad2) X(Pad3) \
    X(Pad4) X(Pad5) X(Pad6) X(Pad7) X(Pad8) X(Pad9) X(PadDot) X(PadPlus) X(PadMinus) X(PadStar) \
    X(PadSlash) X(PadEnter) X(PadEquals) X(PadClear) X(F1) X(F2) X(F3) X(F4) X(F5) X(F6) \
    X(F7) X(F8) X(F9) X(F10) X(F11) X(F12) X(F13) X(F14) X(F15) X(F16) \
    X(F17) X(F18) X(F19) X(F20) X(Up) X(Down) X(Left) X(Right) X(Space) X(Enter) \
    X(Tab) X(Escape) X(Backspace) X(Delete) X(Home) X(End) X(PageUp) X(PageDown) X(Minus) X(Equals) \
    X(LeftBracket) X(RightBracket) X(Backslash) X(Semicolon) X(Quote) X(Comma) X(Dot) X(Slash) X(Backtick) X(CapsLock)
enum {
    NVK_NONE = 0,
#define X(n) NVK_##n,
    NVK_LIST(X)
#undef X
    NVK_COUNT
};
#endif
