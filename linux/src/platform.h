#pragma once

#include <gtk/gtk.h>

gboolean abovo_register_font(void);
gboolean abovo_is_x11(GdkDisplay *display);
gboolean abovo_x11_position(GtkWindow *window, int *x, int *y);
void abovo_x11_move(GtkWindow *window, int x, int y);
