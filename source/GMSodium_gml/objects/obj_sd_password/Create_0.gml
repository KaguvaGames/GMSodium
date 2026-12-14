/// Password hashing with Argon2id. The hash string holds the algorithm, limits and a random salt: store it as is.
/// Hashing takes a large amount of memory and time on purpose; the _async functions run it on a worker thread and
/// call back on the next step, so the game keeps drawing. (HTML5: libsodium.js has no threads, so the work runs at
/// the call and the callback still comes on a later step.)
///
/// Accounts: hash and check passwords on your SERVER. In the game, use this for a local lock (a parental PIN, a
/// shared device) or sodium_pwhash to turn a passphrase into an encryption key.

password = "correct horse battery staple";
attempt = "correct horse battery staple";
strong = false;          // Interactive (64 MiB, 2 passes) or Moderate (256 MiB, 3 passes)
hash = "";
hash_ms = 0;
busy = 0;
verdict = "";
verdict_ok = true;
started = 0;

ops = function() { return strong ? SodiumPwhashLimit.OpsModerate : SodiumPwhashLimit.OpsInteractive; };
mem = function() { return strong ? SodiumPwhashLimit.MemModerate : SodiumPwhashLimit.MemInteractive; };

do_hash = function()
{
    started = get_timer();
    busy++;
    var _self = self;
    var _r = sodium_pwhash_str_async(password, ops(), mem(), method(_self, function(_res)
    {
        busy--;
        hash_ms = (get_timer() - started) / 1000;
        if (_res.success) { hash = _res.hash; sd_say($"hashed in {round(hash_ms)} ms (request {_res.request})"); }
        else sd_say("pwhash_str_async failed: " + sd_error_name(_res.error) + " " + _res.message, true);
        if (global.sd_autotest) global.sd_autotest_log((_res.success ? "PASS" : "FAIL") + $" demo password: hash in {round(hash_ms)} ms");
    }));
    if (_r < 0) { busy--; sd_say("pwhash_str_async: " + sd_error_name(_r), true); }
};

do_verify = function()
{
    if (hash == "") { verdict = "Make a hash first."; verdict_ok = false; return; }
    busy++;
    sodium_pwhash_str_verify_async(hash, attempt, method(self, function(_res)
    {
        busy--;
        if (!_res.success) { verdict = "error: " + sd_error_name(_res.error) + " " + _res.message; verdict_ok = false; }
        else { verdict = _res.valid ? "Right password." : "Wrong password."; verdict_ok = _res.valid; }
        if (global.sd_autotest) global.sd_autotest_log($"INFO demo password: verify '{attempt}' -> {verdict}");
    }));
};
