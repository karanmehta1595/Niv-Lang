/* nvmac_none.c - systems that have no window layer yet (everything but the Mac): the Mac mel (B14) has nothing to show.  NV_WIN_DUMP=1 runs never reach these. */
#include <stdio.h>
#include <string.h>
#include "nvmac.h"
void nvm_backend_sync(void) {}
int  nvm_backend_open_panel(const char *title, const char *types, int mode, char *out, size_t cap) { (void)title; (void)types; (void)mode; if (cap) out[0] = 0; return 0; }
int  nvm_backend_save_panel(const char *title, const char *name, const char *types, char *out, size_t cap) { (void)title; (void)name; (void)types; if (cap) out[0] = 0; return 0; }
void nvm_backend_note_recent(const char *path) { (void)path; }
int  nvm_backend_alert(const char *title, const char *msg, const char *buttons, int style) { (void)title; (void)msg; (void)buttons; (void)style; return -1; }
