/* nvinput.h - keys and mouse of a window (B16): Key(..).pressed / .released / .held  and the events of every widget (.clicked .right_clicked .middle_clicked
   .double_clicked .pressed .released .dragged .hovered).  Plain C, the same on every machine.  The Mac part (nvinput_mac.m) only turns NSEvent into the calls below;
   a test run (NV_WIN_DUMP) tells the same calls through NV_WIN_KEYS / NV_WIN_MOUSE (frame 2; NV_WIN_KEYS3 / NV_WIN_MOUSE3 at frame 3 ..).
   Keys: nvkeys.h (one enum, physical keys).  A key event is first offered to the focused TextBox (nvtext.c); what the box does not take is what Key(..) hears.      */
#ifndef NVINPUT_H
#define NVINPUT_H
#include <stdio.h>
#include "nvkeys.h"

extern const char *nvi_key_names[];                 /* [code] = name, [0] = "" */
int  nvi_key_code(const char *name);                /* name -> code (exact, then any case), 0 = unknown */
int  nvi_mod_code(const char *name);                /* "Cmd" "Shift" "Alt" "Ctrl" (also Command Option Control, any case) -> NVK_*, 0 = not a modifier */

/* ---- the Mac part and the test script call these (window coordinates in points, y down) ---- */
int  nvi_route_key(int code, int down, int repeat, int mods, const char *chars);   /* one key event; returns 1 when a TextBox / Tab focus took it (the window then must not pass it on) */
void nvi_route_text(const char *utf8);              /* typed letters without a key (paste, IME): the focused TextBox takes them, else they are the typed text of the frame */
void nvi_mods_event(int mods);                      /* a modifier key changed (flagsChanged) */
int  nvi_mouse_event(int kind, int button, double x, double y, int clicks);   /* kind 0 move, 1 down, 2 up, 3 drag; button 0 left, 1 right, 2 middle.  Returns 1 = the press belongs to a widget (do not start a window drag) */
void nvi_scroll_event(double dx, double dy);

/* ---- the frame (nvbtn.c nvb_begin_frame) ---- */
void nvi_begin_frame(int frame);                    /* what came since the last frame is now "this frame"; in a test run NV_WIN_KEYS / NV_WIN_MOUSE of this frame are applied first */
void nvi_clear_flags(void);                         /* the one-frame flags of the widgets and the panels (before the events of the next frame arrive) */
void nvi_dump(FILE *o);                             /* keys / mouse of this frame, panel events (only what happened) */

/* ---- the calls of libs/ui/keyboard.niv and mouse.niv ---- */
long nv_key_event(long mods, long k1, long k2, long k3, long ev);   /* ev 0 pressed, 1 released, 2 held, 3 repeated (pressed or auto repeat) */
long nv_key_down(long code);                        /* the key is down now */
long nv_key_mods(long unused);                             /* modifiers down now (NVK_* bits) */
const char *nv_key_typed(long unused);                     /* letters typed in this frame that no TextBox took (text, not keys: %, Hindi ..) */
long nv_mouse_pos(long axis);                       /* x100 of the pointer x (0) / y (1) */
long nv_mouse_delta(long axis);                     /* x100 of how far the pointer was dragged in this frame (x 0, y 1) */
long nv_mouse_scroll(long axis);                    /* x100 of the wheel of this frame (x 0, y 1) */
long nv_mouse_down(long button);                    /* the button is down now */
long nv_btn_event(long id, long which);             /* which: 0 clicked 1 right 2 middle 3 double 4 pressed 5 released 6 dragged 7 hovered */
long nv_pnl_event(long which);                      /* the same for the panel whose show { } is running */
int nvi_down_widget(void);

#endif
