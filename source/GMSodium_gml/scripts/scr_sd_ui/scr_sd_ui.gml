// GMSodium demo: small immediate-mode UI (Draw GUI only) and the demo's shared helpers.

#macro SD_COL_PANEL    make_colour_rgb(36, 40, 50)
#macro SD_COL_BTN      make_colour_rgb(52, 58, 72)
#macro SD_COL_BTN_HOT  make_colour_rgb(70, 80, 100)
#macro SD_COL_ACCENT   make_colour_rgb(240, 190, 80)
#macro SD_COL_TEXT     make_colour_rgb(230, 232, 238)
#macro SD_COL_DIM      make_colour_rgb(140, 146, 160)
#macro SD_COL_OK       make_colour_rgb(110, 220, 120)
#macro SD_COL_BAD      make_colour_rgb(255, 100, 90)

// The Autotest build configuration (Igor -- <target> ... config Autotest) runs the self-test without an environment
// variable: the browser has none.
#macro SD_AUTOTEST_BUILD false
#macro Autotest:SD_AUTOTEST_BUILD true

// phones and tablets: no ESC key, and typing needs the on-screen keyboard
#macro SD_TOUCH  (os_type == os_android || os_type == os_ios)               // phone browsers too
#macro SD_MOBILE (SD_TOUCH && os_browser == browser_not_a_browser)

#macro SD_LOG_FILE "gmsodium_autotest_log.txt"

/// Text for the demo's built-in font, which only has ASCII glyphs: other characters are shown as \uXXXX.
function sd_display(_s)
{
    _s = string(_s);
    var _n = string_length(_s), _out = "";
    for (var _i = 1; _i <= _n; _i++)
    {
        var _c = string_char_at(_s, _i), _o = ord(_c);
        if (_o > 126 || _o < 32)
        {
            var _h = string_lower(string(ptr(_o)));
            _c = "\u" + string_copy(_h, string_length(_h) - 3, 4);
        }
        _out += _c;
    }
    return _out;
}

/// Cuts `_s` to fit `_w` pixels, with "..."
function sd_fit(_s, _w)
{
    if (string_width(_s) <= _w) return _s;
    var _n = string_length(_s);
    while (_n > 1 && string_width(string_copy(_s, 1, _n) + "...") > _w) _n--;
    return string_copy(_s, 1, _n) + "...";
}

function sd_ui_text(_x, _y, _text, _col = SD_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

/// Wrapped text; returns the y below it
function sd_ui_para(_x, _y, _text, _w, _col = SD_COL_DIM)
{
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text_ext(_x, _y, _text, 20, _w);
    return _y + string_height_ext(_text, 20, _w);
}

function sd_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(SD_COL_PANEL);
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
}

/// A button; returns true on the frame it is clicked. `_on` draws it highlighted.
function sd_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? SD_COL_ACCENT : (_hot ? SD_COL_BTN_HOT : SD_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    sd_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : SD_COL_TEXT, fa_center);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// A one-line text field fed by keyboard_string while it has the focus (click it). Returns the text.
/// `_hide` draws dots instead of the characters (passwords).
function sd_ui_field(_x, _y, _w, _label, _text, _id, _hide = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y + 22, _x + _w, _y + 54);
    if (mouse_check_button_pressed(mb_left))
    {
        if (_hot) { global.sd_focus = _id; keyboard_string = _text; global.sd_keyboard_ask = true; }
        else if (global.sd_focus == _id) global.sd_focus = "";
    }
    var _focused = global.sd_focus == _id;
    if (_focused) _text = string_copy(keyboard_string, 1, 120);
    sd_ui_text(_x, _y, _label, SD_COL_DIM);
    draw_set_colour(_focused ? SD_COL_BTN_HOT : SD_COL_BTN);
    draw_rectangle(_x, _y + 22, _x + _w, _y + 54, false);
    if (_focused) { draw_set_colour(SD_COL_ACCENT); draw_rectangle(_x, _y + 22, _x + _w, _y + 54, true); }
    var _caret = (_focused && (current_time div 500) mod 2 == 0) ? "|" : "";
    var _shown = _hide ? string_repeat("*", string_length(_text)) : sd_display(_text);
    sd_ui_text(_x + 8, _y + 28, sd_fit(_shown, _w - 20) + _caret, SD_COL_TEXT);
    return _text;
}

/// Label / value rows; returns the y after the last row. `_rows`: array of [label, value(, colour)].
function sd_ui_rows(_x, _y, _rows, _label_w = 190, _value_w = 900)
{
    for (var _i = 0; _i < array_length(_rows); _i++)
    {
        var _s = string(_rows[_i][1]);
        var _col = (array_length(_rows[_i]) > 2) ? _rows[_i][2] : SD_COL_TEXT;
        sd_ui_text(_x, _y, _rows[_i][0], SD_COL_DIM);
        sd_ui_text(_x + _label_w, _y, (_s == "") ? "-" : sd_fit(sd_display(_s), _value_w), (_s == "") ? SD_COL_DIM : _col);
        _y += 22;
    }
    return _y;
}

/// Title and help line, common to every demo page
function sd_draw_header(_title, _help)
{
    sd_ui_text(24, 14, _title, SD_COL_ACCENT);
    sd_ui_text(24, 38, _help, SD_COL_DIM);
    var _w = display_get_gui_width();
    if (SD_TOUCH)
    {
        if (sd_ui_button(_w - 24 - 200, 10, 200, 44, "Back to the menu")) sd_back_to_menu();
    }
    else sd_ui_text(_w - 24, 14, "ESC: back to the menu", SD_COL_DIM, fa_right);
}

/// Leaves a demo page
function sd_back_to_menu()
{
    global.sd_focus = "";
    room_goto(rm_sd_menu);
}

/// Sets the footer message (red when `_bad`)
function sd_say(_text, _bad = false)
{
    global.sd_last_message = _text;
    global.sd_last_bad = _bad;
}

/// "Ok" or the last error, for the footer after a call
function sd_last()
{
    return sd_error_name(sodium_last_error_code()) + ((sodium_last_error() != "") ? ": " + sodium_last_error() : "");
}

/// Hex of a whole buffer, cut after `_max` bytes
function sd_hex_short(_b, _off, _n, _max = 24)
{
    if (_n <= _max) return sodium_bin2hex(_b, _off, _n);
    return sodium_bin2hex(_b, _off, _max) + "... (" + string(_n) + " bytes)";
}
