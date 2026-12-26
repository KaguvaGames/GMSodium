/// GMSodium speed test: a few jobs a game does, timed with get_timer.
/// Run it with GMSODIUM_BENCH=1 (or the command-line argument -bench) next to the autotest: the lines go to the autotest
/// log as "BENCH ...". Each case runs once to warm up, then 7 rounds; the result is the median round, per job.
/// Keys are made fresh at run time (never stored). GameMaker has no built-in encryption or signing, so only hashing has a
/// GameMaker column (buffer_sha1 / buffer_md5: both broken for security, fine for checksums).

/// Median time of one job in microseconds: _rounds rounds of _reps calls of _fn
function sd_bench_time(_fn, _reps, _rounds = 7)
{
    _fn();   // warm up
    var _t = array_create(_rounds, 0);
    for (var _r = 0; _r < _rounds; _r++)
    {
        var _t0 = get_timer();
        for (var _i = 0; _i < _reps; _i++) _fn();
        _t[_r] = (get_timer() - _t0) / _reps;
    }
    array_sort(_t, true);
    return _t[_rounds div 2];
}

/// "1.23 ms" / "45 us"
function sd_bench_fmt(_us)
{
    if (_us >= 1000) return string_format(_us / 1000, 0, 2) + " ms";
    return string_format(_us, 0, 1) + " us";
}

/// Runs every case and returns the lines to log
function sd_bench()
{
    var _st = {
        mb: buffer_create(1048576, buffer_fixed, 1),
        mb_c: buffer_create(1048576 + 16, buffer_fixed, 1),
        mb_p: buffer_create(1048576, buffer_fixed, 1),
        pk: buffer_create(100, buffer_fixed, 1),
        pk_c: buffer_create(100 + 16, buffer_fixed, 1),
        pk_p: buffer_create(100, buffer_fixed, 1),
        msg: buffer_create(1024, buffer_fixed, 1),
        key: buffer_create(32, buffer_fixed, 1),
        akey: buffer_create(32, buffer_fixed, 1),
        nonce: buffer_create(24, buffer_fixed, 1),
        hash: buffer_create(64, buffer_fixed, 1),
        spk: buffer_create(32, buffer_fixed, 1),
        ssk: buffer_create(64, buffer_fixed, 1),
        sig: buffer_create(64, buffer_fixed, 1),
        salt: buffer_create(16, buffer_fixed, 1),
        dk: buffer_create(32, buffer_fixed, 1),
        ok: true,
    };
    sodium_randombytes_buf(_st.mb, 0, 1048576);
    sodium_randombytes_buf(_st.pk, 0, 100);
    sodium_randombytes_buf(_st.msg, 0, 1024);
    sodium_randombytes_buf(_st.nonce, 0, 24);
    sodium_randombytes_buf(_st.salt, 0, 16);
    sodium_secretbox_keygen(_st.key, 0);
    sodium_aead_keygen(_st.akey, 0);
    sodium_sign_keypair(_st.spk, 0, _st.ssk, 0);

    var _lines = [];
    var _add = function(_lines, _name, _us) { array_push(_lines, $"BENCH {_name}: {sd_bench_fmt(_us)}"); };

    // 1. a 1 MB save: encrypt then decrypt (XSalsa20-Poly1305)
    _add(_lines, "save 1 MB encrypt+decrypt (secretbox)", sd_bench_time(method(_st, function() {
        sodium_secretbox_easy(mb, 0, 1048576, nonce, 0, key, 0, mb_c, 0);
        if (sodium_secretbox_open_easy(mb_c, 0, 1048576 + 16, nonce, 0, key, 0, mb_p, 0) < 0) ok = false;
    }), 3));
    // 2. hashing 1 MB
    _add(_lines, "hash 1 MB BLAKE2b-256 (generichash)", sd_bench_time(method(_st, function() { sodium_generichash(mb, 0, 1048576, hash, 0, 32); }), 3));
    _add(_lines, "hash 1 MB SHA-256", sd_bench_time(method(_st, function() { sodium_sha256(mb, 0, 1048576, hash, 0); }), 3));
    _add(_lines, "hash 1 MB GameMaker buffer_sha1", sd_bench_time(method(_st, function() { buffer_sha1(mb, 0, 1048576); }), 3));
    _add(_lines, "hash 1 MB GameMaker buffer_md5", sd_bench_time(method(_st, function() { buffer_md5(mb, 0, 1048576); }), 3));
    // 3. sign and check a 1 KB message (Ed25519)
    _add(_lines, "sign 1 KB (Ed25519)", sd_bench_time(method(_st, function() { sodium_sign_detached(msg, 0, 1024, ssk, 0, sig, 0); }), 100));
    _add(_lines, "verify 1 KB (Ed25519)", sd_bench_time(method(_st, function() {
        if (!sodium_sign_verify_detached(sig, 0, msg, 0, 1024, spk, 0)) ok = false;
    }), 100));
    // 4. a 100-byte network packet: encrypt then decrypt (XChaCha20-Poly1305)
    _add(_lines, "packet 100 B encrypt+decrypt (aead)", sd_bench_time(method(_st, function() {
        sodium_aead_encrypt(pk, 0, 100, pk, 0, 0, nonce, 0, akey, 0, pk_c, 0);
        if (sodium_aead_decrypt(pk_c, 0, 116, pk, 0, 0, nonce, 0, akey, 0, pk_p, 0) < 0) ok = false;
    }), 1000));
    // 5. a password (Argon2id, Interactive limits: slow on purpose)
    _add(_lines, "password Argon2id interactive (pwhash)", sd_bench_time(method(_st, function() {
        sodium_pwhash(dk, 0, 32, "correct horse battery staple", salt, 0, SodiumPwhashLimit.OpsInteractive, SodiumPwhashLimit.MemInteractive, SodiumPwhashAlg.Argon2id13);
    }), 1, 5));
    // the outputs really decrypt / verify
    if (!sodium_memcmp(_st.mb, 0, _st.mb_p, 0, 1048576) || !sodium_memcmp(_st.pk, 0, _st.pk_p, 0, 100)) _st.ok = false;
    array_push(_lines, "BENCH outputs checked: " + (_st.ok ? "ok" : "WRONG"));
    var _names = variable_struct_get_names(_st);
    for (var _i = 0; _i < array_length(_names); _i++) { var _b = _st[$ _names[_i]]; if (_names[_i] != "ok") buffer_delete(_b); }
    return _lines;
}
