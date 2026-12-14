global.sd_autotest_log($"page self-test: {passed} / {array_length(results)} passed");
if (passed != array_length(results)) with (obj_sd_app) autotest_failed++;
