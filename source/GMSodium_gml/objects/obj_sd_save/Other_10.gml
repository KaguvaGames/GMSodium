// Autotest: save, load, cheat, load (must be rejected), with and without encryption
var _log = global.sd_autotest_log;
for (var _e = 0; _e < 2; _e++)
{
    encrypt = (_e == 1);
    gold = "120";
    save_game();
    var _a = load_game();
    cheat();
    var _b = load_game();
    _log((_a && !_b) ? $"PASS demo save (encrypt={encrypt}): genuine save loads, edited save rejected" : $"FAIL demo save (encrypt={encrypt}): load={_a} after cheat={_b} ({status})");
    if (!(_a && !_b)) with (obj_sd_app) autotest_failed++;
}
save_game();
