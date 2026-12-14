// GMSodium for HTML5: the same API as the native library, on libsodium.js (libsodium 1.0.22 compiled to WebAssembly).
//
// tools/web/build_js.sh puts libsodium.js's module (libsodium-sumo.js, which sets `libsodium`) and this file together
// into extensions/GMSodium/GMSodium.js, the extension's HTML5 proxy file.
//
// This file is a port of src/native/GMSodium_native.cpp: every function checks its arguments the same way, sets the
// same last error, and calls the same libsodium C function (exported by the WebAssembly module), so results and
// errors match the native platforms. Arguments are copied into the module's memory for each call and results copied
// back, which also makes every in-place use safe (the native code copies overlapping inputs for the same reason).
//
// The extension's GML wrappers (made by extgen) call these functions with GameMaker buffers: buffer_get_address()
// gives the buffer's ArrayBuffer here. Wrapped functions get (args ArrayBuffer, length) in extgen's wire format
// (little endian; int32; real = f64; string = u32 length + UTF-8 bytes + NUL; function = u64 handle) and the buffers
// queued by __GMSodium_queue_buffer, in order. Callbacks go through the same queue as on the native platforms: GML's
// dispatcher calls __EXT_NATIVE__GMSodium_invocation_handler every step and runs what it finds.
//
// libsodium.js loads asynchronously (it compiles its WebAssembly first): until sodium_is_ready() is true, calls fail
// with NotReady. sodium_on_ready(callback) calls back once it is ready. There are no threads: the _async password
// functions run on a later browser task and still call back on a later step.

var GMSodium_state = null;

