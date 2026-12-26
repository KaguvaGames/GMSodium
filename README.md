# GMSodium

Modern cryptography for GameMaker, on [libsodium](https://libsodium.org) 1.0.22. One `sodium_*` API on Windows,
macOS, Linux, Android, iOS and HTML5. In the browser the same libsodium runs as WebAssembly (libsodium.js), so every
platform gives the same bytes for the same input.

What it does: random bytes, hashes (BLAKE2b, SHA-256/512, keyed BLAKE2b, HMAC, SipHash), password hashing (Argon2id),
secret-key encryption (secretbox, AEAD XChaCha20-Poly1305, secretstream), public-key encryption (box, sealed box,
X25519), signatures (Ed25519, attached and detached, streaming), key exchange (kx), key derivation (kdf), hex and
base64, constant-time compare.

## When to use it

**A good choice for:**

- Signed saves and messages, so your game or server notices when somebody changed them.
- Encrypting data with a modern method: 1 MB is locked and opened again in 4.2 ms on our Windows PC.
- Storing password hashes safely, the same way on every platform.

**Better with something else:**

- Finding out if a file was damaged by accident: GameMaker's buffer_md5 or buffer_sha1 is enough, but not for security.
- Stopping a player from cheating on their own device: the key is in the game, so let a server decide what matters.
- Small web games: it adds 407 KB before the first frame, and normal https addresses already protect what you send.

## Status (2026-12-22)

| Platform | Built | Autotest (177 checks + 6 callbacks + every demo page) |
|---|---|---|
| Windows x64 | `GMSodium.dll` 470 KB (VS 2022, runtime 2024.14.4.268) | **PASS** 177/177, async 6/6, demos PASS (Windows PC) |
| macOS | `libGMSodium.dylib` universal x86_64 + arm64, 1.6 MB | **PASS** 177/177, async 6/6, demos PASS (Mac mini) |
| HTML5 | `GMSodium.js` 1.28 MB, **407 KB gzipped** | **PASS** 177/177, async 6/6, demos PASS (headless Edge on Windows) |
| Android | `libGMSodium.so` arm64-v8a 1.28 MB, armeabi-v7a 0.9 MB, x86_64 1.24 MB, 16 KB page aligned | **PASS** 177/177, async 6/6, demos PASS on arm64-v8a (Android 15 emulator, Mac mini); armeabi-v7a and x86_64 never run |
| Pixel 9 (real phone, Android 17) | the same APK, arm64-v8a | **PASS** 177/177, async 6/6, demos PASS (2026-12-22) |
| iOS | `GMSodium.xcframework` (device arm64, simulator arm64 + x86_64) | not run on the simulator: GameMaker 2024.14's runner stops at launch on the iOS 27 simulator ("UIScene life cycle is required") |
| iPhone 13 (real phone) | the same xcframework, device arm64 | **PASS** 177/177 (2026-12-12) |
| Linux x64 | `libGMSodium.so` 1.0 MB, built on Ubuntu 22.04 (needs glibc 2.34) | **PASS** 177/177, async 6/6, demos PASS (Ubuntu 24.04 VM); not run on 22.04 |

Never tried: Android armeabi-v7a and x86_64 libraries, the iOS simulator, Linux on Ubuntu 22.04 itself, the touch
layout in a phone's browser.

The checks include known-answer vectors from RFC 8032 (Ed25519), RFC 7748 (X25519), RFC 4231 (HMAC), FIPS 180
(SHA-2), the XChaCha20-Poly1305 draft, the NaCl secretbox/box vector and libsodium's own tests, plus vectors made by
libsodium.js, Node's OpenSSL and Python's hashlib (`tools/vectors/gen_vectors.js`). Ciphertexts, sealed boxes, password
hashes and secretstreams made by libsodium.js open natively, which checks that web and native agree.

## Speed

Windows PC (Intel Core i7-7700HQ, 2017), VM build, runtime 2024.14.4.268. Median of 7 rounds after a warm-up, keys made at
run time.
Lower is faster. Times include the GML call. GameMaker has no built-in encryption or signing, so only hashing has a
GameMaker column.

| Case | GMSodium | GameMaker |
|---|---|---|
| Encrypt + decrypt a 1 MB save | 4.2 ms (XSalsa20-Poly1305) | no built-in |
| Hash 1 MB | BLAKE2b 1.2 ms, SHA-256 6.4 ms | `buffer_sha1` 5.7 ms, `buffer_md5` 3.8 ms (both broken for security) |
| Sign / verify a 1 KB message | 0.07 ms / 0.17 ms (Ed25519) | no built-in |
| Encrypt + decrypt a 100-byte packet | 0.011 ms (XChaCha20-Poly1305) | no built-in |
| Hash a password | 121 ms (Argon2id, Interactive: slow on purpose) | no built-in |

Repeat it with `GMSODIUM_BENCH=1` (or `-bench`) next to the autotest; on Windows: `tools/windows/sd_task.ps1 -Bench`.
The code is `scr_sd_bench`; its lines start with `BENCH` in the autotest log.

## Quick start

```gml
// Create (once, e.g. in the first room). Native platforms are ready at once; HTML5 compiles WebAssembly first.
sodium_on_ready(function(_r) {
    if (!_r.success) { show_debug_message("no crypto: " + _r.message); exit; }
    global.save_key = sodium_buffer_create(SodiumSize.SecretboxKey);
    sodium_secretbox_keygen(global.save_key, 0);
});

// Strings in, strings out (base64): good for saves, web requests, chat
var _box  = sodium_secretbox_encrypt_string("gold=1200", global.save_key, 0);
var _text = sodium_secretbox_decrypt_string(_box, global.save_key, 0);      // "" and an error if it was changed

// Passwords: never store them, store the Argon2id hash. The _async versions keep the game running.
sodium_pwhash_str_async(_password, SodiumPwhashLimit.OpsInteractive, SodiumPwhashLimit.MemInteractive, function(_r) {
    if (_r.success) account.hash = _r.hash;
});
if (sodium_pwhash_str_verify(account.hash, _typed)) { /* logged in */ }

// Signatures: sign on your server or build machine, verify in the game with the public key only
var _ok = sodium_sign_verify_string(_signature_b64, _json, publisher_public_key, 0);
```

## How the API works

- **Buffers with offset and size.** Byte functions take `(buffer, offset, size)` for each input and `(buffer, offset)`
  for each output; they return the number of bytes written, or a negative `SodiumError`. An output that doesn't fit
  returns `BufferTooSmall` and writes nothing. In-place use (out = in) is safe everywhere.
- **Create buffers with `sodium_buffer_create(size)`** (a zero-filled `buffer_fixed`). Bytes the extension writes do not
  change a GameMaker buffer's "used size", so `buffer_grow` buffers look empty to `buffer_save`, `buffer_copy` and
  friends after a call. Read results with `buffer_read`/`buffer_peek` at the offsets you passed, or use fixed buffers.
  `sodium_buffer_from_string`, `sodium_buffer_to_string` and `sodium_buffer_wipe_delete` (zero, then delete) help.
- **Sizes** are in `SodiumSize` (keys, nonces, MACs, signature and header sizes).
- **Errors:** functions return `SodiumError` codes (`Ok` 0, `VerifyFailed`, `BufferTooSmall`, `InvalidArgument`,
  `InvalidEncoding`, `NotReady`, `Busy`...). `bool` functions return false. `sodium_last_error()` explains the last
  failure in words; `sodium_last_error_code()` gives its code.
- **Streaming states** (`*_init`, `sodium_hash_update`, `sodium_hash_final`, `sodium_sign_init`, secretstream) return a
  handle (1, 2, ...). `final` frees it; `sodium_free(handle)` drops one you abandon. `sodium_handle_count()` finds
  leaks.
- **Callbacks** (`sodium_on_ready`, `sodium_pwhash_*_async`) run on the game thread at the start of a later step, through
  extgen's callback queue. Bind them to a struct (`method(struct, fn)`), not an instance that may be destroyed. At most
  16 password jobs run at once (`Busy` after that).
- **HTML5:** until libsodium.js is ready (usually the first frame), calls return `NotReady`. Start your crypto in
  `sodium_on_ready`. There are no threads in the browser: `_async` password hashing runs on a later browser task and
  still freezes the page for its duration (~0.5 s at Interactive), so hash only on a login, never every frame.
  Use `MemInteractive` (64 MiB) on the web; `Sensitive` (1 GiB) does not fit.

## Functions

| Area | Functions |
|---|---|
| Library | `sodium_init` `sodium_shutdown` `sodium_is_ready` `sodium_on_ready(cb)` `sodium_get_version` `sodium_last_error` `sodium_last_error_code` `sodium_handle_count` `sodium_is_valid` `sodium_free` |
| Random | `sodium_randombytes_buf` `sodium_randombytes_buf_deterministic` (from a 32-byte seed) `sodium_randombytes_uniform(n)` `sodium_randombytes_random` |
| Encoding, memory | `sodium_bin2hex` `sodium_hex2bin` `sodium_bin2base64` `sodium_base642bin` `sodium_base64_decoded_size` (`SodiumBase64` variants) `sodium_memcmp` (constant time) `sodium_compare` `sodium_is_zero` `sodium_memzero` `sodium_increment` (nonce counter) |
| BLAKE2b | `sodium_generichash` `sodium_generichash_keyed` `sodium_generichash_keygen` `sodium_generichash_init` `sodium_generichash_init_keyed` `sodium_generichash_string` |
| SHA-2, MACs | `sodium_sha256` `sodium_sha512` `sodium_sha256_init` `sodium_sha512_init` `sodium_sha256_string` `sodium_sha512_string` `sodium_hmac_sha256` `sodium_hmac_sha512` `sodium_hmac_sha256_verify` `sodium_hmac_sha512_verify` `sodium_hmac_sha256_init` `sodium_hmac_sha512_init` `sodium_hmac_sha256_string` `sodium_auth` `sodium_auth_verify` `sodium_auth_keygen` `sodium_shorthash` (SipHash, for hash tables) |
| Streaming | `sodium_hash_update(handle, ...)` `sodium_hash_final(handle, out, off)` for every hash/HMAC state; `sodium_sign_init` `sodium_sign_final_create` `sodium_sign_final_verify` (Ed25519ph) |
| Passwords | `sodium_pwhash_str` `sodium_pwhash_str_verify` `sodium_pwhash_str_needs_rehash` `sodium_pwhash_str_async` `sodium_pwhash_str_verify_async` `sodium_pwhash` (key from a password + 16-byte salt) |
| Secret key | `sodium_secretbox_keygen` `sodium_secretbox_easy` `sodium_secretbox_open_easy` `sodium_secretbox_encrypt_string` `sodium_secretbox_decrypt_string`; AEAD XChaCha20-Poly1305: `sodium_aead_keygen` `sodium_aead_encrypt` `sodium_aead_decrypt` `sodium_aead_encrypt_string` `sodium_aead_decrypt_string` |
| Public key | `sodium_box_keypair` `sodium_box_seed_keypair` `sodium_box_public_from_secret` `sodium_box_easy` `sodium_box_open_easy` `sodium_box_seal` `sodium_box_seal_open` `sodium_box_seal_string` `sodium_box_seal_open_string` |
| Signatures | `sodium_sign_keypair` `sodium_sign_seed_keypair` `sodium_sign_public_from_secret` `sodium_sign` `sodium_sign_open` `sodium_sign_detached` `sodium_sign_verify_detached` `sodium_sign_string` `sodium_sign_verify_string` |
| Key exchange, derivation | `sodium_kx_keypair` `sodium_kx_seed_keypair` `sodium_kx_client_session_keys` `sodium_kx_server_session_keys` `sodium_kdf_keygen` `sodium_kdf_derive_from_key` (id 0..2^53, 8-byte context) |
| Secretstream | `sodium_secretstream_keygen` `sodium_secretstream_init_push` `sodium_secretstream_push` `sodium_secretstream_init_pull` `sodium_secretstream_pull` `sodium_secretstream_last_tag` `sodium_secretstream_rekey` (`SodiumStreamTag`) |

Every argument is documented in `source/GMSodium_gml/extensions/GMSodium/source/spec.gmidl` (and in the IDE's
autocomplete through `GMSodium_API`).

## Security guidance

- **Never ship a secret key in the game.** Anything inside the build (code, included files, strings) can be read by
  anyone who has the game. Ship only **public** keys. Secret signing keys live on your server or build machine.
- **What a game can and cannot protect.** Encryption and signatures stop other people and casual edits. They do not stop
  the player who owns the device: the game itself must hold a key to read its own save, so a determined player can find
  it. For things that matter (purchases, rankings, multiplayer state), the server decides; the client only asks.
- **Saves:** sign them with a key made on the device (see the demo) or check them on your server. Encrypting a save
  hides it; only a signature or MAC tells you it was changed.
- **Nonces:** never use the same nonce twice with the same key. Random nonces (24 bytes, XChaCha20 / XSalsa20) are safe;
  a counter with `sodium_increment` also works. The `_string` functions choose a random nonce for you.
- **Passwords:** store only `sodium_pwhash_str` hashes (Argon2id, Interactive limits for logins). Check with
  `sodium_pwhash_str_verify`; re-hash when `sodium_pwhash_str_needs_rehash` says so. Hash passwords on the server when
  there is one; a client-side hash is not a substitute for TLS.
- **Network messages:** use `kx` session keys with AEAD and put a sequence number in the additional data to reject
  replays (the network demo). Use TLS (`wss://`, `https://`) as well; GMSodium does not replace it.
- **Secure memory:** GameMaker buffers and strings are ordinary memory: they can be swapped to disk and strings are
  never wiped. Keep keys in buffers, not strings, and destroy them with `sodium_buffer_wipe_delete` (zero, then
  delete). Inside the extension every temporary copy is wiped. `sodium_malloc`-style guarded memory is not exposed
  because GML can't use it without copying.
- **Compare secrets** (MACs, tokens) with `sodium_memcmp` or the `_verify` functions, never `==` on strings.
- **Randomness:** `sodium_randombytes_*` comes from the OS (or `crypto.getRandomValues` in the browser). GameMaker's
  `random()` is not for keys.

## Demo

`source/GMSodium_gml/GMSodium.yyp`, five pages:

- **Signed saves:** the save is JSON signed with Ed25519 and optionally encrypted (secretbox with a `kdf` subkey).
  Change one character with "Cheat" and the load is refused.
- **Encrypted network messages:** a client and a server do key exchange, then send AEAD packets
  `[u32 seq][24 nonce][ciphertext + tag]`. Tampered and replayed packets are rejected.
- **Password hashing:** Argon2id hash and verify through the async functions, with timings and `needs_rehash`.
- **Hashes:** BLAKE2b, SHA-256, SHA-512 and HMAC of typed text.
- **Self-test:** every check, on screen.

Run the autotest with the `Autotest` config, the `-autotest` argument or the `GMSODIUM_AUTOTEST=1` environment
variable: it runs every check, visits every page, writes `gmsodium_autotest_log.txt` in the save folder (and `GMSD:`
lines to the debug output / browser console) and ends with `done RESULT=PASS`. Scripts: `tools/windows/sd_task.ps1`
(Windows), `tools/mac/sd_run_mac.sh`, `tools/mac/sd_ios_sim.sh`, `tools/windows/sd_apk.ps1 -Autotest` + `tools/mac/sd_run_emu.sh`, `tools/windows/sd_run_pixel.sh` (a real Android phone over adb)
(Android emulator), `tools/web/run_web.sh` (laptop, headless Edge).

## Web size

`GMSodium.js` is libsodium.js 0.8.4's `libsodium-sumo.js` (WebAssembly embedded as base64, with an asm.js fallback)
plus GMSodium's 83 KB layer: 1.28 MB, 407 KB gzipped, loaded before the first frame. The sumo build is needed for Argon2,
`kdf`, Ed25519ph, SipHash and secretstream; the smaller standard build lacks some of them. The `libsodium-wrappers`
package is not used.

## Building

Generated with [extgen](https://github.com/YoYoGames/GM-ExtensionGenerator) from
`source/GMSodium_gml/extensions/GMSodium/source/spec.gmidl`. Hand written: `spec.gmidl`, `src/native`
(GMSodium_native.cpp), `web/GMSodium_web.js`, `scripts/GMSodium_tools` and `third_party/CMakeLists.txt`. Everything
else (`code_gen/`, `GMSodium_API`, `ExtensionCore_api`, the function list in `GMSodium.yy`, CMake) is regenerated by
`extgen --config config.json`. After extgen:

1. `perl tools/patch_extcore_web.pl source/GMSodium_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml`
   (extgen's ExtensionCore gives every HTML5 callback the same handle).
2. Check `GMSodium.yy` still lists `GMSodium.js` as a ProxyFile with TargetMask 5.
3. `bash tools/web/build_js.sh` after changing `GMSodium_web.js`.

libsodium 1.0.22 is vendored in `third_party/libsodium` and compiled by CMake (no configure step).
From `source/GMSodium_gml/extensions/GMSodium/source`:

| Target | Command | Output |
|---|---|---|
| Windows | `cmake --preset win-x64-release` then `cmake --build --preset win-x64-release` | `GMSodium.dll` |
| macOS | `cmake --preset macos-release` then `cmake --build --preset macos-release` | `libGMSodium.dylib` (universal) |
| Linux | `cmake --preset linux-clang-x64-release` then `cmake --build --preset linux-clang-x64-release` | `libGMSodium.so` |
| Android | `cmake --preset android-<abi>-release` then `cmake --build --preset android-<abi>-release` (ANDROID_NDK set; `tools/windows/sd_android.ps1` does all three ABIs) | `AndroidSource/libs/<abi>/libGMSodium.so` |
| iOS | `cmake --preset ios-xcframework-native-release` then `cmake --build --preset ios-xcframework-native-release --target package_ios_xcframework` | `iOSSourceFromMac/GMSodium.zip` |
| HTML5 | `bash tools/web/build_js.sh` | `GMSodium.js` |

The built binaries are git-ignored; build them on each machine (they are in the working copy now).

## Support

GMSodium is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMSodium: free to use, also in games you sell. Your game's credits must say "Uses GMSodium by Kaguva Games". See [LICENSE](LICENSE).
libsodium: ISC, (c) Frank Denis (`third_party/libsodium/LICENSE`). libsodium.js: ISC,
(c) Ahmad Ben Mrad, Frank Denis, Ryan Lester (`third_party/libsodium.js/LICENSE`, also at the top of `GMSodium.js`).
