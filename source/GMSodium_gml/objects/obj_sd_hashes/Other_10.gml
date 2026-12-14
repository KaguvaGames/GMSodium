// Autotest: the page's values for the default text (also checked against other tools in the self-test)
var _ok = sodium_sha256_string(text) == "d7a8fbb307d7809469ca9abcb0082e4f8d5651e46d3cdb762d02d0bf37c9e592";
global.sd_autotest_log(_ok ? "PASS demo hashes: SHA-256 of the fox sentence" : "FAIL demo hashes: " + sodium_sha256_string(text));
if (!_ok) with (obj_sd_app) autotest_failed++;