(function () {
    'use strict';

    var VERSION = '1.0.0';

    // SodiumError
    var OK = 0, INVALID_ARGUMENT = -1, BUFFER_TOO_SMALL = -2, VERIFY_FAILED = -3, INVALID_HANDLE = -4, NOT_READY = -5,
        OUT_OF_MEMORY = -6, INVALID_ENCODING = -7, FAILED = -8, BUSY = -9;
    // extgen codec ids (order of the structs in spec.gmidl)
    var CODEC_READY = 0, CODEC_PWHASH = 1;
    var MAX_PWHASH_JOBS = 16;

    // libsodium constants (crypto_*_BYTES...)
    var SECRETBOX_KEY = 32, SECRETBOX_NONCE = 24, SECRETBOX_MAC = 16;
    var AEAD_KEY = 32, AEAD_NONCE = 24, AEAD_TAG = 16;
    var BOX_PK = 32, BOX_SK = 32, BOX_NONCE = 24, BOX_MAC = 16, BOX_SEAL = 48;
    var SIGN_PK = 32, SIGN_SK = 64, SIGN_BYTES = 64;
    var KX_PK = 32, KX_SK = 32, KX_SESSION = 32;
    var KDF_KEY = 32, KDF_CONTEXT = 8, KDF_MIN = 16, KDF_MAX = 64;
    var GH_MIN = 16, GH_MAX = 64, GH_KEY = 32, GH_KEY_MIN = 16, GH_KEY_MAX = 64;
    var SHA256 = 32, SHA512 = 64, HMAC256 = 32, HMAC512 = 64;
    var AUTH_BYTES = 32, AUTH_KEY = 32, SHORTHASH_KEY = 16, SHORTHASH_BYTES = 8;
    var PWHASH_SALT = 16, PWHASH_BYTES_MIN = 16, PWHASH_STRBYTES = 128;
    var STREAM_KEY = 32, STREAM_HEADER = 24, STREAM_ABYTES = 17;
    var RANDOM_SEED = 32;
    var B64_ORIGINAL = 1;

    var L = null;                 // the libsodium module
    var ready = false;
    var loadError = '';
    var waiting = [];             // GMFunctions waiting for sodium_on_ready

    // -----------------------------------------------------------------------------------------------------------------
    // Last error
    // -----------------------------------------------------------------------------------------------------------------
    var errCode = OK, errMsg = '';
    function ok() { errCode = OK; errMsg = ''; }
    function fail(code, msg) { errCode = code; errMsg = msg; return code; }
    function failFalse(code, msg) { fail(code, msg); return false; }
    function failStr(code, msg) { fail(code, msg); return ''; }
    function isReady(fn) {
        if (ready) return true;
        fail(NOT_READY, fn + ': ' + (loadError !== '' ? 'libsodium.js could not start: ' + loadError : 'libsodium.js is still loading (wait for sodium_on_ready)'));
        return false;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Text
    // -----------------------------------------------------------------------------------------------------------------
    var enc = (typeof TextEncoder !== 'undefined') ? new TextEncoder() : null;
    var dec = (typeof TextDecoder !== 'undefined') ? new TextDecoder('utf-8') : null;
    function utf8(s) {
        s = (s === undefined || s === null) ? '' : String(s);
        if (enc) return enc.encode(s);
        var b = unescape(encodeURIComponent(s)), u = new Uint8Array(b.length);
        for (var i = 0; i < b.length; i++) u[i] = b.charCodeAt(i);
        return u;
    }
    function fromUtf8(u8) {
        if (u8.length === 0) return '';
        if (dec) return dec.decode(u8);
        var s = '';
        for (var i = 0; i < u8.length; i++) s += String.fromCharCode(u8[i]);
        try { return decodeURIComponent(escape(s)); } catch (e) { return s; }
    }
    var HEX = '0123456789abcdef';
    function toHex(u8) {
        var s = '';
        for (var i = 0; i < u8.length; i++) s += HEX.charAt(u8[i] >> 4) + HEX.charAt(u8[i] & 15);
        return s;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // The module's memory. A Scope holds the copies of one call; done() wipes and frees them.
    // -----------------------------------------------------------------------------------------------------------------
    function heap() { return L.HEAPU8; }   // read each time: the memory can grow and replace the view
    function lo(n) { return (n % 4294967296) >>> 0; }
    function hi(n) { return Math.floor(n / 4294967296) >>> 0; }

    function Scope() { this.ptrs = []; }
    Scope.prototype.alloc = function (n) {
        var p = L._malloc(Math.max(1, n));
        if (!p) throw new OomError();
        this.ptrs.push({ p: p, n: Math.max(1, n) });
        return p;
    };
    Scope.prototype.bytes = function (u8) {          // a copy of u8 in the module's memory
        var p = this.alloc(u8.length);
        if (u8.length) heap().set(u8, p);
        return p;
    };
    Scope.prototype.cstr = function (u8) {           // bytes + NUL
        var p = this.alloc(u8.length + 1);
        var h = heap();
        h.set(u8, p);
        h[p + u8.length] = 0;
        return p;
    };
    Scope.prototype.read = function (p, n) { return heap().slice(p, p + n); };
    Scope.prototype.u32 = function (p) { var h = heap(); return (h[p] | (h[p + 1] << 8) | (h[p + 2] << 16) | (h[p + 3] << 24)) >>> 0; };
    Scope.prototype.done = function () {
        var h = heap();
        for (var i = 0; i < this.ptrs.length; i++) { h.fill(0, this.ptrs[i].p, this.ptrs[i].p + this.ptrs[i].n); L._free(this.ptrs[i].p); }
        this.ptrs = [];
    };
    function OomError() { this.message = 'out of memory'; }

    // -----------------------------------------------------------------------------------------------------------------
    // Wire format
    // -----------------------------------------------------------------------------------------------------------------
    function asView(addr) {
        if (addr instanceof ArrayBuffer) return new Uint8Array(addr);
        if (addr && ArrayBuffer.isView(addr)) return new Uint8Array(addr.buffer, addr.byteOffset, addr.byteLength);
        if (addr && addr.buffer instanceof ArrayBuffer) return new Uint8Array(addr.buffer);
        return null;
    }

    function Reader(ab, len) {
        var v = asView(ab);
        this.dv = new DataView(v.buffer, v.byteOffset, v.byteLength);
        this.u8 = v;
        this.p = 0;
    }
    Reader.prototype.s32 = function () { var x = this.dv.getInt32(this.p, true); this.p += 4; return x; };
    Reader.prototype.f64 = function () { var x = this.dv.getFloat64(this.p, true); this.p += 8; return x; };
    Reader.prototype.u64 = function () { var l = this.dv.getUint32(this.p, true), h = this.dv.getUint32(this.p + 4, true); this.p += 8; return { lo: l, hi: h }; };
    Reader.prototype.str = function () {            // the UTF-8 bytes (no NUL)
        var n = this.dv.getUint32(this.p, true);
        var b = this.u8.slice(this.p + 4, this.p + 4 + n);
        this.p += 4 + n + 1;
        return b;
    };

    // buffers queued for the next wrapped call
    var bufQueue = [];
    function takeBuffers() { var q = bufQueue; bufQueue = []; return q; }

    // A GameMaker buffer: its bytes (a view of `size` bytes) or null
    function Buf(q) {
        var v = q ? asView(q.addr) : null;
        this.size = q ? q.size : 0;
        this.u8 = v ? v.subarray(0, Math.min(v.length, this.size)) : null;
        if (v && v.length < this.size) this.size = v.length;
    }

    // Range checks (same rules and messages as in_range / out_range of the native code). Return {b, off, n} or null.
    function inRange(b, off, size, fn, what) {
        if (!b || !b.u8) { fail(INVALID_ARGUMENT, fn + ': ' + what + ' is not a buffer'); return null; }
        if (off < 0 || size < 0 || off + size > b.size) {
            fail(INVALID_ARGUMENT, fn + ': ' + what + ' offset ' + off + ' + size ' + size + ' is outside its buffer (' + b.size + ' bytes)');
            return null;
        }
        return { b: b, off: off, n: size };
    }
    function outRange(b, off, size, fn, what) {
        if (!b || !b.u8) { fail(INVALID_ARGUMENT, fn + ': ' + what + ' is not a buffer'); return null; }
        if (off < 0 || off > b.size) { fail(INVALID_ARGUMENT, fn + ': ' + what + ' offset ' + off + ' is outside its buffer (' + b.size + ' bytes)'); return null; }
        if (size < 0) { fail(INVALID_ARGUMENT, fn + ': negative size'); return null; }
        if (off + size > b.size) {
            fail(BUFFER_TOO_SMALL, fn + ': ' + what + ' needs ' + size + ' bytes at offset ' + off + ' but its buffer has ' + b.size + ' bytes');
            return null;
        }
        return { b: b, off: off, n: size };
    }
    function bytesOf(r) { return r.b.u8.slice(r.off, r.off + r.n); }
    function writeTo(r, u8) { if (u8.length) r.b.u8.set(u8.subarray(0, r.n), r.off); }
    function overlaps(a, b) {
        if (a.n === 0 || b.n === 0 || a.b.u8.buffer !== b.b.u8.buffer) return false;
        var a0 = a.b.u8.byteOffset + a.off, b0 = b.b.u8.byteOffset + b.off;
        return a0 < b0 + b.n && b0 < a0 + a.n;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Callback queue (the same packets as gm::runtime::DispatchQueue)
    // -----------------------------------------------------------------------------------------------------------------
    var queue = [];

    function Sink() { this.bytes = []; }
    Sink.prototype.u8 = function (x) { this.bytes.push(x & 255); };
    Sink.prototype.u16 = function (x) { this.bytes.push(x & 255, (x >>> 8) & 255); };
    Sink.prototype.u32 = function (x) { this.bytes.push(x & 255, (x >>> 8) & 255, (x >>> 16) & 255, (x >>> 24) & 255); };
    Sink.prototype.s32 = function (x) { this.u32(x | 0); };
    Sink.prototype.bool = function (x) { this.bytes.push(x ? 1 : 0); };
    Sink.prototype.u64 = function (h) { this.u32(h.lo); this.u32(h.hi); };
    Sink.prototype.str = function (s) {
        var b = utf8(s);
        this.u32(b.length);
        for (var i = 0; i < b.length; i++) this.bytes.push(b[i]);
        this.bytes.push(0);
    };

    function GMFunction(handle) { this.h = handle; }
    // one struct argument: u64 handle, u8 Execute(1), array(254) u16 1, typed struct(249) u32 codec, fields
    GMFunction.prototype.call = function (codec, encode, value) {
        var s = new Sink();
        s.u64(this.h); s.u8(1);
        s.u8(254); s.u16(1);
        s.u8(249); s.u32(codec);
        encode(s, value);
        queue.push(s.bytes);
        // GML counts one reference per function it handed over: every callback here is called once, then released
        var r = new Sink();
        r.u64(this.h); r.u8(2);
        queue.push(r.bytes);
    };

    function encodeReady(s, r) { s.bool(r.success); s.s32(r.error); s.str(r.message); s.str(r.version); }
    function encodePwhash(s, r) { s.s32(r.request); s.bool(r.success); s.s32(r.error); s.str(r.message); s.str(r.hash); s.bool(r.valid); }

    function invocationHandler(ab, len) {
        if (queue.length === 0) return 0;
        var count = Math.min(queue.length, 65535), need = 3, i, j;
        for (i = 0; i < count; i++) need += queue[i].length;
        if (need > len) return -need;
        var u8 = asView(ab);
        u8[0] = 254; u8[1] = count & 255; u8[2] = (count >>> 8) & 255;
        var p = 3;
        for (i = 0; i < count; i++) { var b = queue[i]; for (j = 0; j < b.length; j++) u8[p++] = b[j]; }
        queue.splice(0, count);
        return need;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Loading
    // -----------------------------------------------------------------------------------------------------------------
    function versionString() {
        return 'GMSodium ' + VERSION + ' (libsodium ' + (ready ? L.UTF8ToString(L._sodium_version_string()) : '?') + ')';
    }
    function readyResult() {
        return { success: ready, error: ready ? OK : (loadError !== '' ? FAILED : NOT_READY),
                 message: ready ? '' : (loadError !== '' ? 'libsodium.js could not start: ' + loadError : 'still loading'), version: versionString() };
    }
    function settle() {
        var w = waiting; waiting = [];
        var r = readyResult();
        for (var i = 0; i < w.length; i++) w[i].call(CODEC_READY, encodeReady, r);
    }
    function start() {
        var mod = (typeof libsodium !== 'undefined') ? libsodium : (typeof window !== 'undefined' ? window.libsodium : undefined);
        if (!mod || !mod.ready) { loadError = 'the libsodium module is missing from GMSodium.js'; return; }
        mod.ready.then(function () {
            L = mod;
            if (L._sodium_init() < 0) { loadError = 'sodium_init failed'; settle(); return; }
            ready = true;
            settle();
        }, function (e) { loadError = String(e && e.message ? e.message : e); settle(); });
    }
    start();

    // -----------------------------------------------------------------------------------------------------------------
    // States
    // -----------------------------------------------------------------------------------------------------------------
    var K_GH = 'generichash', K_SHA256 = 'sha256', K_SHA512 = 'sha512', K_HMAC256 = 'hmac_sha256', K_HMAC512 = 'hmac_sha512',
        K_SIGN = 'sign', K_PUSH = 'secretstream push', K_PULL = 'secretstream pull';
    var states = {};
    var stateCount = 0;
    var nextHandle = 1;

    function newState(kind, bytes, fn) {
        var p = L._malloc(bytes);
        if (!p) { fail(OUT_OF_MEMORY, fn + ': out of memory'); return null; }
        return { kind: kind, p: p, size: bytes, outSize: 0, lastTag: 0 };
    }
    function addState(s) {
        if (nextHandle >= 2147483646) nextHandle = 1;
        var h = nextHandle++;
        states[h] = s; stateCount++;
        return h;
    }
    function getState(h, fn, kinds) {
        var s = Object.prototype.hasOwnProperty.call(states, h) ? states[h] : null;
        if (!s) { fail(INVALID_HANDLE, fn + ': ' + h + ' is not a live handle'); return null; }
        if (kinds.indexOf(s.kind) < 0) { fail(INVALID_HANDLE, fn + ': handle ' + h + ' is a ' + s.kind + ' state'); return null; }
        return s;
    }
    function dropState(h) {
        var s = states[h];
        if (!s) return;
        delete states[h]; stateCount--;
        heap().fill(0, s.p, s.p + s.size);
        L._free(s.p);
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Helpers on the module
    // -----------------------------------------------------------------------------------------------------------------
    function validVariant(v) { return v === 1 || v === 3 || v === 5 || v === 7; }

    function toB64(u8, variant) {
        if (u8.length === 0) return '';
        var S = new Scope();
        try {
            var cap = L._sodium_base64_encoded_len(u8.length, variant);
            var out = S.alloc(cap), inp = S.bytes(u8);
            L._sodium_bin2base64(out, cap, inp, u8.length, variant);
            return L.UTF8ToString(out);
        } finally { S.done(); }
    }

    // Strict decode of the whole text: Uint8Array or null
    function fromB64(textBytes, variant) {
        var S = new Scope();
        try {
            var cap = Math.floor(textBytes.length / 4) * 3 + 3;
            var out = S.alloc(cap), txt = S.cstr(textBytes), lenp = S.alloc(4), endp = S.alloc(4);
            if (L._sodium_base642bin(out, cap, txt, textBytes.length, 0, lenp, endp, variant) !== 0) return null;
            if (S.u32(endp) !== txt + textBytes.length) return null;
            return S.read(out, S.u32(lenp));
        } finally { S.done(); }
    }

    function hashSizeOk(n, fn) { if (n < GH_MIN || n > GH_MAX) { fail(INVALID_ARGUMENT, fn + ': hash_size must be 16..64'); return false; } return true; }
    function ghKeyOk(n, fn) { if (n < GH_KEY_MIN || n > GH_KEY_MAX) { fail(INVALID_ARGUMENT, fn + ': key_size must be 16..64'); return false; } return true; }

    function opslimitMin() { return L._crypto_pwhash_opslimit_min() >>> 0; }
    function memlimitMin() { return L._crypto_pwhash_memlimit_min() >>> 0; }
    function memlimitMax() { return L._crypto_pwhash_memlimit_max() >>> 0; }

    function pwLimits(ops, mem, fn) {
        if (!(ops >= 1) || ops !== Math.floor(ops) || ops > 4294967295) return failFalse(INVALID_ARGUMENT, fn + ': opslimit must be a whole number from 1 to 4294967295');
        if (!(mem >= 0) || mem !== Math.floor(mem) || mem > memlimitMax()) return failFalse(INVALID_ARGUMENT, fn + ': memlimit out of range');
        if (ops < opslimitMin()) return failFalse(INVALID_ARGUMENT, fn + ': opslimit below ' + opslimitMin());
        if (mem < memlimitMin()) return failFalse(INVALID_ARGUMENT, fn + ': memlimit below ' + memlimitMin());
        return true;
    }
    function looksLikePwhash(s) {
        return s.length < PWHASH_STRBYTES && (s.indexOf('$argon2id$') === 0 || s.indexOf('$argon2i$') === 0);
    }

    // Runs `body(S)` with a fresh scope; out of memory in the module becomes OutOfMemory
    function withScope(fn, body, onOom) {
        var S = new Scope();
        try { return body(S); }
        catch (e) { if (e instanceof OomError) { fail(OUT_OF_MEMORY, fn + ': out of memory'); return onOom; } throw e; }
        finally { S.done(); }
    }

    // keygen-style: random bytes into out/offset
    function keygen(b, off, n, fn) {
        if (!isReady(fn)) return errCode;
        var o = outRange(b, off, n, fn, 'out');
        if (!o) return errCode;
        return withScope(fn, function (S) {
            var p = S.alloc(n);
            L._randombytes_buf(p, n);
            writeTo(o, S.read(p, n));
            ok();
            return n;
        }, OUT_OF_MEMORY);
    }

    // -----------------------------------------------------------------------------------------------------------------
    // The API. `A` maps each GML function to its implementation; wrapped functions read (args, buffers).
    // -----------------------------------------------------------------------------------------------------------------
    var A = {};
    var direct = {};     // functions GML calls with plain arguments

    // ---- library ----
    direct.sodium_init = function () {
        if (!ready) return fail(loadError !== '' ? FAILED : NOT_READY, 'sodium_init: ' + (loadError !== '' ? 'libsodium.js could not start: ' + loadError : 'libsodium.js is still loading (wait for sodium_on_ready)'));
        ok();
        return OK;
    };
    var generation = 1;
    direct.sodium_shutdown = function () {
        generation++;
        if (ready) for (var h in states) if (Object.prototype.hasOwnProperty.call(states, h)) dropState(+h);
        ok();
        return 0;
    };
    direct.sodium_is_ready = function () { return ready ? 1 : 0; };
    direct.sodium_get_version = function () { return versionString(); };
    direct.sodium_last_error_code = function () { return errCode; };
    direct.sodium_last_error = function () { return errMsg; };
    direct.sodium_handle_count = function () { return stateCount; };
    direct.sodium_is_valid = function (h) { return Object.prototype.hasOwnProperty.call(states, h) ? 1 : 0; };
    direct.sodium_free = function (h) {
        if (!Object.prototype.hasOwnProperty.call(states, h)) return fail(INVALID_HANDLE, 'sodium_free: ' + h + ' is not a live handle');
        dropState(h);
        ok();
        return OK;
    };
    A.sodium_on_ready = function (r) {
        var cb = new GMFunction(r.u64());
        if (ready || loadError !== '') cb.call(CODEC_READY, encodeReady, readyResult());
        else waiting.push(cb);
        ok();
        return OK;
    };

    // ---- random ----
    A.sodium_randombytes_buf = function (r, q) {
        var fn = 'sodium_randombytes_buf', out = new Buf(q[0]), off = r.s32(), size = r.s32();
        return keygen(out, off, size, fn);
    };
    A.sodium_randombytes_buf_deterministic = function (r, q) {
        var fn = 'sodium_randombytes_buf_deterministic';
        var out = new Buf(q[0]), off = r.s32(), size = r.s32(), seed = new Buf(q[1]), soff = r.s32();
        if (!isReady(fn)) return errCode;
        var s = inRange(seed, soff, RANDOM_SEED, fn, 'seed'); if (!s) return errCode;
        var o = outRange(out, off, size, fn, 'out'); if (!o) return errCode;
        return withScope(fn, function (S) {
            var ps = S.bytes(bytesOf(s)), po = S.alloc(size);
            L._randombytes_buf_deterministic(po, size, ps);
            writeTo(o, S.read(po, size));
            ok();
            return size;
        }, OUT_OF_MEMORY);
    };
    direct.sodium_randombytes_uniform = function (ub) {
        if (!isReady('sodium_randombytes_uniform')) return -1;
        if (!(ub >= 1) || ub > 4294967295 || ub !== Math.floor(ub)) { fail(INVALID_ARGUMENT, 'sodium_randombytes_uniform: upper_bound must be a whole number from 1 to 4294967295'); return -1; }
        ok();
        return L._randombytes_uniform(ub >>> 0) >>> 0;
    };
    direct.sodium_randombytes_random = function () {
        if (!isReady('sodium_randombytes_random')) return -1;
        ok();
        return L._randombytes_random() >>> 0;
    };

    // ---- helpers ----
    A.sodium_bin2hex = function (r, q) {
        var fn = 'sodium_bin2hex', d = new Buf(q[0]), off = r.s32(), size = r.s32();
        if (!isReady(fn)) return '';
        var x = inRange(d, off, size, fn, 'data'); if (!x) return '';
        ok();
        return toHex(bytesOf(x));
    };
    A.sodium_hex2bin = function (r, q) {
        var fn = 'sodium_hex2bin', hex = r.str(), out = new Buf(q[0]), off = r.s32();
        if (!isReady(fn)) return errCode;
        if (hex.length % 2 !== 0) return fail(INVALID_ENCODING, fn + ': odd number of hex digits');
        var bin = new Uint8Array(hex.length / 2);
        for (var i = 0; i < hex.length; i++) {
            var c = hex[i], v;
            if (c >= 48 && c <= 57) v = c - 48; else if (c >= 97 && c <= 102) v = c - 87; else if (c >= 65 && c <= 70) v = c - 55;
            else return fail(INVALID_ENCODING, fn + ": not a hex digit: '" + String.fromCharCode(c) + "'");
            if (i % 2 === 0) bin[i >> 1] = v << 4; else bin[i >> 1] |= v;
        }
        var o = outRange(out, off, bin.length, fn, 'out'); if (!o) return errCode;
        writeTo(o, bin);
        ok();
        return bin.length;
    };
    A.sodium_bin2base64 = function (r, q) {
        var fn = 'sodium_bin2base64', d = new Buf(q[0]), off = r.s32(), size = r.s32(), variant = r.s32();
        if (!isReady(fn)) return '';
        if (!validVariant(variant)) return failStr(INVALID_ARGUMENT, fn + ': unknown variant');
        var x = inRange(d, off, size, fn, 'data'); if (!x) return '';
        ok();
        return toB64(bytesOf(x), variant);
    };
    A.sodium_base642bin = function (r, q) {
        var fn = 'sodium_base642bin', text = r.str(), variant = r.s32(), out = new Buf(q[0]), off = r.s32();
        if (!isReady(fn)) return errCode;
        if (!validVariant(variant)) return fail(INVALID_ARGUMENT, fn + ': unknown variant');
        var bin = fromB64(text, variant);
        if (!bin) return fail(INVALID_ENCODING, fn + ': invalid base64 for this variant');
        var o = outRange(out, off, bin.length, fn, 'out'); if (!o) return errCode;
        writeTo(o, bin);
        ok();
        return bin.length;
    };
    A.sodium_base64_decoded_size = function (r) {
        var fn = 'sodium_base64_decoded_size', text = r.str(), variant = r.s32();
        if (!isReady(fn)) return errCode;
        if (!validVariant(variant)) return fail(INVALID_ARGUMENT, fn + ': unknown variant');
        var bin = fromB64(text, variant);
        if (!bin) return fail(INVALID_ENCODING, fn + ': invalid base64 for this variant');
        ok();
        return bin.length;
    };
    // libsodium.js exports none of sodium_memcmp / compare / is_zero / increment / memzero: the same algorithms in JS
    A.sodium_memcmp = function (r, q) {
        var fn = 'sodium_memcmp', a = new Buf(q[0]), ao = r.s32(), b = new Buf(q[1]), bo = r.s32(), size = r.s32();
        if (!isReady(fn)) return 0;
        var ra = inRange(a, ao, size, fn, 'a'); if (!ra) return 0;
        var rb = inRange(b, bo, size, fn, 'b'); if (!rb) return 0;
        var d = 0;
        for (var i = 0; i < size; i++) d |= a.u8[ao + i] ^ b.u8[bo + i];   // constant time
        ok();
        return d === 0 ? 1 : 0;
    };
    A.sodium_compare = function (r, q) {
        var fn = 'sodium_compare', a = new Buf(q[0]), ao = r.s32(), b = new Buf(q[1]), bo = r.s32(), size = r.s32();
        if (!isReady(fn)) return -2;
        var ra = inRange(a, ao, size, fn, 'a'); if (!ra) return -2;
        var rb = inRange(b, bo, size, fn, 'b'); if (!rb) return -2;
        // libsodium's sodium_compare: little-endian numbers, constant time
        var gt = 0, eq = 1;
        for (var i = size - 1; i >= 0; i--) {
            var x1 = a.u8[ao + i], x2 = b.u8[bo + i];
            gt |= ((x2 - x1) >> 8) & eq;
            eq &= ((x2 ^ x1) - 1) >> 8;
        }
        ok();
        return (gt + gt + eq) - 1;
    };
    A.sodium_is_zero = function (r, q) {
        var fn = 'sodium_is_zero', d = new Buf(q[0]), off = r.s32(), size = r.s32();
        if (!isReady(fn)) return 0;
        var x = inRange(d, off, size, fn, 'data'); if (!x) return 0;
        var acc = 0;
        for (var i = 0; i < size; i++) acc |= d.u8[off + i];
        ok();
        return acc === 0 ? 1 : 0;
    };
    A.sodium_memzero = function (r, q) {
        var fn = 'sodium_memzero', d = new Buf(q[0]), off = r.s32(), size = r.s32();
        var x = inRange(d, off, size, fn, 'data'); if (!x) return errCode;
        if (size > 0) d.u8.fill(0, off, off + size);
        ok();
        return OK;
    };
    A.sodium_increment = function (r, q) {
        var fn = 'sodium_increment', d = new Buf(q[0]), off = r.s32(), size = r.s32();
        if (!isReady(fn)) return errCode;
        var x = inRange(d, off, size, fn, 'data'); if (!x) return errCode;
        var c = 1;
        for (var i = 0; i < size; i++) { c += d.u8[off + i]; d.u8[off + i] = c & 255; c >>= 8; }
        ok();
        return OK;
    };

    // ---- BLAKE2b ----
    function generichash(fn, d, off, size, key, koff, ksize, out, ooff, hsize) {
        if (!isReady(fn)) return errCode;
        if (!hashSizeOk(hsize, fn)) return errCode;
        var rd = inRange(d, off, size, fn, 'data'); if (!rd) return errCode;
        var rk = null;
        if (key) {
            if (!ghKeyOk(ksize, fn)) return errCode;
            rk = inRange(key, koff, ksize, fn, 'key'); if (!rk) return errCode;
        }
        var ro = outRange(out, ooff, hsize, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var pd = S.bytes(bytesOf(rd)), pk = rk ? S.bytes(bytesOf(rk)) : 0, po = S.alloc(hsize);
            L._crypto_generichash(po, hsize, pd, lo(size), hi(size), pk, rk ? ksize : 0);
            writeTo(ro, S.read(po, hsize));
            ok();
            return hsize;
        }, OUT_OF_MEMORY);
    }
    A.sodium_generichash = function (r, q) {
        var d = new Buf(q[0]), off = r.s32(), size = r.s32(), out = new Buf(q[1]), ooff = r.s32(), hs = r.s32();
        return generichash('sodium_generichash', d, off, size, null, 0, 0, out, ooff, hs);
    };
    A.sodium_generichash_keyed = function (r, q) {
        var d = new Buf(q[0]), off = r.s32(), size = r.s32(), k = new Buf(q[1]), koff = r.s32(), ks = r.s32(), out = new Buf(q[2]), ooff = r.s32(), hs = r.s32();
        return generichash('sodium_generichash_keyed', d, off, size, k, koff, ks, out, ooff, hs);
    };
    A.sodium_generichash_keygen = function (r, q) { var o = new Buf(q[0]); return keygen(o, r.s32(), GH_KEY, 'sodium_generichash_keygen'); };
    function ghInit(keyBytes, hsize, fn) {
        var s = newState(K_GH, L._crypto_generichash_statebytes() >>> 0, fn); if (!s) return errCode;
        s.outSize = hsize;
        return withScope(fn, function (S) {
            var pk = keyBytes ? S.bytes(keyBytes) : 0;
            L._crypto_generichash_init(s.p, pk, keyBytes ? keyBytes.length : 0, hsize);
            ok();
            return addState(s);
        }, OUT_OF_MEMORY);
    }
    direct.sodium_generichash_init = function (hsize) {
        var fn = 'sodium_generichash_init';
        if (!isReady(fn)) return errCode;
        if (!hashSizeOk(hsize, fn)) return errCode;
        return ghInit(null, hsize, fn);
    };
    A.sodium_generichash_init_keyed = function (r, q) {
        var fn = 'sodium_generichash_init_keyed', k = new Buf(q[0]), koff = r.s32(), ks = r.s32(), hs = r.s32();
        if (!isReady(fn)) return errCode;
        if (!hashSizeOk(hs, fn) || !ghKeyOk(ks, fn)) return errCode;
        var rk = inRange(k, koff, ks, fn, 'key'); if (!rk) return errCode;
        return ghInit(bytesOf(rk), hs, fn);
    };
    A.sodium_hash_update = function (r, q) {
        var fn = 'sodium_hash_update', h = r.s32(), d = new Buf(q[0]), off = r.s32(), size = r.s32();
        if (!isReady(fn)) return errCode;
        var s = getState(h, fn, [K_GH, K_SHA256, K_SHA512, K_HMAC256, K_HMAC512, K_SIGN]); if (!s) return errCode;
        var rd = inRange(d, off, size, fn, 'data'); if (!rd) return errCode;
        return withScope(fn, function (S) {
            var p = S.bytes(bytesOf(rd));
            switch (s.kind) {
                case K_GH: L._crypto_generichash_update(s.p, p, lo(size), hi(size)); break;
                case K_SHA256: L._crypto_hash_sha256_update(s.p, p, lo(size), hi(size)); break;
                case K_SHA512: L._crypto_hash_sha512_update(s.p, p, lo(size), hi(size)); break;
                case K_HMAC256: L._crypto_auth_hmacsha256_update(s.p, p, lo(size), hi(size)); break;
                case K_HMAC512: L._crypto_auth_hmacsha512_update(s.p, p, lo(size), hi(size)); break;
                case K_SIGN: L._crypto_sign_update(s.p, p, lo(size), hi(size)); break;
            }
            ok();
            return OK;
        }, OUT_OF_MEMORY);
    };
    A.sodium_hash_final = function (r, q) {
        var fn = 'sodium_hash_final', h = r.s32(), out = new Buf(q[0]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var s = getState(h, fn, [K_GH, K_SHA256, K_SHA512, K_HMAC256, K_HMAC512]);
        if (!s) {
            if (Object.prototype.hasOwnProperty.call(states, h))
                fail(INVALID_HANDLE, fn + ': handle ' + h + ' is not a hash state (sign states end with sodium_sign_final_create / _verify)');
            return errCode;
        }
        var n = s.kind === K_GH ? s.outSize : (s.kind === K_SHA256 ? SHA256 : (s.kind === K_SHA512 ? SHA512 : (s.kind === K_HMAC256 ? HMAC256 : HMAC512)));
        var ro = outRange(out, ooff, n, fn, 'out'); if (!ro) return errCode;   // the state stays: retry
        return withScope(fn, function (S) {
            var p = S.alloc(n);
            switch (s.kind) {
                case K_GH: L._crypto_generichash_final(s.p, p, n); break;
                case K_SHA256: L._crypto_hash_sha256_final(s.p, p); break;
                case K_SHA512: L._crypto_hash_sha512_final(s.p, p); break;
                case K_HMAC256: L._crypto_auth_hmacsha256_final(s.p, p); break;
                case K_HMAC512: L._crypto_auth_hmacsha512_final(s.p, p); break;
            }
            writeTo(ro, S.read(p, n));
            dropState(h);
            ok();
            return n;
        }, OUT_OF_MEMORY);
    };
    direct.sodium_generichash_string = function (text, hsize) {
        var fn = 'sodium_generichash_string';
        if (!isReady(fn)) return '';
        if (!hashSizeOk(hsize, fn)) return '';
        var t = utf8(text);
        return withScope(fn, function (S) {
            var p = S.bytes(t), o = S.alloc(hsize);
            L._crypto_generichash(o, hsize, p, lo(t.length), hi(t.length), 0, 0);
            ok();
            return toHex(S.read(o, hsize));
        }, '');
    };

    // ---- SHA-2, HMAC, auth, shorthash ----
    function sha(fn, big, d, off, size, out, ooff) {
        if (!isReady(fn)) return errCode;
        var n = big ? SHA512 : SHA256;
        var rd = inRange(d, off, size, fn, 'data'); if (!rd) return errCode;
        var ro = outRange(out, ooff, n, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var p = S.bytes(bytesOf(rd)), o = S.alloc(n);
            if (big) L._crypto_hash_sha512(o, p, lo(size), hi(size)); else L._crypto_hash_sha256(o, p, lo(size), hi(size));
            writeTo(ro, S.read(o, n));
            ok();
            return n;
        }, OUT_OF_MEMORY);
    }
    A.sodium_sha256 = function (r, q) { var d = new Buf(q[0]), off = r.s32(), size = r.s32(), o = new Buf(q[1]); return sha('sodium_sha256', false, d, off, size, o, r.s32()); };
    A.sodium_sha512 = function (r, q) { var d = new Buf(q[0]), off = r.s32(), size = r.s32(), o = new Buf(q[1]); return sha('sodium_sha512', true, d, off, size, o, r.s32()); };
    function shaInit(fn, big) {
        if (!isReady(fn)) return errCode;
        var s = big ? newState(K_SHA512, L._crypto_hash_sha512_statebytes() >>> 0, fn) : newState(K_SHA256, L._crypto_hash_sha256_statebytes() >>> 0, fn);
        if (!s) return errCode;
        if (big) L._crypto_hash_sha512_init(s.p); else L._crypto_hash_sha256_init(s.p);
        ok();
        return addState(s);
    }
    direct.sodium_sha256_init = function () { return shaInit('sodium_sha256_init', false); };
    direct.sodium_sha512_init = function () { return shaInit('sodium_sha512_init', true); };
    function shaString(fn, big, text) {
        if (!isReady(fn)) return '';
        var t = utf8(text), n = big ? SHA512 : SHA256;
        return withScope(fn, function (S) {
            var p = S.bytes(t), o = S.alloc(n);
            if (big) L._crypto_hash_sha512(o, p, lo(t.length), hi(t.length)); else L._crypto_hash_sha256(o, p, lo(t.length), hi(t.length));
            ok();
            return toHex(S.read(o, n));
        }, '');
    }
    direct.sodium_sha256_string = function (t) { return shaString('sodium_sha256_string', false, t); };
    direct.sodium_sha512_string = function (t) { return shaString('sodium_sha512_string', true, t); };

    // HMAC of bytes in the module (any key size, through init / update / final like the native code)
    function hmacRaw(S, big, pd, dn, pk, kn) {
        var st = S.alloc(big ? L._crypto_auth_hmacsha512_statebytes() >>> 0 : L._crypto_auth_hmacsha256_statebytes() >>> 0);
        var o = S.alloc(big ? HMAC512 : HMAC256);
        if (big) { L._crypto_auth_hmacsha512_init(st, pk, kn); L._crypto_auth_hmacsha512_update(st, pd, lo(dn), hi(dn)); L._crypto_auth_hmacsha512_final(st, o); }
        else { L._crypto_auth_hmacsha256_init(st, pk, kn); L._crypto_auth_hmacsha256_update(st, pd, lo(dn), hi(dn)); L._crypto_auth_hmacsha256_final(st, o); }
        return o;
    }
    function hmac(fn, big, r, q) {
        var d = new Buf(q[0]), off = r.s32(), size = r.s32(), k = new Buf(q[1]), koff = r.s32(), ks = r.s32(), out = new Buf(q[2]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var n = big ? HMAC512 : HMAC256;
        var rd = inRange(d, off, size, fn, 'data'); if (!rd) return errCode;
        var rk = inRange(k, koff, ks, fn, 'key'); if (!rk) return errCode;
        var ro = outRange(out, ooff, n, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = hmacRaw(S, big, S.bytes(bytesOf(rd)), size, S.bytes(bytesOf(rk)), ks);
            writeTo(ro, S.read(o, n));
            ok();
            return n;
        }, OUT_OF_MEMORY);
    }
    A.sodium_hmac_sha256 = function (r, q) { return hmac('sodium_hmac_sha256', false, r, q); };
    A.sodium_hmac_sha512 = function (r, q) { return hmac('sodium_hmac_sha512', true, r, q); };
    function hmacVerify(fn, big, r, q) {
        var m = new Buf(q[0]), moff = r.s32(), d = new Buf(q[1]), off = r.s32(), size = r.s32(), k = new Buf(q[2]), koff = r.s32(), ks = r.s32();
        if (!isReady(fn)) return 0;
        var n = big ? HMAC512 : HMAC256;
        var rm = inRange(m, moff, n, fn, 'mac'); if (!rm) return 0;
        var rd = inRange(d, off, size, fn, 'data'); if (!rd) return 0;
        var rk = inRange(k, koff, ks, fn, 'key'); if (!rk) return 0;
        return withScope(fn, function (S) {
            var h = S.read(hmacRaw(S, big, S.bytes(bytesOf(rd)), size, S.bytes(bytesOf(rk)), ks), n), mac = bytesOf(rm), x = 0;
            for (var i = 0; i < n; i++) x |= h[i] ^ mac[i];
            h.fill(0);
            if (x !== 0) return failFalse(VERIFY_FAILED, fn + ': the MAC does not match') ? 1 : 0;
            ok();
            return 1;
        }, 0);
    }
    A.sodium_hmac_sha256_verify = function (r, q) { return hmacVerify('sodium_hmac_sha256_verify', false, r, q); };
    A.sodium_hmac_sha512_verify = function (r, q) { return hmacVerify('sodium_hmac_sha512_verify', true, r, q); };
    function hmacInit(fn, big, r, q) {
        var k = new Buf(q[0]), koff = r.s32(), ks = r.s32();
        if (!isReady(fn)) return errCode;
        var rk = inRange(k, koff, ks, fn, 'key'); if (!rk) return errCode;
        var s = big ? newState(K_HMAC512, L._crypto_auth_hmacsha512_statebytes() >>> 0, fn) : newState(K_HMAC256, L._crypto_auth_hmacsha256_statebytes() >>> 0, fn);
        if (!s) return errCode;
        return withScope(fn, function (S) {
            var pk = S.bytes(bytesOf(rk));
            if (big) L._crypto_auth_hmacsha512_init(s.p, pk, ks); else L._crypto_auth_hmacsha256_init(s.p, pk, ks);
            ok();
            return addState(s);
        }, OUT_OF_MEMORY);
    }
    A.sodium_hmac_sha256_init = function (r, q) { return hmacInit('sodium_hmac_sha256_init', false, r, q); };
    A.sodium_hmac_sha512_init = function (r, q) { return hmacInit('sodium_hmac_sha512_init', true, r, q); };
    direct.sodium_hmac_sha256_string = function (text, key) {
        var fn = 'sodium_hmac_sha256_string';
        if (!isReady(fn)) return '';
        var t = utf8(text), k = utf8(key);
        return withScope(fn, function (S) {
            var o = hmacRaw(S, false, S.bytes(t), t.length, S.bytes(k), k.length);
            ok();
            return toHex(S.read(o, HMAC256));
        }, '');
    };
    A.sodium_auth = function (r, q) {
        var fn = 'sodium_auth', d = new Buf(q[0]), off = r.s32(), size = r.s32(), k = new Buf(q[1]), koff = r.s32(), out = new Buf(q[2]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var rd = inRange(d, off, size, fn, 'data'); if (!rd) return errCode;
        var rk = inRange(k, koff, AUTH_KEY, fn, 'key'); if (!rk) return errCode;
        var ro = outRange(out, ooff, AUTH_BYTES, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(AUTH_BYTES);
            L._crypto_auth(o, S.bytes(bytesOf(rd)), lo(size), hi(size), S.bytes(bytesOf(rk)));
            writeTo(ro, S.read(o, AUTH_BYTES));
            ok();
            return AUTH_BYTES;
        }, OUT_OF_MEMORY);
    };
    A.sodium_auth_verify = function (r, q) {
        var fn = 'sodium_auth_verify', m = new Buf(q[0]), moff = r.s32(), d = new Buf(q[1]), off = r.s32(), size = r.s32(), k = new Buf(q[2]), koff = r.s32();
        if (!isReady(fn)) return 0;
        var rm = inRange(m, moff, AUTH_BYTES, fn, 'mac'); if (!rm) return 0;
        var rd = inRange(d, off, size, fn, 'data'); if (!rd) return 0;
        var rk = inRange(k, koff, AUTH_KEY, fn, 'key'); if (!rk) return 0;
        return withScope(fn, function (S) {
            if (L._crypto_auth_verify(S.bytes(bytesOf(rm)), S.bytes(bytesOf(rd)), lo(size), hi(size), S.bytes(bytesOf(rk))) !== 0) {
                fail(VERIFY_FAILED, fn + ': the MAC does not match');
                return 0;
            }
            ok();
            return 1;
        }, 0);
    };
    A.sodium_auth_keygen = function (r, q) { var o = new Buf(q[0]); return keygen(o, r.s32(), AUTH_KEY, 'sodium_auth_keygen'); };
    A.sodium_shorthash = function (r, q) {
        var fn = 'sodium_shorthash', d = new Buf(q[0]), off = r.s32(), size = r.s32(), k = new Buf(q[1]), koff = r.s32(), out = new Buf(q[2]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var rd = inRange(d, off, size, fn, 'data'); if (!rd) return errCode;
        var rk = inRange(k, koff, SHORTHASH_KEY, fn, 'key'); if (!rk) return errCode;
        var ro = outRange(out, ooff, SHORTHASH_BYTES, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(SHORTHASH_BYTES);
            L._crypto_shorthash(o, S.bytes(bytesOf(rd)), lo(size), hi(size), S.bytes(bytesOf(rk)));
            writeTo(ro, S.read(o, SHORTHASH_BYTES));
            ok();
            return SHORTHASH_BYTES;
        }, OUT_OF_MEMORY);
    };

    // ---- password hashing ----
    function pwhashStr(S, pw, ops, mem) {       // the hash string, or null when Argon2 could not get its memory
        var out = S.alloc(PWHASH_STRBYTES), p = S.bytes(pw);
        if (L._crypto_pwhash_str(out, p, lo(pw.length), hi(pw.length), lo(ops), hi(ops), mem >>> 0) !== 0) return null;
        return L.UTF8ToString(out);
    }
    function pwhashVerify(S, hash, pw) {
        return L._crypto_pwhash_str_verify(S.cstr(utf8(hash)), S.bytes(pw), lo(pw.length), hi(pw.length)) === 0;
    }
    direct.sodium_pwhash_str = function (password, ops, mem) {
        var fn = 'sodium_pwhash_str';
        if (!isReady(fn)) return '';
        if (!pwLimits(ops, mem, fn)) return '';
        var pw = utf8(password);
        try {
            return withScope(fn, function (S) {
                var h = pwhashStr(S, pw, ops, mem);
                if (h === null) return failStr(OUT_OF_MEMORY, fn + ': could not get ' + mem + ' bytes for Argon2');
                ok();
                return h;
            }, '');
        } finally { pw.fill(0); }
    };
    direct.sodium_pwhash_str_verify = function (hash, password) {
        var fn = 'sodium_pwhash_str_verify';
        if (!isReady(fn)) return 0;
        hash = String(hash);
        if (!looksLikePwhash(hash)) { fail(INVALID_ENCODING, fn + ': not an Argon2 hash string'); return 0; }
        var pw = utf8(password);
        try {
            return withScope(fn, function (S) {
                if (!pwhashVerify(S, hash, pw)) { fail(VERIFY_FAILED, fn + ': the password does not match'); return 0; }
                ok();
                return 1;
            }, 0);
        } finally { pw.fill(0); }
    };
    direct.sodium_pwhash_str_needs_rehash = function (hash, ops, mem) {
        var fn = 'sodium_pwhash_str_needs_rehash';
        if (!isReady(fn)) return -1;
        if (!pwLimits(ops, mem, fn)) return -1;
        hash = String(hash);
        if (!looksLikePwhash(hash)) { fail(INVALID_ENCODING, fn + ': not an Argon2 hash string'); return -1; }
        return withScope(fn, function (S) {
            var res = L._crypto_pwhash_str_needs_rehash(S.cstr(utf8(hash)), lo(ops), hi(ops), mem >>> 0);
            if (res < 0) { fail(INVALID_ENCODING, fn + ': not a valid Argon2id hash string'); return -1; }
            ok();
            return res;
        }, -1);
    };

    var jobs = 0, nextRequest = 1;
    function newRequest() {
        var r = nextRequest++;
        if (r <= 0 || r >= 2147483646) { nextRequest = 2; r = 1; }
        return r;
    }
    function pwResult(request, err, msg) { return { request: request, success: err === OK, error: err, message: msg, hash: '', valid: false }; }
    // the work runs on a later browser task (no threads on the web), the callback on a later step
    function later(f) { if (typeof setTimeout === 'function') setTimeout(f, 0); else f(); }

    A.sodium_pwhash_str_async = function (r) {
        var fn = 'sodium_pwhash_str_async', pw = r.str(), ops = r.f64(), mem = r.f64(), cb = new GMFunction(r.u64());
        var request = newRequest(), err = OK;
        if (!isReady(fn) || !pwLimits(ops, mem, fn)) err = errCode;
        else if (jobs >= MAX_PWHASH_JOBS) err = fail(BUSY, fn + ': 16 password hashes are already running');
        if (err !== OK) { cb.call(CODEC_PWHASH, encodePwhash, pwResult(request, err, errMsg)); pw.fill(0); return err; }
        jobs++;
        var gen = generation;
        later(function () {
            var res;
            var S = new Scope();
            try {
                var h = pwhashStr(S, pw, ops, mem);
                if (h !== null) { res = pwResult(request, OK, ''); res.hash = h; }
                else res = pwResult(request, OUT_OF_MEMORY, fn + ': could not get ' + mem + ' bytes for Argon2');
            }
            catch (e) { res = pwResult(request, e instanceof OomError ? OUT_OF_MEMORY : FAILED, fn + ': ' + (e && e.message ? e.message : e)); }
            finally { S.done(); pw.fill(0); }
            if (generation === gen) cb.call(CODEC_PWHASH, encodePwhash, res);
            jobs--;
        });
        ok();
        return request;
    };
    A.sodium_pwhash_str_verify_async = function (r) {
        var fn = 'sodium_pwhash_str_verify_async', hash = fromUtf8(r.str()), pw = r.str(), cb = new GMFunction(r.u64());
        var request = newRequest(), err = OK;
        if (!isReady(fn)) err = errCode;
        else if (!looksLikePwhash(hash)) err = fail(INVALID_ENCODING, fn + ': not an Argon2 hash string');
        else if (jobs >= MAX_PWHASH_JOBS) err = fail(BUSY, fn + ': 16 password hashes are already running');
        if (err !== OK) { cb.call(CODEC_PWHASH, encodePwhash, pwResult(request, err, errMsg)); pw.fill(0); return err; }
        jobs++;
        var gen = generation;
        later(function () {
            var res = pwResult(request, OK, '');
            var S = new Scope();
            try { res.valid = pwhashVerify(S, hash, pw); if (!res.valid) res.message = 'the password does not match'; }
            catch (e) { res = pwResult(request, e instanceof OomError ? OUT_OF_MEMORY : FAILED, fn + ': ' + (e && e.message ? e.message : e)); }
            finally { S.done(); pw.fill(0); }
            if (generation === gen) cb.call(CODEC_PWHASH, encodePwhash, res);
            jobs--;
        });
        ok();
        return request;
    };
    A.sodium_pwhash = function (r, q) {
        var fn = 'sodium_pwhash', out = new Buf(q[0]), ooff = r.s32(), ks = r.s32(), pw = r.str(), salt = new Buf(q[1]), soff = r.s32(),
            ops = r.f64(), mem = r.f64(), alg = r.s32();
        try {
            if (!isReady(fn)) return errCode;
            if (alg !== 1 && alg !== 2) return fail(INVALID_ARGUMENT, fn + ': unknown algorithm');
            if (ks < PWHASH_BYTES_MIN) return fail(INVALID_ARGUMENT, fn + ': key_size must be 16 or more');
            if (alg === 1 && ops < 3) return fail(INVALID_ARGUMENT, fn + ': Argon2i needs opslimit 3 or more');
            if (!pwLimits(ops, mem, fn)) return errCode;
            var rs = inRange(salt, soff, PWHASH_SALT, fn, 'salt'); if (!rs) return errCode;
            var ro = outRange(out, ooff, ks, fn, 'out'); if (!ro) return errCode;
            return withScope(fn, function (S) {
                var o = S.alloc(ks);
                if (L._crypto_pwhash(o, lo(ks), hi(ks), S.bytes(pw), lo(pw.length), hi(pw.length), S.bytes(bytesOf(rs)), lo(ops), hi(ops), mem >>> 0, alg) !== 0)
                    return fail(OUT_OF_MEMORY, fn + ': could not get ' + mem + ' bytes for Argon2');
                writeTo(ro, S.read(o, ks));
                ok();
                return ks;
            }, OUT_OF_MEMORY);
        } finally { pw.fill(0); }
    };

    // ---- secretbox ----
    A.sodium_secretbox_keygen = function (r, q) { var o = new Buf(q[0]); return keygen(o, r.s32(), SECRETBOX_KEY, 'sodium_secretbox_keygen'); };
    A.sodium_secretbox_easy = function (r, q) {
        var fn = 'sodium_secretbox_easy', m = new Buf(q[0]), moff = r.s32(), msize = r.s32(), n = new Buf(q[1]), noff = r.s32(), k = new Buf(q[2]), koff = r.s32(),
            out = new Buf(q[3]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var rm = inRange(m, moff, msize, fn, 'msg'); if (!rm) return errCode;
        var rn = inRange(n, noff, SECRETBOX_NONCE, fn, 'nonce'); if (!rn) return errCode;
        var rk = inRange(k, koff, SECRETBOX_KEY, fn, 'key'); if (!rk) return errCode;
        var ro = outRange(out, ooff, msize + SECRETBOX_MAC, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n);
            L._crypto_secretbox_easy(o, S.bytes(bytesOf(rm)), lo(msize), hi(msize), S.bytes(bytesOf(rn)), S.bytes(bytesOf(rk)));
            writeTo(ro, S.read(o, ro.n));
            ok();
            return ro.n;
        }, OUT_OF_MEMORY);
    };
    A.sodium_secretbox_open_easy = function (r, q) {
        var fn = 'sodium_secretbox_open_easy', c = new Buf(q[0]), coff = r.s32(), csize = r.s32(), n = new Buf(q[1]), noff = r.s32(), k = new Buf(q[2]), koff = r.s32(),
            out = new Buf(q[3]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        if (csize < SECRETBOX_MAC) return fail(INVALID_ARGUMENT, fn + ': cipher_size is below 16');
        var rc = inRange(c, coff, csize, fn, 'cipher'); if (!rc) return errCode;
        var rn = inRange(n, noff, SECRETBOX_NONCE, fn, 'nonce'); if (!rn) return errCode;
        var rk = inRange(k, koff, SECRETBOX_KEY, fn, 'key'); if (!rk) return errCode;
        var ro = outRange(out, ooff, csize - SECRETBOX_MAC, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n);
            if (L._crypto_secretbox_open_easy(o, S.bytes(bytesOf(rc)), lo(csize), hi(csize), S.bytes(bytesOf(rn)), S.bytes(bytesOf(rk))) !== 0)
                return fail(VERIFY_FAILED, fn + ': wrong key or nonce, or the data was changed');
            writeTo(ro, S.read(o, ro.n));
            ok();
            return ro.n;
        }, OUT_OF_MEMORY);
    };
    A.sodium_secretbox_encrypt_string = function (r, q) {
        var fn = 'sodium_secretbox_encrypt_string', text = r.str(), k = new Buf(q[0]), koff = r.s32();
        if (!isReady(fn)) return '';
        var rk = inRange(k, koff, SECRETBOX_KEY, fn, 'key'); if (!rk) return '';
        return withScope(fn, function (S) {
            var total = SECRETBOX_NONCE + SECRETBOX_MAC + text.length, box = S.alloc(total);
            L._randombytes_buf(box, SECRETBOX_NONCE);
            L._crypto_secretbox_easy(box + SECRETBOX_NONCE, S.bytes(text), lo(text.length), hi(text.length), box, S.bytes(bytesOf(rk)));
            ok();
            return toB64(S.read(box, total), B64_ORIGINAL);
        }, '');
    };
    A.sodium_secretbox_decrypt_string = function (r, q) {
        var fn = 'sodium_secretbox_decrypt_string', text = r.str(), k = new Buf(q[0]), koff = r.s32();
        if (!isReady(fn)) return '';
        var rk = inRange(k, koff, SECRETBOX_KEY, fn, 'key'); if (!rk) return '';
        var box = fromB64(text, B64_ORIGINAL);
        if (!box) return failStr(INVALID_ENCODING, fn + ': not base64');
        if (box.length < SECRETBOX_NONCE + SECRETBOX_MAC) return failStr(INVALID_ENCODING, fn + ': too short');
        return withScope(fn, function (S) {
            var n = box.length - SECRETBOX_NONCE - SECRETBOX_MAC, pb = S.bytes(box), o = S.alloc(n);
            if (L._crypto_secretbox_open_easy(o, pb + SECRETBOX_NONCE, lo(box.length - SECRETBOX_NONCE), 0, pb, S.bytes(bytesOf(rk))) !== 0)
                return failStr(VERIFY_FAILED, fn + ': wrong key, or the data was changed');
            ok();
            return fromUtf8(S.read(o, n));
        }, '');
    };

    // ---- AEAD XChaCha20-Poly1305-IETF ----
    A.sodium_aead_keygen = function (r, q) { var o = new Buf(q[0]); return keygen(o, r.s32(), AEAD_KEY, 'sodium_aead_keygen'); };
    function aeadArgs(r, q) {
        return { b: new Buf(q[0]), off: r.s32(), size: r.s32(), ad: new Buf(q[1]), adoff: r.s32(), adsize: r.s32(), n: new Buf(q[2]), noff: r.s32(),
                 k: new Buf(q[3]), koff: r.s32(), out: new Buf(q[4]), ooff: r.s32() };
    }
    A.sodium_aead_encrypt = function (r, q) {
        var fn = 'sodium_aead_encrypt', a = aeadArgs(r, q);
        if (!isReady(fn)) return errCode;
        var rm = inRange(a.b, a.off, a.size, fn, 'msg'); if (!rm) return errCode;
        var ra = inRange(a.ad, a.adoff, a.adsize, fn, 'ad'); if (!ra) return errCode;
        var rn = inRange(a.n, a.noff, AEAD_NONCE, fn, 'nonce'); if (!rn) return errCode;
        var rk = inRange(a.k, a.koff, AEAD_KEY, fn, 'key'); if (!rk) return errCode;
        var ro = outRange(a.out, a.ooff, a.size + AEAD_TAG, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n), clen = S.alloc(8);
            L._crypto_aead_xchacha20poly1305_ietf_encrypt(o, clen, S.bytes(bytesOf(rm)), lo(a.size), hi(a.size), a.adsize ? S.bytes(bytesOf(ra)) : 0,
                lo(a.adsize), hi(a.adsize), 0, S.bytes(bytesOf(rn)), S.bytes(bytesOf(rk)));
            var n = S.u32(clen);
            writeTo(ro, S.read(o, n));
            ok();
            return n;
        }, OUT_OF_MEMORY);
    };
    A.sodium_aead_decrypt = function (r, q) {
        var fn = 'sodium_aead_decrypt', a = aeadArgs(r, q);
        if (!isReady(fn)) return errCode;
        if (a.size < AEAD_TAG) return fail(INVALID_ARGUMENT, fn + ': cipher_size is below 16');
        var rc = inRange(a.b, a.off, a.size, fn, 'cipher'); if (!rc) return errCode;
        var ra = inRange(a.ad, a.adoff, a.adsize, fn, 'ad'); if (!ra) return errCode;
        var rn = inRange(a.n, a.noff, AEAD_NONCE, fn, 'nonce'); if (!rn) return errCode;
        var rk = inRange(a.k, a.koff, AEAD_KEY, fn, 'key'); if (!rk) return errCode;
        var ro = outRange(a.out, a.ooff, a.size - AEAD_TAG, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n), mlen = S.alloc(8);
            if (L._crypto_aead_xchacha20poly1305_ietf_decrypt(o, mlen, 0, S.bytes(bytesOf(rc)), lo(a.size), hi(a.size), a.adsize ? S.bytes(bytesOf(ra)) : 0,
                lo(a.adsize), hi(a.adsize), S.bytes(bytesOf(rn)), S.bytes(bytesOf(rk))) !== 0)
                return fail(VERIFY_FAILED, fn + ': wrong key, nonce or additional data, or the data was changed');
            var n = S.u32(mlen);
            writeTo(ro, S.read(o, n));
            ok();
            return n;
        }, OUT_OF_MEMORY);
    };
    A.sodium_aead_encrypt_string = function (r, q) {
        var fn = 'sodium_aead_encrypt_string', text = r.str(), ad = r.str(), k = new Buf(q[0]), koff = r.s32();
        if (!isReady(fn)) return '';
        var rk = inRange(k, koff, AEAD_KEY, fn, 'key'); if (!rk) return '';
        return withScope(fn, function (S) {
            var total = AEAD_NONCE + AEAD_TAG + text.length, box = S.alloc(total), clen = S.alloc(8);
            L._randombytes_buf(box, AEAD_NONCE);
            L._crypto_aead_xchacha20poly1305_ietf_encrypt(box + AEAD_NONCE, clen, S.bytes(text), lo(text.length), hi(text.length), S.bytes(ad), lo(ad.length), hi(ad.length),
                0, box, S.bytes(bytesOf(rk)));
            ok();
            return toB64(S.read(box, total), B64_ORIGINAL);
        }, '');
    };
    A.sodium_aead_decrypt_string = function (r, q) {
        var fn = 'sodium_aead_decrypt_string', text = r.str(), ad = r.str(), k = new Buf(q[0]), koff = r.s32();
        if (!isReady(fn)) return '';
        var rk = inRange(k, koff, AEAD_KEY, fn, 'key'); if (!rk) return '';
        var box = fromB64(text, B64_ORIGINAL);
        if (!box) return failStr(INVALID_ENCODING, fn + ': not base64');
        if (box.length < AEAD_NONCE + AEAD_TAG) return failStr(INVALID_ENCODING, fn + ': too short');
        return withScope(fn, function (S) {
            var n = box.length - AEAD_NONCE - AEAD_TAG, pb = S.bytes(box), o = S.alloc(n), mlen = S.alloc(8);
            if (L._crypto_aead_xchacha20poly1305_ietf_decrypt(o, mlen, 0, pb + AEAD_NONCE, lo(box.length - AEAD_NONCE), 0, S.bytes(ad), lo(ad.length), hi(ad.length),
                pb, S.bytes(bytesOf(rk))) !== 0)
                return failStr(VERIFY_FAILED, fn + ': wrong key or additional data, or the data was changed');
            ok();
            return fromUtf8(S.read(o, n));
        }, '');
    };

    // ---- key pairs (0 box, 1 sign, 2 kx) ----
    function keypair(which, r, q, seeded, fn) {
        var pk = new Buf(q[0]), pkoff = r.s32(), sk = new Buf(q[1]), skoff = r.s32();
        var seed = seeded ? new Buf(q[2]) : null, seedoff = seeded ? r.s32() : 0;
        if (!isReady(fn)) return errCode;
        var pkn = which === 1 ? SIGN_PK : 32, skn = which === 1 ? SIGN_SK : 32;
        var rp = outRange(pk, pkoff, pkn, fn, 'public_key'); if (!rp) return errCode;
        var rs = outRange(sk, skoff, skn, fn, 'secret_key'); if (!rs) return errCode;
        if (overlaps(rp, rs)) return fail(INVALID_ARGUMENT, fn + ': public_key and secret_key overlap');
        var rd = null;
        if (seeded) { rd = inRange(seed, seedoff, 32, fn, 'seed'); if (!rd) return errCode; }
        return withScope(fn, function (S) {
            var p = S.alloc(pkn), s = S.alloc(skn), sd = rd ? S.bytes(bytesOf(rd)) : 0;
            if (which === 0) { if (rd) L._crypto_box_seed_keypair(p, s, sd); else L._crypto_box_keypair(p, s); }
            else if (which === 1) { if (rd) L._crypto_sign_seed_keypair(p, s, sd); else L._crypto_sign_keypair(p, s); }
            else { if (rd) L._crypto_kx_seed_keypair(p, s, sd); else L._crypto_kx_keypair(p, s); }
            writeTo(rp, S.read(p, pkn));
            writeTo(rs, S.read(s, skn));
            ok();
            return OK;
        }, OUT_OF_MEMORY);
    }

    // ---- box ----
    A.sodium_box_keypair = function (r, q) { return keypair(0, r, q, false, 'sodium_box_keypair'); };
    A.sodium_box_seed_keypair = function (r, q) { return keypair(0, r, q, true, 'sodium_box_seed_keypair'); };
    A.sodium_box_public_from_secret = function (r, q) {
        var fn = 'sodium_box_public_from_secret', sk = new Buf(q[0]), skoff = r.s32(), out = new Buf(q[1]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var rs = inRange(sk, skoff, BOX_SK, fn, 'secret_key'); if (!rs) return errCode;
        var ro = outRange(out, ooff, BOX_PK, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(BOX_PK);
            if (L._crypto_scalarmult_base(o, S.bytes(bytesOf(rs))) !== 0) return fail(FAILED, fn + ': not a usable secret key');
            writeTo(ro, S.read(o, BOX_PK));
            ok();
            return BOX_PK;
        }, OUT_OF_MEMORY);
    };
    function boxArgs(r, q) {
        return { b: new Buf(q[0]), off: r.s32(), size: r.s32(), n: new Buf(q[1]), noff: r.s32(), pk: new Buf(q[2]), pkoff: r.s32(), sk: new Buf(q[3]), skoff: r.s32(),
                 out: new Buf(q[4]), ooff: r.s32() };
    }
    A.sodium_box_easy = function (r, q) {
        var fn = 'sodium_box_easy', a = boxArgs(r, q);
        if (!isReady(fn)) return errCode;
        var rm = inRange(a.b, a.off, a.size, fn, 'msg'); if (!rm) return errCode;
        var rn = inRange(a.n, a.noff, BOX_NONCE, fn, 'nonce'); if (!rn) return errCode;
        var rp = inRange(a.pk, a.pkoff, BOX_PK, fn, 'public_key'); if (!rp) return errCode;
        var rs = inRange(a.sk, a.skoff, BOX_SK, fn, 'secret_key'); if (!rs) return errCode;
        var ro = outRange(a.out, a.ooff, a.size + BOX_MAC, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n);
            if (L._crypto_box_easy(o, S.bytes(bytesOf(rm)), lo(a.size), hi(a.size), S.bytes(bytesOf(rn)), S.bytes(bytesOf(rp)), S.bytes(bytesOf(rs))) !== 0)
                return fail(FAILED, fn + ': the public key is not acceptable');
            writeTo(ro, S.read(o, ro.n));
            ok();
            return ro.n;
        }, OUT_OF_MEMORY);
    };
    A.sodium_box_open_easy = function (r, q) {
        var fn = 'sodium_box_open_easy', a = boxArgs(r, q);
        if (!isReady(fn)) return errCode;
        if (a.size < BOX_MAC) return fail(INVALID_ARGUMENT, fn + ': cipher_size is below 16');
        var rc = inRange(a.b, a.off, a.size, fn, 'cipher'); if (!rc) return errCode;
        var rn = inRange(a.n, a.noff, BOX_NONCE, fn, 'nonce'); if (!rn) return errCode;
        var rp = inRange(a.pk, a.pkoff, BOX_PK, fn, 'public_key'); if (!rp) return errCode;
        var rs = inRange(a.sk, a.skoff, BOX_SK, fn, 'secret_key'); if (!rs) return errCode;
        var ro = outRange(a.out, a.ooff, a.size - BOX_MAC, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n);
            if (L._crypto_box_open_easy(o, S.bytes(bytesOf(rc)), lo(a.size), hi(a.size), S.bytes(bytesOf(rn)), S.bytes(bytesOf(rp)), S.bytes(bytesOf(rs))) !== 0)
                return fail(VERIFY_FAILED, fn + ': wrong keys or nonce, or the data was changed');
            writeTo(ro, S.read(o, ro.n));
            ok();
            return ro.n;
        }, OUT_OF_MEMORY);
    };
    A.sodium_box_seal = function (r, q) {
        var fn = 'sodium_box_seal', m = new Buf(q[0]), moff = r.s32(), msize = r.s32(), pk = new Buf(q[1]), pkoff = r.s32(), out = new Buf(q[2]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var rm = inRange(m, moff, msize, fn, 'msg'); if (!rm) return errCode;
        var rp = inRange(pk, pkoff, BOX_PK, fn, 'public_key'); if (!rp) return errCode;
        var ro = outRange(out, ooff, msize + BOX_SEAL, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n);
            if (L._crypto_box_seal(o, S.bytes(bytesOf(rm)), lo(msize), hi(msize), S.bytes(bytesOf(rp))) !== 0) return fail(FAILED, fn + ': the public key is not acceptable');
            writeTo(ro, S.read(o, ro.n));
            ok();
            return ro.n;
        }, OUT_OF_MEMORY);
    };
    A.sodium_box_seal_open = function (r, q) {
        var fn = 'sodium_box_seal_open', c = new Buf(q[0]), coff = r.s32(), csize = r.s32(), pk = new Buf(q[1]), pkoff = r.s32(), sk = new Buf(q[2]), skoff = r.s32(),
            out = new Buf(q[3]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        if (csize < BOX_SEAL) return fail(INVALID_ARGUMENT, fn + ': cipher_size is below 48');
        var rc = inRange(c, coff, csize, fn, 'cipher'); if (!rc) return errCode;
        var rp = inRange(pk, pkoff, BOX_PK, fn, 'public_key'); if (!rp) return errCode;
        var rs = inRange(sk, skoff, BOX_SK, fn, 'secret_key'); if (!rs) return errCode;
        var ro = outRange(out, ooff, csize - BOX_SEAL, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n);
            if (L._crypto_box_seal_open(o, S.bytes(bytesOf(rc)), lo(csize), hi(csize), S.bytes(bytesOf(rp)), S.bytes(bytesOf(rs))) !== 0)
                return fail(VERIFY_FAILED, fn + ': wrong key pair, or the data was changed');
            writeTo(ro, S.read(o, ro.n));
            ok();
            return ro.n;
        }, OUT_OF_MEMORY);
    };
    A.sodium_box_seal_string = function (r, q) {
        var fn = 'sodium_box_seal_string', text = r.str(), pk = new Buf(q[0]), pkoff = r.s32();
        if (!isReady(fn)) return '';
        var rp = inRange(pk, pkoff, BOX_PK, fn, 'public_key'); if (!rp) return '';
        return withScope(fn, function (S) {
            var n = BOX_SEAL + text.length, o = S.alloc(n);
            if (L._crypto_box_seal(o, S.bytes(text), lo(text.length), hi(text.length), S.bytes(bytesOf(rp))) !== 0) return failStr(FAILED, fn + ': the public key is not acceptable');
            ok();
            return toB64(S.read(o, n), B64_ORIGINAL);
        }, '');
    };
    A.sodium_box_seal_open_string = function (r, q) {
        var fn = 'sodium_box_seal_open_string', text = r.str(), pk = new Buf(q[0]), pkoff = r.s32(), sk = new Buf(q[1]), skoff = r.s32();
        if (!isReady(fn)) return '';
        var rp = inRange(pk, pkoff, BOX_PK, fn, 'public_key'); if (!rp) return '';
        var rs = inRange(sk, skoff, BOX_SK, fn, 'secret_key'); if (!rs) return '';
        var box = fromB64(text, B64_ORIGINAL);
        if (!box) return failStr(INVALID_ENCODING, fn + ': not base64');
        if (box.length < BOX_SEAL) return failStr(INVALID_ENCODING, fn + ': too short');
        return withScope(fn, function (S) {
            var n = box.length - BOX_SEAL, o = S.alloc(n);
            if (L._crypto_box_seal_open(o, S.bytes(box), lo(box.length), hi(box.length), S.bytes(bytesOf(rp)), S.bytes(bytesOf(rs))) !== 0)
                return failStr(VERIFY_FAILED, fn + ': wrong key pair, or the data was changed');
            ok();
            return fromUtf8(S.read(o, n));
        }, '');
    };

    // ---- signatures ----
    A.sodium_sign_keypair = function (r, q) { return keypair(1, r, q, false, 'sodium_sign_keypair'); };
    A.sodium_sign_seed_keypair = function (r, q) { return keypair(1, r, q, true, 'sodium_sign_seed_keypair'); };
    A.sodium_sign_public_from_secret = function (r, q) {
        var fn = 'sodium_sign_public_from_secret', sk = new Buf(q[0]), skoff = r.s32(), out = new Buf(q[1]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var rs = inRange(sk, skoff, SIGN_SK, fn, 'secret_key'); if (!rs) return errCode;
        var ro = outRange(out, ooff, SIGN_PK, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(SIGN_PK);
            L._crypto_sign_ed25519_sk_to_pk(o, S.bytes(bytesOf(rs)));
            writeTo(ro, S.read(o, SIGN_PK));
            ok();
            return SIGN_PK;
        }, OUT_OF_MEMORY);
    };
    A.sodium_sign = function (r, q) {
        var fn = 'sodium_sign', m = new Buf(q[0]), moff = r.s32(), msize = r.s32(), sk = new Buf(q[1]), skoff = r.s32(), out = new Buf(q[2]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var rm = inRange(m, moff, msize, fn, 'msg'); if (!rm) return errCode;
        var rs = inRange(sk, skoff, SIGN_SK, fn, 'secret_key'); if (!rs) return errCode;
        var ro = outRange(out, ooff, msize + SIGN_BYTES, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n), n = S.alloc(8);
            L._crypto_sign(o, n, S.bytes(bytesOf(rm)), lo(msize), hi(msize), S.bytes(bytesOf(rs)));
            var len = S.u32(n);
            writeTo(ro, S.read(o, len));
            ok();
            return len;
        }, OUT_OF_MEMORY);
    };
    A.sodium_sign_open = function (r, q) {
        var fn = 'sodium_sign_open', sm = new Buf(q[0]), smoff = r.s32(), smsize = r.s32(), pk = new Buf(q[1]), pkoff = r.s32(), out = new Buf(q[2]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        if (smsize < SIGN_BYTES) return fail(INVALID_ARGUMENT, fn + ': signed_size is below 64');
        var rsm = inRange(sm, smoff, smsize, fn, 'signed_msg'); if (!rsm) return errCode;
        var rp = inRange(pk, pkoff, SIGN_PK, fn, 'public_key'); if (!rp) return errCode;
        var ro = outRange(out, ooff, smsize - SIGN_BYTES, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n), n = S.alloc(8);
            if (L._crypto_sign_open(o, n, S.bytes(bytesOf(rsm)), lo(smsize), hi(smsize), S.bytes(bytesOf(rp))) !== 0)
                return fail(VERIFY_FAILED, fn + ': the signature is not valid');
            var len = S.u32(n);
            writeTo(ro, S.read(o, len));
            ok();
            return len;
        }, OUT_OF_MEMORY);
    };
    A.sodium_sign_detached = function (r, q) {
        var fn = 'sodium_sign_detached', m = new Buf(q[0]), moff = r.s32(), msize = r.s32(), sk = new Buf(q[1]), skoff = r.s32(), out = new Buf(q[2]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var rm = inRange(m, moff, msize, fn, 'msg'); if (!rm) return errCode;
        var rs = inRange(sk, skoff, SIGN_SK, fn, 'secret_key'); if (!rs) return errCode;
        var ro = outRange(out, ooff, SIGN_BYTES, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(SIGN_BYTES);
            L._crypto_sign_detached(o, 0, S.bytes(bytesOf(rm)), lo(msize), hi(msize), S.bytes(bytesOf(rs)));
            writeTo(ro, S.read(o, SIGN_BYTES));
            ok();
            return SIGN_BYTES;
        }, OUT_OF_MEMORY);
    };
    A.sodium_sign_verify_detached = function (r, q) {
        var fn = 'sodium_sign_verify_detached', sg = new Buf(q[0]), sgoff = r.s32(), m = new Buf(q[1]), moff = r.s32(), msize = r.s32(), pk = new Buf(q[2]), pkoff = r.s32();
        if (!isReady(fn)) return 0;
        var rg = inRange(sg, sgoff, SIGN_BYTES, fn, 'signature'); if (!rg) return 0;
        var rm = inRange(m, moff, msize, fn, 'msg'); if (!rm) return 0;
        var rp = inRange(pk, pkoff, SIGN_PK, fn, 'public_key'); if (!rp) return 0;
        return withScope(fn, function (S) {
            if (L._crypto_sign_verify_detached(S.bytes(bytesOf(rg)), S.bytes(bytesOf(rm)), lo(msize), hi(msize), S.bytes(bytesOf(rp))) !== 0) {
                fail(VERIFY_FAILED, fn + ': the signature is not valid');
                return 0;
            }
            ok();
            return 1;
        }, 0);
    };
    direct.sodium_sign_init = function () {
        var fn = 'sodium_sign_init';
        if (!isReady(fn)) return errCode;
        var s = newState(K_SIGN, L._crypto_sign_statebytes() >>> 0, fn); if (!s) return errCode;
        L._crypto_sign_init(s.p);
        ok();
        return addState(s);
    };
    A.sodium_sign_final_create = function (r, q) {
        var fn = 'sodium_sign_final_create', h = r.s32(), sk = new Buf(q[0]), skoff = r.s32(), out = new Buf(q[1]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var st = getState(h, fn, [K_SIGN]); if (!st) return errCode;
        var rs = inRange(sk, skoff, SIGN_SK, fn, 'secret_key'); if (!rs) return errCode;
        var ro = outRange(out, ooff, SIGN_BYTES, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(SIGN_BYTES);
            L._crypto_sign_final_create(st.p, o, 0, S.bytes(bytesOf(rs)));
            writeTo(ro, S.read(o, SIGN_BYTES));
            dropState(h);
            ok();
            return SIGN_BYTES;
        }, OUT_OF_MEMORY);
    };
    A.sodium_sign_final_verify = function (r, q) {
        var fn = 'sodium_sign_final_verify', h = r.s32(), sg = new Buf(q[0]), sgoff = r.s32(), pk = new Buf(q[1]), pkoff = r.s32();
        if (!isReady(fn)) return 0;
        var st = getState(h, fn, [K_SIGN]); if (!st) return 0;
        var rg = inRange(sg, sgoff, SIGN_BYTES, fn, 'signature'); if (!rg) return 0;
        var rp = inRange(pk, pkoff, SIGN_PK, fn, 'public_key'); if (!rp) return 0;
        return withScope(fn, function (S) {
            var good = L._crypto_sign_final_verify(st.p, S.bytes(bytesOf(rg)), S.bytes(bytesOf(rp))) === 0;
            dropState(h);
            if (!good) { fail(VERIFY_FAILED, fn + ': the signature is not valid'); return 0; }
            ok();
            return 1;
        }, 0);
    };
    A.sodium_sign_string = function (r, q) {
        var fn = 'sodium_sign_string', text = r.str(), sk = new Buf(q[0]), skoff = r.s32();
        if (!isReady(fn)) return '';
        var rs = inRange(sk, skoff, SIGN_SK, fn, 'secret_key'); if (!rs) return '';
        return withScope(fn, function (S) {
            var o = S.alloc(SIGN_BYTES);
            L._crypto_sign_detached(o, 0, S.bytes(text), lo(text.length), hi(text.length), S.bytes(bytesOf(rs)));
            ok();
            return toB64(S.read(o, SIGN_BYTES), B64_ORIGINAL);
        }, '');
    };
    A.sodium_sign_verify_string = function (r, q) {
        var fn = 'sodium_sign_verify_string', sigText = r.str(), text = r.str(), pk = new Buf(q[0]), pkoff = r.s32();
        if (!isReady(fn)) return 0;
        var rp = inRange(pk, pkoff, SIGN_PK, fn, 'public_key'); if (!rp) return 0;
        var sig = fromB64(sigText, B64_ORIGINAL);
        if (!sig || sig.length !== SIGN_BYTES) { fail(INVALID_ENCODING, fn + ': not a base64 signature of 64 bytes'); return 0; }
        return withScope(fn, function (S) {
            if (L._crypto_sign_verify_detached(S.bytes(sig), S.bytes(text), lo(text.length), hi(text.length), S.bytes(bytesOf(rp))) !== 0) {
                fail(VERIFY_FAILED, fn + ': the signature is not valid');
                return 0;
            }
            ok();
            return 1;
        }, 0);
    };

    // ---- key exchange ----
    A.sodium_kx_keypair = function (r, q) { return keypair(2, r, q, false, 'sodium_kx_keypair'); };
    A.sodium_kx_seed_keypair = function (r, q) { return keypair(2, r, q, true, 'sodium_kx_seed_keypair'); };
    function kx(client, r, q, fn) {
        var rx = new Buf(q[0]), rxoff = r.s32(), tx = new Buf(q[1]), txoff = r.s32(), a = new Buf(q[2]), aoff = r.s32(), b = new Buf(q[3]), boff = r.s32(),
            c = new Buf(q[4]), coff = r.s32();
        if (!isReady(fn)) return errCode;
        var rr = outRange(rx, rxoff, KX_SESSION, fn, 'rx'); if (!rr) return errCode;
        var rt = outRange(tx, txoff, KX_SESSION, fn, 'tx'); if (!rt) return errCode;
        var ra = inRange(a, aoff, KX_PK, fn, client ? 'client_public' : 'server_public'); if (!ra) return errCode;
        var rb = inRange(b, boff, KX_SK, fn, client ? 'client_secret' : 'server_secret'); if (!rb) return errCode;
        var rc = inRange(c, coff, KX_PK, fn, client ? 'server_public' : 'client_public'); if (!rc) return errCode;
        if (overlaps(rr, rt)) return fail(INVALID_ARGUMENT, fn + ': rx and tx overlap');
        return withScope(fn, function (S) {
            var pr = S.alloc(KX_SESSION), pt = S.alloc(KX_SESSION), pa = S.bytes(bytesOf(ra)), pb = S.bytes(bytesOf(rb)), pc = S.bytes(bytesOf(rc));
            var res = client ? L._crypto_kx_client_session_keys(pr, pt, pa, pb, pc) : L._crypto_kx_server_session_keys(pr, pt, pa, pb, pc);
            if (res !== 0) return fail(VERIFY_FAILED, fn + ": the other side's public key is not acceptable");
            writeTo(rr, S.read(pr, KX_SESSION));
            writeTo(rt, S.read(pt, KX_SESSION));
            ok();
            return OK;
        }, OUT_OF_MEMORY);
    }
    A.sodium_kx_client_session_keys = function (r, q) { return kx(true, r, q, 'sodium_kx_client_session_keys'); };
    A.sodium_kx_server_session_keys = function (r, q) { return kx(false, r, q, 'sodium_kx_server_session_keys'); };

    // ---- key derivation ----
    A.sodium_kdf_keygen = function (r, q) { var o = new Buf(q[0]); return keygen(o, r.s32(), KDF_KEY, 'sodium_kdf_keygen'); };
    A.sodium_kdf_derive_from_key = function (r, q) {
        var fn = 'sodium_kdf_derive_from_key', out = new Buf(q[0]), ooff = r.s32(), ss = r.s32(), id = r.f64(), ctx = r.str(), k = new Buf(q[1]), koff = r.s32();
        if (!isReady(fn)) return errCode;
        if (ss < KDF_MIN || ss > KDF_MAX) return fail(INVALID_ARGUMENT, fn + ': subkey_size must be 16..64');
        if (!(id >= 0) || id !== Math.floor(id) || id > 9007199254740992) return fail(INVALID_ARGUMENT, fn + ': subkey_id must be a whole number from 0 to 2^53');
        if (ctx.length !== KDF_CONTEXT) return fail(INVALID_ARGUMENT, fn + ': context must be exactly 8 bytes');
        var rk = inRange(k, koff, KDF_KEY, fn, 'key'); if (!rk) return errCode;
        var ro = outRange(out, ooff, ss, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ss);
            L._crypto_kdf_derive_from_key(o, ss, lo(id), hi(id), S.bytes(ctx), S.bytes(bytesOf(rk)));
            writeTo(ro, S.read(o, ss));
            ok();
            return ss;
        }, OUT_OF_MEMORY);
    };

    // ---- secretstream ----
    A.sodium_secretstream_keygen = function (r, q) { var o = new Buf(q[0]); return keygen(o, r.s32(), STREAM_KEY, 'sodium_secretstream_keygen'); };
    A.sodium_secretstream_init_push = function (r, q) {
        var fn = 'sodium_secretstream_init_push', k = new Buf(q[0]), koff = r.s32(), hd = new Buf(q[1]), hoff = r.s32();
        if (!isReady(fn)) return errCode;
        var rk = inRange(k, koff, STREAM_KEY, fn, 'key'); if (!rk) return errCode;
        var rh = outRange(hd, hoff, STREAM_HEADER, fn, 'header'); if (!rh) return errCode;
        var s = newState(K_PUSH, L._crypto_secretstream_xchacha20poly1305_statebytes() >>> 0, fn); if (!s) return errCode;
        return withScope(fn, function (S) {
            var ph = S.alloc(STREAM_HEADER);
            L._crypto_secretstream_xchacha20poly1305_init_push(s.p, ph, S.bytes(bytesOf(rk)));
            writeTo(rh, S.read(ph, STREAM_HEADER));
            ok();
            return addState(s);
        }, OUT_OF_MEMORY);
    };
    A.sodium_secretstream_push = function (r, q) {
        var fn = 'sodium_secretstream_push', h = r.s32(), m = new Buf(q[0]), moff = r.s32(), msize = r.s32(), tag = r.s32(), out = new Buf(q[1]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var st = getState(h, fn, [K_PUSH]); if (!st) return errCode;
        if (tag < 0 || tag > 3) return fail(INVALID_ARGUMENT, fn + ': tag must be a SodiumStreamTag (0..3)');
        var rm = inRange(m, moff, msize, fn, 'msg'); if (!rm) return errCode;
        var ro = outRange(out, ooff, msize + STREAM_ABYTES, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n), n = S.alloc(8);
            L._crypto_secretstream_xchacha20poly1305_push(st.p, o, n, S.bytes(bytesOf(rm)), lo(msize), hi(msize), 0, 0, 0, tag);
            var len = S.u32(n);
            writeTo(ro, S.read(o, len));
            st.lastTag = tag;
            ok();
            return len;
        }, OUT_OF_MEMORY);
    };
    A.sodium_secretstream_init_pull = function (r, q) {
        var fn = 'sodium_secretstream_init_pull', hd = new Buf(q[0]), hoff = r.s32(), k = new Buf(q[1]), koff = r.s32();
        if (!isReady(fn)) return errCode;
        var rh = inRange(hd, hoff, STREAM_HEADER, fn, 'header'); if (!rh) return errCode;
        var rk = inRange(k, koff, STREAM_KEY, fn, 'key'); if (!rk) return errCode;
        var s = newState(K_PULL, L._crypto_secretstream_xchacha20poly1305_statebytes() >>> 0, fn); if (!s) return errCode;
        return withScope(fn, function (S) {
            if (L._crypto_secretstream_xchacha20poly1305_init_pull(s.p, S.bytes(bytesOf(rh)), S.bytes(bytesOf(rk))) !== 0) {
                heap().fill(0, s.p, s.p + s.size); L._free(s.p);
                return fail(INVALID_ENCODING, fn + ': not a valid header');
            }
            s.lastTag = -1;
            ok();
            return addState(s);
        }, OUT_OF_MEMORY);
    };
    A.sodium_secretstream_pull = function (r, q) {
        var fn = 'sodium_secretstream_pull', h = r.s32(), c = new Buf(q[0]), coff = r.s32(), csize = r.s32(), out = new Buf(q[1]), ooff = r.s32();
        if (!isReady(fn)) return errCode;
        var st = getState(h, fn, [K_PULL]); if (!st) return errCode;
        if (csize < STREAM_ABYTES) return fail(INVALID_ARGUMENT, fn + ': cipher_size is below 17');
        var rc = inRange(c, coff, csize, fn, 'cipher'); if (!rc) return errCode;
        var ro = outRange(out, ooff, csize - STREAM_ABYTES, fn, 'out'); if (!ro) return errCode;
        return withScope(fn, function (S) {
            var o = S.alloc(ro.n), n = S.alloc(8), t = S.alloc(1);
            if (L._crypto_secretstream_xchacha20poly1305_pull(st.p, o, n, t, S.bytes(bytesOf(rc)), lo(csize), hi(csize), 0, 0, 0) !== 0)
                return fail(VERIFY_FAILED, fn + ': wrong key, or a changed, missing, reordered or repeated chunk');
            var len = S.u32(n);
            writeTo(ro, S.read(o, len));
            st.lastTag = heap()[t];
            ok();
            return len;
        }, OUT_OF_MEMORY);
    };
    direct.sodium_secretstream_last_tag = function (h) {
        var st = getState(h, 'sodium_secretstream_last_tag', [K_PUSH, K_PULL]);
        if (!st) return errCode;
        ok();
        return st.lastTag;
    };
    direct.sodium_secretstream_rekey = function (h) {
        var fn = 'sodium_secretstream_rekey';
        if (!isReady(fn)) return errCode;
        var st = getState(h, fn, [K_PUSH, K_PULL]); if (!st) return errCode;
        L._crypto_secretstream_xchacha20poly1305_rekey(st.p);
        ok();
        return OK;
    };

    // -----------------------------------------------------------------------------------------------------------------
    // Exports: the extension's external names
    // -----------------------------------------------------------------------------------------------------------------
    var G = (typeof window !== 'undefined') ? window : (typeof globalThis !== 'undefined' ? globalThis : self);
    G.__EXT_NATIVE__GMSodium_queue_buffer = function (addr, size) { bufQueue.push({ addr: addr, size: Number(size) }); return 1; };
    G.__EXT_NATIVE__GMSodium_invocation_handler = function (ab, len) { return invocationHandler(ab, len); };
    Object.keys(direct).forEach(function (name) {
        G['__EXT_NATIVE__' + name] = direct[name];
    });
    Object.keys(A).forEach(function (name) {
        var f = A[name];
        G['__EXT_NATIVE__' + name] = function (ab, len) {
            var q = takeBuffers();
            return f(new Reader(ab, len), q);
        };
    });

    GMSodium_state = { names: Object.keys(direct).concat(Object.keys(A)), states: states, queue: queue, isReady: function () { return ready; } };
})();
