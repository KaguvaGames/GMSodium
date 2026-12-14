sd_draw_header("Hashes and codecs", "Type any text: its digests, MACs and encodings update as you type.");
var _x = 24, _y = 70;
text = sd_ui_field(_x, _y, 820, "text (hashed as UTF-8)", text, "h_text");
key = sd_ui_field(_x + 840, _y, 390, "key for HMAC", key, "h_key");
_y += 76;
var _b = sodium_buffer_from_string(text), _n = string_byte_length(text);
var _b64 = sodium_bin2base64(_b, 0, _n, SodiumBase64.Original);
var _b64u = sodium_bin2base64(_b, 0, _n, SodiumBase64.UrlSafeNoPadding);
var _hex = sodium_bin2hex(_b, 0, _n);
buffer_delete(_b);
var _sha512 = sodium_sha512_string(text);
_y = sd_ui_rows(_x, _y, [
    ["bytes", string(_n)],
    ["SHA-256", sodium_sha256_string(text)],
    ["SHA-512", string_copy(_sha512, 1, 64)],
    ["", string_copy(_sha512, 65, 64)],
    ["BLAKE2b-256", sodium_generichash_string(text, 32)],
    ["BLAKE2b-128", sodium_generichash_string(text, 16)],
    ["HMAC-SHA-256", sodium_hmac_sha256_string(text, key)],
    ["base64", _b64],
    ["base64 URL-safe", _b64u],
    ["hex", _hex],
    ["random 16 bytes", sodium_bin2hex(rnd, 0, 16)],
], 190, 1030);
if (sd_ui_button(_x, _y + 12, 220, 36, "New random bytes")) sodium_randombytes_buf(rnd, 0, 16);
_y += 64;
_y = sd_ui_para(_x, _y, "SHA-256 / SHA-512 match every other tool. BLAKE2b (sodium_generichash) is faster and has a keyed mode: use it for your own checksums and ids. To prove who made data, use a MAC (sodium_auth, HMAC) when both sides share a key, or a signature (sodium_sign) when only one side may make it. A plain hash proves nothing about who made the data.", 1230);
