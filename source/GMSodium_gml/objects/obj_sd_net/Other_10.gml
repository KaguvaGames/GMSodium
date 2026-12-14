// Autotest: a packet arrives, a tampered one is rejected, a replay is rejected
var _log = global.sd_autotest_log;
tamper = false; message = "hello server ✓";
send();
var _ok1 = (last_seq == 1);
tamper = true; message = "give me gold";
send();
var _ok2 = (last_seq == 1);
tamper = false; message = "move 12 7; fire";
send();
var _ok3 = (last_seq == 3);
var _ok4 = (receive(packet) == undefined);
var _all = _ok1 && _ok2 && _ok3 && _ok4;
_log(_all ? "PASS demo net: packet delivered, tampered packet rejected, replay rejected" : $"FAIL demo net: {_ok1} {_ok2} {_ok3} {_ok4}");
if (!_all) with (obj_sd_app) autotest_failed++;
