// Footer: version, open handles, the last message
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
if (global.sd_ok) sd_ui_text(12, _h - 25, (sodium_is_ready() ? sodium_get_version() : "loading libsodium...") + "  |  handles: " + string(sodium_handle_count()), SD_COL_DIM);
if (global.sd_last_message != "") sd_ui_text(_w - 12, _h - 25, sd_fit(sd_display(global.sd_last_message), _w - 520), global.sd_last_bad ? SD_COL_BAD : SD_COL_OK, fa_right);
