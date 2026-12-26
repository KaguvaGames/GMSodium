// a new page starts with an empty footer
if (room != last_room) { last_room = room; global.sd_last_message = ""; }

if (SD_MOBILE)
{
    // the pages are 720 high: use the screen's own width, so they aren't stretched
    var _gw = max(1280, round(720 * display_get_width() / max(1, display_get_height())));
    if (_gw != gui_width) { gui_width = _gw; display_set_gui_size(_gw, 720); }

    // Android's Back button is vk_backspace (while typing, that key belongs to the text field)
    if (global.sd_focus == "" && !keyboard_open && room != rm_sd_menu && keyboard_check_pressed(vk_backspace)) sd_back_to_menu();

    if (global.sd_keyboard_ask)
    {
        keyboard_virtual_show(kbv_type_default, kbv_returnkey_done, kbv_autocapitalize_none, false);
        keyboard_open = true;
    }
    else if (keyboard_open && global.sd_focus == "") { keyboard_virtual_hide(); keyboard_open = false; }
    global.sd_keyboard_ask = false;
}

if (keyboard_check_pressed(vk_escape))
{
    if (room != rm_sd_menu) sd_back_to_menu();
    else if (os_browser == browser_not_a_browser) game_end();
}

if (!autotest) exit;
autotest_timer++;
switch (autotest_state)
{
    case 0: // HTML5: libsodium.js loads asynchronously (native platforms are ready at once)
        if (sodium_is_ready())
        {
            global.sd_autotest_log("ready after " + string(autotest_timer) + " frames: " + sodium_get_version());
            var _t0 = get_timer();
            var _res = sd_run_checks();
            var _ms = (get_timer() - _t0) / 1000;
            var _bad = log_results(_res);
            autotest_failed += _bad;
            global.sd_autotest_log($"checks: {array_length(_res) - _bad} passed, {_bad} failed, {array_length(_res)} total ({round(_ms)} ms)");
            // speed test: GMSODIUM_BENCH=1 or -bench (scr_sd_bench)
            var _bench = environment_get_variable("GMSODIUM_BENCH") != "";
            for (var _pi = 0; _pi < parameter_count(); _pi++) if (parameter_string(_pi) == "-bench") _bench = true;
            if (_bench)
            {
                var _bl = sd_bench();
                for (var _bi = 0; _bi < array_length(_bl); _bi++) global.sd_autotest_log(_bl[_bi]);
            }
            sd_start_async_checks();
            autotest_state = 1;
            autotest_timer = 0;
        }
        else if (autotest_timer > 60 * 30)
        {
            global.sd_autotest_log("FAIL sodium_is_ready() still false after 30 s: " + sodium_last_error());
            autotest_failed++;
            autotest_state = 3;
        }
        break;

    case 1: // the callbacks of the async checks
        var _n = array_length(global.sd_async_results);
        if (_n > autotest_logged) { autotest_failed += log_results(global.sd_async_results, autotest_logged); autotest_logged = _n; }
        if (_n >= global.sd_async_expected || autotest_timer > 60 * 60)
        {
            if (_n < global.sd_async_expected)
            {
                global.sd_autotest_log($"FAIL async checks: only {_n} of {global.sd_async_expected} callbacks arrived in 60 s");
                autotest_failed++;
            }
            else global.sd_autotest_log($"async checks: {_n} callbacks after {autotest_timer} frames");
            autotest_state = 2;
            autotest_timer = 0;
        }
        break;

    case 2: // every page: run its demo (user event 0), wait, screenshot
        if (autotest_index >= 0 && autotest_timer == 20) with (all) if (object_index != obj_sd_app) event_user(0);
        if (autotest_index < 0 || autotest_timer >= 150)
        {
            if (autotest_index >= 0)
            {
                var _name = room_get_name(room);
                if (os_browser == browser_not_a_browser) screen_save(game_save_id + "gmsodium_autotest_" + _name + ".png");
                global.sd_autotest_log($"page {_name}: handles={sodium_handle_count()} footer='{global.sd_last_message}'");
            }
            autotest_index++;
            autotest_timer = 0;
            if (autotest_index < array_length(autotest_rooms)) room_goto(autotest_rooms[autotest_index]);
            else autotest_state = 3;
        }
        break;

    case 3:
        global.sd_autotest_log(autotest_failed == 0 ? "done RESULT=PASS" : $"done RESULT=FAIL ({autotest_failed} failed)");
        autotest = false;
        if (os_browser == browser_not_a_browser) game_end();
        break;
}
