// GMSodium demo: the self-test. sd_run_checks() runs every known-answer vector (scr_sd_vectors) and the API checks,
// and returns an array of {name, pass, detail}. The async checks (password hashing on worker threads) are started by
// sd_start_async_checks() and land in global.sd_async_results.

/// A new buffer holding the bytes of a hex string
function sd_hb(_hex)
{
    var _b = sodium_buffer_create(string_length(_hex) div 2);
    if (string_length(_hex) > 0) sodium_hex2bin(_hex, _b, 0);
    return _b;
}

/// Hex of `_n` bytes of a buffer at `_off`
function sd_bh(_b, _off, _n)
{
    return sodium_bin2hex(_b, _off, _n);
}

/// SodiumError value -> its name
function sd_error_name(_code)
{
    switch (_code)
    {
        case SodiumError.Ok: return "Ok";
        case SodiumError.InvalidArgument: return "InvalidArgument";
        case SodiumError.BufferTooSmall: return "BufferTooSmall";
        case SodiumError.VerifyFailed: return "VerifyFailed";
        case SodiumError.InvalidHandle: return "InvalidHandle";
        case SodiumError.NotReady: return "NotReady";
        case SodiumError.OutOfMemory: return "OutOfMemory";
        case SodiumError.InvalidEncoding: return "InvalidEncoding";
        case SodiumError.Failed: return "Failed";
        case SodiumError.Busy: return "Busy";
    }
    return string(_code);
}

/// GMSODIUM_TRACE=1: writes each check's name to gmsodium_trace.txt in the save folder before it runs (finds a crash)
function sd_trace(_name)
{
    static _on = environment_get_variable("GMSODIUM_TRACE") != "";
    if (!_on) return;
    var _f = file_text_open_append(game_save_id + "gmsodium_trace.txt");
    file_text_write_string(_f, _name);
    file_text_writeln(_f);
    file_text_close(_f);
}

