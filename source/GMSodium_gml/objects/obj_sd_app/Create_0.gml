/// GMSodium demo app: shared state, footer, autotest. Persistent: lives across every demo room.

global.sd_last_message = "";
global.sd_last_bad = false;
global.sd_focus = "";        // which text field has the keyboard
global.sd_keyboard_ask = false; // a text field was tapped: open the on-screen keyboard (phones)
keyboard_open = false;
gui_width = 0;
global.sd_ok = extension_exists("GMSodium");
global.sd_async_results = [];
global.sd_async_expected = 0;
window_set_caption("GMSodium demo");
if (!global.sd_ok) sd_say("GMSodium is not available on this platform", true);

// Unattended run (CI / test machines): GMSODIUM_AUTOTEST=1, the command-line argument -autotest, or a build with the
// Autotest configuration (the browser has no environment). It runs the self-test, waits for the async checks, runs
// the demo of every page, saves a screenshot of each to the save folder, writes gmsodium_autotest_log.txt there
// (and "GMSD: " lines to the debug output / browser console) and quits.
autotest = SD_AUTOTEST_BUILD || environment_get_variable("GMSODIUM_AUTOTEST") != "";
for (var _i = 0; _i < parameter_count(); _i++) if (parameter_string(_i) == "-autotest") autotest = true;
autotest_rooms = [rm_sd_save, rm_sd_net, rm_sd_password, rm_sd_hashes, rm_sd_tests];
autotest_state = 0;          // 0 wait for ready, 1 async checks, 2 pages
autotest_index = -1;
autotest_timer = 0;
autotest_failed = 0;
autotest_logged = 0;
last_room = room;

/// One line to <save folder>/gmsodium_autotest_log.txt and to the debug output ("GMSD: ...")
global.sd_autotest_log = function(_line)
{
    show_debug_message("GMSD: " + _line);
    var _f = file_text_open_append(game_save_id + SD_LOG_FILE);
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};
global.sd_autotest = autotest;
if (autotest)
{
    if (file_exists(game_save_id + SD_LOG_FILE)) file_delete(game_save_id + SD_LOG_FILE);
    global.sd_autotest_log($"start os_type={os_type} browser={os_browser} ok={global.sd_ok} ready={global.sd_ok ? sodium_is_ready() : false}");
    if (!global.sd_ok) { autotest_failed++; autotest_state = 3; }
}

/// Logs a list of {name, pass, detail}; returns the number that failed
log_results = function(_res, _from = 0)
{
    var _bad = 0;
    for (var _i = _from; _i < array_length(_res); _i++)
    {
        var _c = _res[_i];
        if (!_c.pass) _bad++;
        global.sd_autotest_log((_c.pass ? "PASS " : "FAIL ") + _c.name + (_c.pass ? "" : "  (" + _c.detail + ")"));
    }
    return _bad;
};
