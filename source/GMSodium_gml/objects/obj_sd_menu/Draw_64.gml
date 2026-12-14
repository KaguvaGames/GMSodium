var _w = display_get_gui_width();
var _ready = global.sd_ok && sodium_is_ready();
sd_ui_text(_w / 2, 60, "GMSodium", SD_COL_ACCENT, fa_center);
sd_ui_text(_w / 2, 88, _ready ? sodium_get_version() : (global.sd_ok ? "loading libsodium..." : "GMSodium is not running: see the message below"), SD_COL_DIM, fa_center);
sd_ui_text(_w / 2, 112, "Modern cryptography for GameMaker: hashing, encryption, signatures, key exchange, password hashing.", SD_COL_TEXT, fa_center);

var _y = 170;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (sd_ui_button(_w / 2 - 400, _y, 280, 52, string(_i + 1) + ".  " + _p[0]) && _ready) room_goto(_p[1]);
    draw_set_colour(SD_COL_DIM);
    draw_text_ext(_w / 2 - 100, _y + 4, _p[2], 20, 600);
    _y += 72;
}
sd_ui_text(_w / 2, _y + 16, "Never ship a secret key inside your game: anything the game holds, players can read. See the README.", SD_COL_ACCENT, fa_center);
sd_ui_text(_w / 2, _y + 40, "libsodium (c) Frank Denis, ISC licence. libsodium.js (HTML5) (c) Ahmad Ben Mrad, Frank Denis, Ryan Lester, ISC licence.", SD_COL_DIM, fa_center);