function sd_run_checks()
{
    var _res = [];
    var _check = method({ res: _res }, function(_name, _pass, _detail = "")
    {
        sd_trace("done: " + _name);
        array_push(res, { name: _name, pass: _pass, detail: _pass ? "" : string(_detail) });
    });
    var _eq = method({ check: _check }, function(_name, _got, _want)
    {
        check(_name, _got == _want, $"got {_got}, want {_want}");
    });

    // ------------------------------------------------------------------------------------------------------------
    // Known-answer vectors (same expected bytes on every platform)
    // ------------------------------------------------------------------------------------------------------------
    var _vs = sd_vectors();
    for (var _i = 0; _i < array_length(_vs); _i++)
    {
        var _v = _vs[_i];
        var _n = "KAT " + _v.name;
        sd_trace(_n);
        switch (_v.kind)
        {
            case "generichash":
            {
                var _m = sd_hb(_v.msg), _o = sodium_buffer_create(_v.len), _r;
                if (_v.key == "") _r = sodium_generichash(_m, 0, buffer_get_size(_m) * (_v.msg != ""), _o, 0, _v.len);
                else { var _k = sd_hb(_v.key); _r = sodium_generichash_keyed(_m, 0, buffer_get_size(_m) * (_v.msg != ""), _k, 0, buffer_get_size(_k), _o, 0, _v.len); buffer_delete(_k); }
                _check(_n, _r == _v.len && sd_bh(_o, 0, _v.len) == _v.expect, $"r={_r} {sd_bh(_o, 0, _v.len)}");
                buffer_delete(_m); buffer_delete(_o);
                break;
            }
            case "sha256":
            case "sha512":
            {
                var _m = sd_hb(_v.msg), _len = (_v.kind == "sha256") ? 32 : 64, _o = sodium_buffer_create(_len);
                var _sz = (_v.msg == "") ? 0 : buffer_get_size(_m);
                var _r = (_v.kind == "sha256") ? sodium_sha256(_m, 0, _sz, _o, 0) : sodium_sha512(_m, 0, _sz, _o, 0);
                _check(_n, _r == _len && sd_bh(_o, 0, _len) == _v.expect, sd_bh(_o, 0, _len));
                buffer_delete(_m); buffer_delete(_o);
                break;
            }
            case "hmac256":
            case "hmac512":
            {
                var _m = sd_hb(_v.msg), _k = sd_hb(_v.key), _len = (_v.kind == "hmac256") ? 32 : 64, _o = sodium_buffer_create(_len);
                var _r = (_v.kind == "hmac256") ? sodium_hmac_sha256(_m, 0, buffer_get_size(_m), _k, 0, buffer_get_size(_k), _o, 0)
                                                : sodium_hmac_sha512(_m, 0, buffer_get_size(_m), _k, 0, buffer_get_size(_k), _o, 0);
                var _ok = (_r == _len && sd_bh(_o, 0, _len) == _v.expect);
                var _vf = (_v.kind == "hmac256") ? sodium_hmac_sha256_verify(_o, 0, _m, 0, buffer_get_size(_m), _k, 0, buffer_get_size(_k))
                                                 : sodium_hmac_sha512_verify(_o, 0, _m, 0, buffer_get_size(_m), _k, 0, buffer_get_size(_k));
                _check(_n, _ok && _vf, $"r={_r} verify={_vf} {sd_bh(_o, 0, _len)}");
                buffer_delete(_m); buffer_delete(_k); buffer_delete(_o);
                break;
            }
            case "auth":
            {
                var _m = sd_hb(_v.msg), _k = sd_hb(_v.key), _o = sodium_buffer_create(32);
                var _r = sodium_auth(_m, 0, buffer_get_size(_m), _k, 0, _o, 0);
                _check(_n, _r == 32 && sd_bh(_o, 0, 32) == _v.expect && sodium_auth_verify(_o, 0, _m, 0, buffer_get_size(_m), _k, 0), sd_bh(_o, 0, 32));
                buffer_delete(_m); buffer_delete(_k); buffer_delete(_o);
                break;
            }
            case "shorthash":
            {
                var _m = sd_hb(_v.msg), _k = sd_hb(_v.key), _o = sodium_buffer_create(8);
                var _r = sodium_shorthash(_m, 0, (_v.msg == "") ? 0 : buffer_get_size(_m), _k, 0, _o, 0);
                _check(_n, _r == 8 && sd_bh(_o, 0, 8) == _v.expect, sd_bh(_o, 0, 8));
                buffer_delete(_m); buffer_delete(_k); buffer_delete(_o);
                break;
            }
            case "kdf":
            {
                var _k = sd_hb(_v.key), _o = sodium_buffer_create(_v.len);
                var _r = sodium_kdf_derive_from_key(_o, 0, _v.len, _v.id, _v.ctx, _k, 0);
                _check(_n, _r == _v.len && sd_bh(_o, 0, _v.len) == _v.expect, $"r={_r} {sd_bh(_o, 0, _v.len)}");
                buffer_delete(_k); buffer_delete(_o);
                break;
            }
            case "sign":
            {
                var _seed = sd_hb(_v.seed), _m = sd_hb(_v.msg), _pk = sodium_buffer_create(32), _sk = sodium_buffer_create(64), _sig = sodium_buffer_create(64);
                var _ml = (_v.msg == "") ? 0 : buffer_get_size(_m);
                sodium_sign_seed_keypair(_pk, 0, _sk, 0, _seed, 0);
                var _r = sodium_sign_detached(_m, 0, _ml, _sk, 0, _sig, 0);
                var _vf = sodium_sign_verify_detached(_sig, 0, _m, 0, _ml, _pk, 0);
                var _sm = sodium_buffer_create(64 + _ml), _rs = sodium_sign(_m, 0, _ml, _sk, 0, _sm, 0);
                var _back = sodium_buffer_create(_ml), _ro = sodium_sign_open(_sm, 0, 64 + _ml, _pk, 0, _back, 0);
                _check(_n, sd_bh(_pk, 0, 32) == _v.pk && _r == 64 && sd_bh(_sig, 0, 64) == _v.sig && _vf && _rs == 64 + _ml
                           && sd_bh(_sm, 0, 64) == _v.sig && _ro == _ml && sd_bh(_back, 0, _ml) == _v.msg,
                       $"pk={sd_bh(_pk, 0, 32)} sig={sd_bh(_sig, 0, 64)} verify={_vf} open={_ro}");
                buffer_delete(_seed); buffer_delete(_m); buffer_delete(_pk); buffer_delete(_sk); buffer_delete(_sig); buffer_delete(_sm); buffer_delete(_back);
                break;
            }
            case "signph":
            {
                var _seed = sd_hb(_v.seed), _m1 = sd_hb(_v.msg1), _m2 = sd_hb(_v.msg2);
                var _pk = sodium_buffer_create(32), _sk = sodium_buffer_create(64), _sig = sodium_buffer_create(64);
                sodium_sign_seed_keypair(_pk, 0, _sk, 0, _seed, 0);
                var _h = sodium_sign_init();
                sodium_hash_update(_h, _m1, 0, buffer_get_size(_m1));
                sodium_hash_update(_h, _m2, 0, buffer_get_size(_m2));
                var _r = sodium_sign_final_create(_h, _sk, 0, _sig, 0);
                var _h2 = sodium_sign_init();
                sodium_hash_update(_h2, _m1, 0, buffer_get_size(_m1));
                sodium_hash_update(_h2, _m2, 0, buffer_get_size(_m2));
                var _vf = sodium_sign_final_verify(_h2, _sig, 0, _pk, 0);
                _check(_n, _r == 64 && sd_bh(_sig, 0, 64) == _v.sig && _vf && !sodium_is_valid(_h) && !sodium_is_valid(_h2), $"r={_r} verify={_vf} {sd_bh(_sig, 0, 64)}");
                buffer_delete(_seed); buffer_delete(_m1); buffer_delete(_m2); buffer_delete(_pk); buffer_delete(_sk); buffer_delete(_sig);
                break;
            }
            case "x25519":
            {
                var _sk = sd_hb(_v.sk), _pk = sodium_buffer_create(32);
                var _r = sodium_box_public_from_secret(_sk, 0, _pk, 0);
                _check(_n, _r == 32 && sd_bh(_pk, 0, 32) == _v.pk, sd_bh(_pk, 0, 32));
                buffer_delete(_sk); buffer_delete(_pk);
                break;
            }
            case "box_seed":
            {
                var _seed = sd_hb(_v.seed), _pk = sodium_buffer_create(32), _sk = sodium_buffer_create(32);
                var _r = sodium_box_seed_keypair(_pk, 0, _sk, 0, _seed, 0);
                _check(_n, _r == 0 && sd_bh(_pk, 0, 32) == _v.pk && sd_bh(_sk, 0, 32) == _v.sk, sd_bh(_pk, 0, 32));
                buffer_delete(_seed); buffer_delete(_pk); buffer_delete(_sk);
                break;
            }
            case "secretbox":
            {
                var _k = sd_hb(_v.key), _nn = sd_hb(_v.nonce), _m = sd_hb(_v.msg), _ml = buffer_get_size(_m);
                var _c = sodium_buffer_create(_ml + 16), _back = sodium_buffer_create(_ml);
                var _r = sodium_secretbox_easy(_m, 0, _ml, _nn, 0, _k, 0, _c, 0);
                var _ro = sodium_secretbox_open_easy(_c, 0, _ml + 16, _nn, 0, _k, 0, _back, 0);
                _check(_n, _r == _ml + 16 && sd_bh(_c, 0, _ml + 16) == _v.expect && _ro == _ml && sd_bh(_back, 0, _ml) == _v.msg, $"r={_r} open={_ro}");
                buffer_delete(_k); buffer_delete(_nn); buffer_delete(_m); buffer_delete(_c); buffer_delete(_back);
                break;
            }
            case "box":
            {
                var _ssk = sd_hb(_v.sender_sk), _spk = sd_hb(_v.sender_pk), _rsk = sd_hb(_v.receiver_sk), _rpk = sd_hb(_v.receiver_pk);
                var _nn = sd_hb(_v.nonce), _m = sd_hb(_v.msg), _ml = buffer_get_size(_m);
                var _c = sodium_buffer_create(_ml + 16), _back = sodium_buffer_create(_ml);
                var _r = sodium_box_easy(_m, 0, _ml, _nn, 0, _rpk, 0, _ssk, 0, _c, 0);
                var _ro = sodium_box_open_easy(_c, 0, _ml + 16, _nn, 0, _spk, 0, _rsk, 0, _back, 0);
                _check(_n, _r == _ml + 16 && sd_bh(_c, 0, _ml + 16) == _v.expect && _ro == _ml && sd_bh(_back, 0, _ml) == _v.msg, $"r={_r} open={_ro}");
                buffer_delete(_ssk); buffer_delete(_spk); buffer_delete(_rsk); buffer_delete(_rpk); buffer_delete(_nn); buffer_delete(_m); buffer_delete(_c); buffer_delete(_back);
                break;
            }
            case "aead":
            {
                var _k = sd_hb(_v.key), _nn = sd_hb(_v.nonce), _ad = sd_hb(_v.ad), _m = sd_hb(_v.msg);
                var _ml = (_v.msg == "") ? 0 : buffer_get_size(_m), _al = (_v.ad == "") ? 0 : buffer_get_size(_ad);
                var _c = sodium_buffer_create(_ml + 16), _back = sodium_buffer_create(_ml);
                var _r = sodium_aead_encrypt(_m, 0, _ml, _ad, 0, _al, _nn, 0, _k, 0, _c, 0);
                var _ro = sodium_aead_decrypt(_c, 0, _ml + 16, _ad, 0, _al, _nn, 0, _k, 0, _back, 0);
                _check(_n, _r == _ml + 16 && sd_bh(_c, 0, _ml + 16) == _v.expect && _ro == _ml && sd_bh(_back, 0, _ml) == _v.msg, $"r={_r} open={_ro} {sd_bh(_c, 0, _ml + 16)}");
                buffer_delete(_k); buffer_delete(_nn); buffer_delete(_ad); buffer_delete(_m); buffer_delete(_c); buffer_delete(_back);
                break;
            }
            case "kx":
            {
                var _cs = sd_hb(_v.client_seed), _ss = sd_hb(_v.server_seed);
                var _cpk = sodium_buffer_create(32), _csk = sodium_buffer_create(32), _spk = sodium_buffer_create(32), _ssk = sodium_buffer_create(32);
                sodium_kx_seed_keypair(_cpk, 0, _csk, 0, _cs, 0);
                sodium_kx_seed_keypair(_spk, 0, _ssk, 0, _ss, 0);
                var _crx = sodium_buffer_create(32), _ctx = sodium_buffer_create(32), _srx = sodium_buffer_create(32), _stx = sodium_buffer_create(32);
                var _r1 = sodium_kx_client_session_keys(_crx, 0, _ctx, 0, _cpk, 0, _csk, 0, _spk, 0);
                var _r2 = sodium_kx_server_session_keys(_srx, 0, _stx, 0, _spk, 0, _ssk, 0, _cpk, 0);
                _check(_n, _r1 == 0 && _r2 == 0 && sd_bh(_cpk, 0, 32) == _v.client_pk && sd_bh(_spk, 0, 32) == _v.server_pk
                           && sd_bh(_crx, 0, 32) == _v.client_rx && sd_bh(_ctx, 0, 32) == _v.client_tx
                           && sd_bh(_srx, 0, 32) == _v.client_tx && sd_bh(_stx, 0, 32) == _v.client_rx, $"r={_r1},{_r2}");
                buffer_delete(_cs); buffer_delete(_ss); buffer_delete(_cpk); buffer_delete(_csk); buffer_delete(_spk); buffer_delete(_ssk);
                buffer_delete(_crx); buffer_delete(_ctx); buffer_delete(_srx); buffer_delete(_stx);
                break;
            }
            case "random_det":
            {
                var _seed = sd_hb(_v.seed), _o = sodium_buffer_create(_v.len);
                var _r = sodium_randombytes_buf_deterministic(_o, 0, _v.len, _seed, 0);
                _check(_n, _r == _v.len && sd_bh(_o, 0, _v.len) == _v.expect, sd_bh(_o, 0, 16));
                buffer_delete(_seed); buffer_delete(_o);
                break;
            }
            case "pwhash":
            {
                var _salt = sd_hb(_v.salt), _o = sodium_buffer_create(_v.len);
                var _r = sodium_pwhash(_o, 0, _v.len, _v.password, _salt, 0, _v.ops, _v.mem, _v.alg);
                _check(_n, _r == _v.len && sd_bh(_o, 0, _v.len) == _v.expect, $"r={_r} {sodium_last_error()} {sd_bh(_o, 0, _v.len)}");
                buffer_delete(_salt); buffer_delete(_o);
                break;
            }
            case "pwhash_str":
            {
                var _good = sodium_pwhash_str_verify(_v.hash, _v.password);
                var _bad = sodium_pwhash_str_verify(_v.hash, _v.password + "!");
                _check(_n, _good && !_bad && sodium_last_error_code() == SodiumError.VerifyFailed, $"good={_good} bad={_bad}");
                break;
            }
            case "seal":
            {
                var _seed = sd_hb(_v.seed), _pk = sodium_buffer_create(32), _sk = sodium_buffer_create(32);
                sodium_box_seed_keypair(_pk, 0, _sk, 0, _seed, 0);
                var _c = sd_hb(_v.cipher), _cl = buffer_get_size(_c), _back = sodium_buffer_create(_cl - 48);
                var _r = sodium_box_seal_open(_c, 0, _cl, _pk, 0, _sk, 0, _back, 0);
                _check(_n, _r == _cl - 48 && sd_bh(_back, 0, _cl - 48) == _v.msg, $"r={_r} {sodium_last_error()}");
                buffer_delete(_seed); buffer_delete(_pk); buffer_delete(_sk); buffer_delete(_c); buffer_delete(_back);
                break;
            }
            case "secretstream":
            {
                var _k = sd_hb(_v.key), _hd = sd_hb(_v.header);
                var _h = sodium_secretstream_init_pull(_hd, 0, _k, 0);
                var _ok = _h > 0, _why = "";
                for (var _c = 0; _ok && _c < array_length(_v.chunks); _c++)
                {
                    var _cb = sd_hb(_v.chunks[_c]), _cl = buffer_get_size(_cb), _o = sodium_buffer_create(_cl - 17);
                    var _r = sodium_secretstream_pull(_h, _cb, 0, _cl, _o, 0);
                    var _tag = sodium_secretstream_last_tag(_h);
                    if (_r != _cl - 17 || sd_bh(_o, 0, _cl - 17) != _v.msgs[_c] || _tag != _v.tags[_c]) { _ok = false; _why = $"chunk {_c}: r={_r} tag={_tag} {sodium_last_error()}"; }
                    buffer_delete(_cb); buffer_delete(_o);
                }
                if (_h > 0) sodium_free(_h);
                _check(_n, _ok, _why);
                buffer_delete(_k); buffer_delete(_hd);
                break;
            }
            case "secretbox_string":
            {
                var _k = sd_hb(_v.key);
                var _t = sodium_secretbox_decrypt_string(_v.base64, _k, 0);
                _check(_n, _t == _v.text, $"got '{_t}' {sodium_last_error()}");
                buffer_delete(_k);
                break;
            }
            case "base64":
            {
                var _b = sd_hb(_v.bin), _bl = (_v.bin == "") ? 0 : buffer_get_size(_b);
                var _t = sodium_bin2base64(_b, 0, _bl, _v.variant);
                var _sz = sodium_base64_decoded_size(_v.text, _v.variant);
                var _o = sodium_buffer_create(max(1, _sz)), _r = sodium_base642bin(_v.text, _v.variant, _o, 0);
                _check(_n, _t == _v.text && _sz == _bl && _r == _bl && sd_bh(_o, 0, _bl) == _v.bin, $"text={_t} size={_sz} r={_r}");
                buffer_delete(_b); buffer_delete(_o);
                break;
            }
            default:
                _check(_n, false, "unknown vector kind " + _v.kind);
        }
    }

    // ------------------------------------------------------------------------------------------------------------
    // API behaviour
    // ------------------------------------------------------------------------------------------------------------
    var _ver = sodium_get_version();
    _check("version " + _ver, string_pos("GMSodium", _ver) == 1 && string_pos("1.0.", _ver) > 0, _ver);
    _check("is ready", sodium_is_ready());

    // random
    var _r1 = sodium_buffer_create(32), _r2 = sodium_buffer_create(32);
    sodium_randombytes_buf(_r1, 0, 32);
    sodium_randombytes_buf(_r2, 0, 32);
    _check("randombytes_buf gives new bytes each call", !sodium_memcmp(_r1, 0, _r2, 0, 32) && !sodium_is_zero(_r1, 0, 32));
    var _u = true;
    for (var _i = 0; _i < 200; _i++) { var _x = sodium_randombytes_uniform(10); if (_x < 0 || _x > 9 || _x != floor(_x)) _u = false; }
    _check("randombytes_uniform(10) stays in 0..9", _u);
    var _rr = sodium_randombytes_random();
    _check("randombytes_random is a u32", _rr >= 0 && _rr <= 4294967295 && _rr == floor(_rr), _rr);
    _eq("randombytes_uniform(0) = -1", sodium_randombytes_uniform(0), -1);
    _eq("  ... error InvalidArgument", sd_error_name(sodium_last_error_code()), "InvalidArgument");
    _eq("randombytes_buf past the end = InvalidArgument", sd_error_name(sodium_randombytes_buf(_r1, 30, 4)), "BufferTooSmall");
    _eq("randombytes_buf negative offset = InvalidArgument", sd_error_name(sodium_randombytes_buf(_r1, -1, 4)), "InvalidArgument");
    buffer_delete(_r1); buffer_delete(_r2);

    // hex / base64
    var _hx = sodium_buffer_create(4);
    _eq("hex2bin DEADbeef", sodium_hex2bin("DEADbeef", _hx, 0), 4);
    _eq("bin2hex lower case", sodium_bin2hex(_hx, 0, 4), "deadbeef");
    _eq("hex2bin odd length", sd_error_name(sodium_hex2bin("abc", _hx, 0)), "InvalidEncoding");
    _eq("hex2bin not hex", sd_error_name(sodium_hex2bin("zz", _hx, 0)), "InvalidEncoding");
    _eq("hex2bin too long for the buffer", sd_error_name(sodium_hex2bin("0011223344", _hx, 0)), "BufferTooSmall");
    _eq("hex2bin empty", sodium_hex2bin("", _hx, 0), 0);
    _eq("bin2hex size 0", sodium_bin2hex(_hx, 0, 0), "");
    _eq("base64 invalid text", sd_error_name(sodium_base64_decoded_size("@@@@", SodiumBase64.Original)), "InvalidEncoding");
    _eq("base64 url-safe text read as Original", sd_error_name(sodium_base64_decoded_size("-_-_", SodiumBase64.Original)), "InvalidEncoding");
    _eq("base64 missing padding", sd_error_name(sodium_base64_decoded_size("AAE", SodiumBase64.Original)), "InvalidEncoding");
    _eq("base64 bad variant", sodium_bin2base64(_hx, 0, 4, 2), "");
    _eq("  ... error InvalidArgument", sd_error_name(sodium_last_error_code()), "InvalidArgument");
    _eq("base64 same as buffer_base64_encode", sodium_bin2base64(_hx, 0, 4, SodiumBase64.Original), buffer_base64_encode(_hx, 0, 4));
    buffer_delete(_hx);

    // comparisons, wiping, increment
    var _a = sd_hb("01020304"), _b = sd_hb("01020305");
    _check("memcmp equal", sodium_memcmp(_a, 0, _a, 0, 4));
    _check("memcmp different", !sodium_memcmp(_a, 0, _b, 0, 4));
    _eq("compare a < b", sodium_compare(_a, 0, _b, 0, 4), -1);
    _eq("compare b > a", sodium_compare(_b, 0, _a, 0, 4), 1);
    _eq("compare a = a", sodium_compare(_a, 0, _a, 0, 4), 0);
    _check("is_zero false", !sodium_is_zero(_a, 0, 4));
    sodium_memzero(_a, 0, 4);
    _check("memzero then is_zero", sodium_is_zero(_a, 0, 4));
    var _inc = sd_hb("ff00ff");
    sodium_increment(_inc, 0, 3);
    _eq("increment little-endian ff00ff", sd_bh(_inc, 0, 3), "0001ff");
    buffer_delete(_a); buffer_delete(_b); buffer_delete(_inc);

    // streaming = one shot
    var _data = sodium_buffer_from_string("The streaming hash of this text must equal the one-shot hash.");
    var _dl = buffer_get_size(_data);
    var _one = sodium_buffer_create(64), _two = sodium_buffer_create(64), _key = sodium_buffer_create(32);
    sodium_generichash_keygen(_key, 0);
    sodium_generichash_keyed(_data, 0, _dl, _key, 0, 32, _one, 0, 48);
    var _h = sodium_generichash_init_keyed(_key, 0, 32, 48);
    _check("generichash_init gives a handle", _h > 0 && sodium_is_valid(_h) && sodium_handle_count() == 1, _h);
    sodium_hash_update(_h, _data, 0, 10);
    sodium_hash_update(_h, _data, 10, _dl - 10);
    _eq("generichash stream final size", sodium_hash_final(_h, _two, 0), 48);
    _check("generichash stream = one shot (keyed, 48 bytes)", sodium_memcmp(_one, 0, _two, 0, 48));
    _check("hash_final frees the handle", !sodium_is_valid(_h) && sodium_handle_count() == 0);
    _eq("hash_update on a freed handle", sd_error_name(sodium_hash_update(_h, _data, 0, 1)), "InvalidHandle");
    sodium_sha256(_data, 0, _dl, _one, 0);
    _h = sodium_sha256_init(); sodium_hash_update(_h, _data, 0, 7); sodium_hash_update(_h, _data, 7, _dl - 7); sodium_hash_final(_h, _two, 0);
    _check("sha256 stream = one shot", sodium_memcmp(_one, 0, _two, 0, 32));
    sodium_sha512(_data, 0, _dl, _one, 0);
    _h = sodium_sha512_init(); sodium_hash_update(_h, _data, 0, 30); sodium_hash_update(_h, _data, 30, _dl - 30); sodium_hash_final(_h, _two, 0);
    _check("sha512 stream = one shot", sodium_memcmp(_one, 0, _two, 0, 64));
    sodium_hmac_sha256(_data, 0, _dl, _key, 0, 32, _one, 0);
    _h = sodium_hmac_sha256_init(_key, 0, 32); sodium_hash_update(_h, _data, 0, 3); sodium_hash_update(_h, _data, 3, _dl - 3); sodium_hash_final(_h, _two, 0);
    _check("hmac_sha256 stream = one shot", sodium_memcmp(_one, 0, _two, 0, 32));
    sodium_hmac_sha512(_data, 0, _dl, _key, 0, 32, _one, 0);
    _h = sodium_hmac_sha512_init(_key, 0, 32); sodium_hash_update(_h, _data, 0, _dl); sodium_hash_final(_h, _two, 0);
    _check("hmac_sha512 stream = one shot", sodium_memcmp(_one, 0, _two, 0, 64));
    _h = sodium_hmac_sha256_init(_key, 0, 32);
    _eq("hash_final with no room keeps the state", sd_error_name(sodium_hash_final(_h, _two, 40)), "BufferTooSmall");
    _check("  ... handle still valid", sodium_is_valid(_h));
    _eq("sodium_free", sodium_free(_h), 0);
    _eq("sodium_free twice", sd_error_name(sodium_free(_h)), "InvalidHandle");
    _eq("generichash hash_size 15", sd_error_name(sodium_generichash(_data, 0, _dl, _one, 0, 15)), "InvalidArgument");
    _eq("generichash_keyed key 8 bytes", sd_error_name(sodium_generichash_keyed(_data, 0, _dl, _key, 0, 8, _one, 0, 32)), "InvalidArgument");
    _eq("sha256 data past the buffer", sd_error_name(sodium_sha256(_data, 1, _dl, _one, 0)), "InvalidArgument");
    _check("hmac_sha256_verify rejects a changed MAC", !sodium_hmac_sha256_verify(_two, 0, _data, 0, _dl, _key, 0, 32));
    _eq("  ... error VerifyFailed", sd_error_name(sodium_last_error_code()), "VerifyFailed");
    buffer_delete(_data); buffer_delete(_one); buffer_delete(_two); buffer_delete(_key);

    // text helpers
    _eq("sha256_string abc", sodium_sha256_string("abc"), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad");
    _eq("sha512_string empty", string_copy(sodium_sha512_string(""), 1, 16), "cf83e1357eefb8bd");
    _eq("generichash_string abc 32", sodium_generichash_string("abc", 32), "bddd813c634239723171ef3fee98579b94964e3bb1cb3e427262c8c068d52319");
    _eq("hmac_sha256_string RFC 4231 case 2", sodium_hmac_sha256_string("what do ya want for nothing?", "Jefe"), "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843");
    _eq("sha256_string UTF-8", sodium_sha256_string("é"), sodium_sha256_string(chr(233)));

    // secretbox
    var _k = sodium_buffer_create(32), _nonce = sodium_buffer_create(24);
    sodium_secretbox_keygen(_k, 0);
    sodium_randombytes_buf(_nonce, 0, 24);
    var _msg = sodium_buffer_from_string("attack at dawn");
    var _ml = buffer_get_size(_msg);
    var _box = sodium_buffer_create(_ml + 16 + 10), _back = sodium_buffer_create(_ml + 5);
    _eq("secretbox_easy at offset 10", sodium_secretbox_easy(_msg, 0, _ml, _nonce, 0, _k, 0, _box, 10), _ml + 16);
    _eq("secretbox_open_easy to offset 5", sodium_secretbox_open_easy(_box, 10, _ml + 16, _nonce, 0, _k, 0, _back, 5), _ml);
    _eq("  ... plain text back", sodium_buffer_to_string(_back, 5, _ml), "attack at dawn");
    buffer_poke(_box, 20, buffer_u8, buffer_peek(_box, 20, buffer_u8) ^ 1);
    _eq("secretbox_open_easy changed byte", sd_error_name(sodium_secretbox_open_easy(_box, 10, _ml + 16, _nonce, 0, _k, 0, _back, 5)), "VerifyFailed");
    _eq("secretbox_easy no room", sd_error_name(sodium_secretbox_easy(_msg, 0, _ml, _nonce, 0, _k, 0, _back, 0)), "BufferTooSmall");
    _eq("secretbox_open_easy below 16 bytes", sd_error_name(sodium_secretbox_open_easy(_box, 0, 15, _nonce, 0, _k, 0, _back, 0)), "InvalidArgument");
    // in place: the output overlaps the input
    var _inplace = sodium_buffer_create(_ml + 16);
    buffer_write(_inplace, buffer_text, "attack at dawn");
    var _rip = sodium_secretbox_easy(_inplace, 0, _ml, _nonce, 0, _k, 0, _inplace, 0);
    var _rop = sodium_secretbox_open_easy(_inplace, 0, _ml + 16, _nonce, 0, _k, 0, _inplace, 0);
    _check("secretbox in place (output over input)", _rip == _ml + 16 && _rop == _ml && sodium_buffer_to_string(_inplace, 0, _ml) == "attack at dawn", $"{_rip} {_rop}");
    buffer_delete(_inplace);
    var _s = sodium_secretbox_encrypt_string("Hola, ñandú ✓ {\"hp\":3}", _k, 0);
    _eq("secretbox string round trip (UTF-8)", sodium_secretbox_decrypt_string(_s, _k, 0), "Hola, ñandú ✓ {\"hp\":3}");
    _check("secretbox strings use a new nonce each time", _s != sodium_secretbox_encrypt_string("Hola, ñandú ✓ {\"hp\":3}", _k, 0));
    var _k2 = sodium_buffer_create(32);
    sodium_secretbox_keygen(_k2, 0);
    _eq("secretbox string, wrong key", sodium_secretbox_decrypt_string(_s, _k2, 0), "");
    _eq("  ... error VerifyFailed", sd_error_name(sodium_last_error_code()), "VerifyFailed");
    _eq("secretbox string, not base64", sodium_secretbox_decrypt_string("not base64!", _k, 0), "");
    _eq("  ... error InvalidEncoding", sd_error_name(sodium_last_error_code()), "InvalidEncoding");
    _eq("secretbox string, empty text", sodium_secretbox_decrypt_string(sodium_secretbox_encrypt_string("", _k, 0), _k, 0), "");
    _eq("  ... error Ok", sd_error_name(sodium_last_error_code()), "Ok");
    _eq("secretbox key buffer too small", sodium_secretbox_encrypt_string("x", _nonce, 10), "");
    _eq("  ... error InvalidArgument", sd_error_name(sodium_last_error_code()), "InvalidArgument");

    // AEAD
    var _ak = sodium_buffer_create(32), _an = sodium_buffer_create(24), _ad = sodium_buffer_from_string("player 7, packet 42");
    sodium_aead_keygen(_ak, 0);
    sodium_randombytes_buf(_an, 0, 24);
    var _ac = sodium_buffer_create(_ml + 16), _ab = sodium_buffer_create(_ml);
    _eq("aead_encrypt", sodium_aead_encrypt(_msg, 0, _ml, _ad, 0, buffer_get_size(_ad), _an, 0, _ak, 0, _ac, 0), _ml + 16);
    _eq("aead_decrypt", sodium_aead_decrypt(_ac, 0, _ml + 16, _ad, 0, buffer_get_size(_ad), _an, 0, _ak, 0, _ab, 0), _ml);
    _eq("aead_decrypt other ad", sd_error_name(sodium_aead_decrypt(_ac, 0, _ml + 16, _ad, 0, 6, _an, 0, _ak, 0, _ab, 0)), "VerifyFailed");
    var _as = sodium_aead_encrypt_string("score=9001", "user:42", _ak, 0);
    _eq("aead string round trip", sodium_aead_decrypt_string(_as, "user:42", _ak, 0), "score=9001");
    _eq("aead string, other ad", sodium_aead_decrypt_string(_as, "user:43", _ak, 0), "");
    _eq("  ... error VerifyFailed", sd_error_name(sodium_last_error_code()), "VerifyFailed");
    buffer_delete(_ak); buffer_delete(_an); buffer_delete(_ad); buffer_delete(_ac); buffer_delete(_ab);

    // box and sealed boxes
    var _apk = sodium_buffer_create(32), _ask = sodium_buffer_create(32), _bpk = sodium_buffer_create(32), _bsk = sodium_buffer_create(32);
    sodium_box_keypair(_apk, 0, _ask, 0);
    sodium_box_keypair(_bpk, 0, _bsk, 0);
    var _pk2 = sodium_buffer_create(32);
    sodium_box_public_from_secret(_ask, 0, _pk2, 0);
    _check("box_public_from_secret = keypair's public key", sodium_memcmp(_apk, 0, _pk2, 0, 32));
    var _bc = sodium_buffer_create(_ml + 16), _bb = sodium_buffer_create(_ml);
    _eq("box_easy", sodium_box_easy(_msg, 0, _ml, _nonce, 0, _bpk, 0, _ask, 0, _bc, 0), _ml + 16);
    _eq("box_open_easy", sodium_box_open_easy(_bc, 0, _ml + 16, _nonce, 0, _apk, 0, _bsk, 0, _bb, 0), _ml);
    _eq("box_open_easy, wrong sender", sd_error_name(sodium_box_open_easy(_bc, 0, _ml + 16, _nonce, 0, _bpk, 0, _bsk, 0, _bb, 0)), "VerifyFailed");
    var _sc = sodium_buffer_create(_ml + 48), _sb = sodium_buffer_create(_ml);
    _eq("box_seal", sodium_box_seal(_msg, 0, _ml, _bpk, 0, _sc, 0), _ml + 48);
    _eq("box_seal_open", sodium_box_seal_open(_sc, 0, _ml + 48, _bpk, 0, _bsk, 0, _sb, 0), _ml);
    _eq("box_seal_open, wrong key pair", sd_error_name(sodium_box_seal_open(_sc, 0, _ml + 48, _apk, 0, _ask, 0, _sb, 0)), "VerifyFailed");
    var _ss = sodium_box_seal_string("{\"cmd\":\"buy\",\"item\":12}", _bpk, 0);
    _eq("box_seal_string round trip", sodium_box_seal_open_string(_ss, _bpk, 0, _bsk, 0), "{\"cmd\":\"buy\",\"item\":12}");
    _eq("box_seal_open_string, wrong key", sodium_box_seal_open_string(_ss, _apk, 0, _ask, 0), "");
    _eq("keypair outputs overlap", sd_error_name(sodium_box_keypair(_apk, 0, _apk, 0)), "InvalidArgument");
    buffer_delete(_apk); buffer_delete(_ask); buffer_delete(_bpk); buffer_delete(_bsk); buffer_delete(_pk2); buffer_delete(_bc); buffer_delete(_bb); buffer_delete(_sc); buffer_delete(_sb);

    // signatures
    var _spk = sodium_buffer_create(32), _ssk = sodium_buffer_create(64), _sig = sodium_buffer_create(64), _spk2 = sodium_buffer_create(32);
    sodium_sign_keypair(_spk, 0, _ssk, 0);
    sodium_sign_public_from_secret(_ssk, 0, _spk2, 0);
    _check("sign_public_from_secret = keypair's public key", sodium_memcmp(_spk, 0, _spk2, 0, 32));
    sodium_sign_detached(_msg, 0, _ml, _ssk, 0, _sig, 0);
    _check("sign_verify_detached", sodium_sign_verify_detached(_sig, 0, _msg, 0, _ml, _spk, 0));
    _check("sign_verify_detached, shorter message", !sodium_sign_verify_detached(_sig, 0, _msg, 0, _ml - 1, _spk, 0));
    _eq("  ... error VerifyFailed", sd_error_name(sodium_last_error_code()), "VerifyFailed");
    var _sgs = sodium_sign_string("level=5;coins=300", _ssk, 0);
    _check("sign_string / verify_string", sodium_sign_verify_string(_sgs, "level=5;coins=300", _spk, 0));
    _check("verify_string, changed text", !sodium_sign_verify_string(_sgs, "level=5;coins=999", _spk, 0));
    _check("verify_string, not a signature", !sodium_sign_verify_string("AAAA", "level=5;coins=300", _spk, 0) && sodium_last_error_code() == SodiumError.InvalidEncoding);
    var _sm = sodium_buffer_create(_ml + 64);
    sodium_sign(_msg, 0, _ml, _ssk, 0, _sm, 0);
    buffer_poke(_sm, 70, buffer_u8, buffer_peek(_sm, 70, buffer_u8) ^ 128);
    _eq("sign_open, changed message", sd_error_name(sodium_sign_open(_sm, 0, _ml + 64, _spk, 0, _sm, 64)), "VerifyFailed");
    _h = sodium_sign_init();
    _eq("hash_final on a sign state", sd_error_name(sodium_hash_final(_h, _sig, 0)), "InvalidHandle");
    _eq("sign_final_create on a hash state", sd_error_name(sodium_sign_final_create(sodium_sha256_init(), _ssk, 0, _sig, 0)), "InvalidHandle");
    sodium_free(_h);
    buffer_delete(_spk); buffer_delete(_ssk); buffer_delete(_sig); buffer_delete(_spk2); buffer_delete(_sm);

    // kx
    var _cpk = sodium_buffer_create(32), _csk = sodium_buffer_create(32), _vpk = sodium_buffer_create(32), _vsk = sodium_buffer_create(32);
    sodium_kx_keypair(_cpk, 0, _csk, 0);
    sodium_kx_keypair(_vpk, 0, _vsk, 0);
    var _keys = sodium_buffer_create(128);
    sodium_kx_client_session_keys(_keys, 0, _keys, 32, _cpk, 0, _csk, 0, _vpk, 0);
    sodium_kx_server_session_keys(_keys, 64, _keys, 96, _vpk, 0, _vsk, 0, _cpk, 0);
    _check("kx: client rx = server tx, client tx = server rx", sodium_memcmp(_keys, 0, _keys, 96, 32) && sodium_memcmp(_keys, 32, _keys, 64, 32) && !sodium_memcmp(_keys, 0, _keys, 32, 32));
    _eq("kx rx and tx overlap", sd_error_name(sodium_kx_client_session_keys(_keys, 0, _keys, 16, _cpk, 0, _csk, 0, _vpk, 0)), "InvalidArgument");
    buffer_delete(_cpk); buffer_delete(_csk); buffer_delete(_vpk); buffer_delete(_vsk); buffer_delete(_keys);

    // kdf
    var _mk = sodium_buffer_create(32), _sub = sodium_buffer_create(64);
    sodium_kdf_keygen(_mk, 0);
    _eq("kdf context of 7 characters", sd_error_name(sodium_kdf_derive_from_key(_sub, 0, 32, 1, "Shortct", _mk, 0)), "InvalidArgument");
    _eq("kdf subkey of 15 bytes", sd_error_name(sodium_kdf_derive_from_key(_sub, 0, 15, 1, "SaveFile", _mk, 0)), "InvalidArgument");
    _eq("kdf negative id", sd_error_name(sodium_kdf_derive_from_key(_sub, 0, 32, -1, "SaveFile", _mk, 0)), "InvalidArgument");
    sodium_kdf_derive_from_key(_sub, 0, 32, 1, "SaveFile", _mk, 0);
    sodium_kdf_derive_from_key(_sub, 32, 32, 2, "SaveFile", _mk, 0);
    _check("kdf ids 1 and 2 differ", !sodium_memcmp(_sub, 0, _sub, 32, 32));
    buffer_delete(_mk); buffer_delete(_sub);

    // password hashing (interactive limits, as a game would use them)
    var _t0 = get_timer();
    var _ph = sodium_pwhash_str("correct horse", SodiumPwhashLimit.OpsInteractive, SodiumPwhashLimit.MemInteractive);
    var _ms = (get_timer() - _t0) / 1000;
    _check($"pwhash_str interactive ({round(_ms)} ms)", string_pos("$argon2id$v=19$m=65536,t=2,p=1$", _ph) == 1, _ph + " " + sodium_last_error());
    _check("pwhash_str_verify right password", sodium_pwhash_str_verify(_ph, "correct horse"));
    _check("pwhash_str_verify wrong password", !sodium_pwhash_str_verify(_ph, "correct horsE") && sodium_last_error_code() == SodiumError.VerifyFailed);
    _check("pwhash_str_verify not a hash", !sodium_pwhash_str_verify("$2y$10$abc", "x") && sodium_last_error_code() == SodiumError.InvalidEncoding);
    _eq("needs_rehash, same limits", sodium_pwhash_str_needs_rehash(_ph, SodiumPwhashLimit.OpsInteractive, SodiumPwhashLimit.MemInteractive), 0);
    _eq("needs_rehash, stronger limits", sodium_pwhash_str_needs_rehash(_ph, SodiumPwhashLimit.OpsModerate, SodiumPwhashLimit.MemInteractive), 1);
    _eq("needs_rehash, not a hash", sodium_pwhash_str_needs_rehash("hello", 2, 67108864), -1);
    _eq("pwhash_str opslimit 0", sodium_pwhash_str("x", 0, 67108864), "");
    _eq("  ... error InvalidArgument", sd_error_name(sodium_last_error_code()), "InvalidArgument");
    var _salt = sodium_buffer_create(16), _dk = sodium_buffer_create(32);
    _eq("pwhash key of 8 bytes", sd_error_name(sodium_pwhash(_dk, 0, 8, "pw", _salt, 0, 2, 1048576, SodiumPwhashAlg.Argon2id13)), "InvalidArgument");
    _eq("pwhash unknown algorithm", sd_error_name(sodium_pwhash(_dk, 0, 32, "pw", _salt, 0, 2, 1048576, 7)), "InvalidArgument");
    buffer_delete(_salt); buffer_delete(_dk);

    // secretstream
    var _xk = sodium_buffer_create(32), _xh = sodium_buffer_create(24);
    sodium_secretstream_keygen(_xk, 0);
    var _push = sodium_secretstream_init_push(_xk, 0, _xh, 0);
    var _parts = ["first", "", "a longer third part of the stream", "end"];
    var _tags = [SodiumStreamTag.Message, SodiumStreamTag.Message, SodiumStreamTag.Rekey, SodiumStreamTag.Final];
    var _wire = [];
    for (var _i = 0; _i < 4; _i++)
    {
        var _pb = sodium_buffer_from_string(_parts[_i]), _pl = string_byte_length(_parts[_i]);
        var _cb = sodium_buffer_create(_pl + 17);
        var _rp = sodium_secretstream_push(_push, _pb, 0, _pl, _tags[_i], _cb, 0);
        if (_rp != _pl + 17) _check("secretstream_push " + string(_i), false, $"r={_rp}");
        array_push(_wire, _cb);
        buffer_delete(_pb);
    }
    _eq("secretstream push last_tag", sodium_secretstream_last_tag(_push), SodiumStreamTag.Final);
    sodium_free(_push);
    var _pull = sodium_secretstream_init_pull(_xh, 0, _xk, 0);
    var _all = true;
    for (var _i = 0; _i < 4; _i++)
    {
        var _cl = buffer_get_size(_wire[_i]), _ob = sodium_buffer_create(_cl - 17);
        var _rq = sodium_secretstream_pull(_pull, _wire[_i], 0, _cl, _ob, 0);
        if (_rq != _cl - 17 || sodium_buffer_to_string(_ob, 0, _rq) != _parts[_i] || sodium_secretstream_last_tag(_pull) != _tags[_i]) _all = false;
        buffer_delete(_ob);
    }
    _check("secretstream round trip, tags and a rekey", _all);
    sodium_free(_pull);
    _pull = sodium_secretstream_init_pull(_xh, 0, _xk, 0);
    var _ob2 = sodium_buffer_create(64);
    _eq("secretstream chunk out of order", sd_error_name(sodium_secretstream_pull(_pull, _wire[2], 0, buffer_get_size(_wire[2]), _ob2, 0)), "VerifyFailed");
    sodium_free(_pull);
    _eq("secretstream push on a pull state", sd_error_name(sodium_secretstream_push(sodium_secretstream_init_pull(_xh, 0, _xk, 0), _ob2, 0, 1, 0, _ob2, 0)), "InvalidHandle");
    _push = sodium_secretstream_init_push(_xk, 0, _xh, 0);
    _eq("secretstream bad tag", sd_error_name(sodium_secretstream_push(_push, _ob2, 0, 1, 9, _ob2, 10)), "InvalidArgument");
    _eq("secretstream rekey", sodium_secretstream_rekey(_push), 0);
    sodium_free(_push);
    for (var _i = 0; _i < 4; _i++) buffer_delete(_wire[_i]);
    buffer_delete(_xk); buffer_delete(_xh); buffer_delete(_ob2);

    // handles left over by the checks above (the "push on a pull state" and "sign_final on a hash state" ones)
    sodium_shutdown();
    _eq("shutdown frees every handle", sodium_handle_count(), 0);
    sodium_init();
    _check("init again after shutdown", sodium_is_ready());

    buffer_delete(_k); buffer_delete(_k2); buffer_delete(_nonce); buffer_delete(_msg); buffer_delete(_box); buffer_delete(_back);
    return _res;
}

/// Starts the asynchronous checks; their results are appended to global.sd_async_results as callbacks arrive.
/// global.sd_async_expected says how many results to wait for.
function sd_start_async_checks()
{
    global.sd_async_results = [];
    global.sd_async_expected = 6;
    var _add = function(_name, _pass, _detail = "")
    {
        array_push(global.sd_async_results, { name: _name, pass: _pass, detail: _pass ? "" : string(_detail) });
    };
    global.sd_async_add = _add;

    sodium_on_ready(function(_r)
    {
        global.sd_async_add("async: on_ready callback", _r.success && _r.error == SodiumError.Ok && string_pos("GMSodium", _r.version) == 1, json_stringify(_r));
    });
    var _req = sodium_pwhash_str_async("async password", SodiumPwhashLimit.OpsInteractive, SodiumPwhashLimit.MemInteractive, function(_r)
    {
        global.sd_async_add("async: pwhash_str_async result", _r.success && string_pos("$argon2id$", _r.hash) == 1 && _r.request == global.sd_async_req, json_stringify(_r));
        if (_r.success)
        {
            global.sd_async_req2 = sodium_pwhash_str_verify_async(_r.hash, "async password", function(_v)
            {
                global.sd_async_add("async: verify_async, right password", _v.success && _v.valid && _v.request == global.sd_async_req2, json_stringify(_v));
            });
            sodium_pwhash_str_verify_async(_r.hash, "wrong password", function(_v)
            {
                global.sd_async_add("async: verify_async, wrong password", _v.success && !_v.valid, json_stringify(_v));
            });
        }
        else
        {
            global.sd_async_add("async: verify_async, right password", false, "no hash");
            global.sd_async_add("async: verify_async, wrong password", false, "no hash");
        }
    });
    global.sd_async_req = _req;
    _add("async: pwhash_str_async returns a request number", _req > 0, _req);
    var _bad = sodium_pwhash_str_async("x", 0, 0, function(_r)
    {
        global.sd_async_add("async: bad limits still call back with the error", !_r.success && _r.error == SodiumError.InvalidArgument && _r.request > 0, json_stringify(_r));
    });
    if (_bad != SodiumError.InvalidArgument) _add("async: bad limits return InvalidArgument", false, _bad);
}
