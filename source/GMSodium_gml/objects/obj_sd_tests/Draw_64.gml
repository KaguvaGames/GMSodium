sd_draw_header("Self-test", "Known-answer vectors (RFC 8032, 7748, 4231, FIPS 180, XChaCha draft, libsodium's tests) and API checks. R: again.");
var _all = passed == array_length(results);
sd_ui_text(24, 66, string(passed) + " / " + string(array_length(results)) + " passed", _all ? SD_COL_OK : SD_COL_BAD);

// failures first, then the rest
var _list = [];
for (var _i = 0; _i < array_length(results); _i++) if (!results[_i].pass) array_push(_list, results[_i]);
for (var _i = 0; _i < array_length(results); _i++) if (results[_i].pass) array_push(_list, results[_i]);

var _col_w = 616, _per_col = 25;
for (var _i = scroll; _i < min(array_length(_list), scroll + _per_col * 2); _i++)
{
    var _k = _i - scroll;
    var _x = 24 + (_k div _per_col) * (_col_w + 16);
    var _y = 96 + (_k mod _per_col) * 22;
    var _c = _list[_i];
    sd_ui_text(_x, _y, _c.pass ? "PASS" : "FAIL", _c.pass ? SD_COL_OK : SD_COL_BAD);
    var _t = _c.name;
    if (!_c.pass) _t += "   " + _c.detail;
    sd_ui_text(_x + 56, _y, sd_fit(sd_display(_t), _col_w - 60), _c.pass ? SD_COL_TEXT : SD_COL_BAD);
}
