// Autotest follow-up: once the hash has arrived, verify the right and then a wrong password
if (!variable_instance_exists(id, "autotest_phase")) exit;
if (autotest_phase == 1 && busy == 0 && hash != "") { attempt = password; do_verify(); autotest_phase = 2; }
else if (autotest_phase == 2 && busy == 0)
{
    var _ok = verdict_ok;
    attempt = "wrong horse"; do_verify(); autotest_phase = 3;
    global.sd_autotest_log(_ok ? "PASS demo password: right password accepted" : "FAIL demo password: right password: " + verdict);
    if (!_ok) with (obj_sd_app) autotest_failed++;
}
else if (autotest_phase == 3 && busy == 0)
{
    global.sd_autotest_log(!verdict_ok ? "PASS demo password: wrong password refused" : "FAIL demo password: wrong password accepted");
    if (verdict_ok) with (obj_sd_app) autotest_failed++;
    autotest_phase = 4;
}
