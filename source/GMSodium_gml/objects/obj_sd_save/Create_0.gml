/// Signed (and optionally encrypted) save files.
///
/// Who holds which key:
///  - The "publisher" key pair (Ed25519). Its SECRET key signs saves, level packs, unlock files...: in a real game it
///    stays on your server or build machine, and the game ships only the PUBLIC key, which can check signatures but
///    not make them. This demo makes the pair from a fixed seed so it can play both sides: never do that in a game.
///  - The device key (32 random bytes made on first run, kept in the save folder). Encryption with a key the game
///    holds only stops casual editing: a determined player can read the key from their own device.

#macro SD_SAVE_FILE "gmsodium_demo_save.txt"
#macro SD_DEVICE_KEY_FILE "gmsodium_demo_device.key"

// The publisher's key pair (demo only: from a fixed seed so the "server" side can run here)
var _seed = sodium_buffer_create(SodiumSize.SignSeed);
sodium_hex2bin(sodium_generichash_string("GMSodium demo publisher seed - never do this in a game", 32), _seed, 0);
publisher_pk = sodium_buffer_create(SodiumSize.SignPublicKey);
publisher_sk = sodium_buffer_create(SodiumSize.SignSecretKey);
sodium_sign_seed_keypair(publisher_pk, 0, publisher_sk, 0, _seed, 0);
sodium_buffer_wipe_delete(_seed);

// The device key: random, made once, kept in the save folder. The save key is derived from it, so other uses of the
// device key (settings, a cache) get keys of their own from other ids / contexts.
device_key = file_exists(game_save_id + SD_DEVICE_KEY_FILE) ? buffer_load(game_save_id + SD_DEVICE_KEY_FILE) : -1;
if (device_key < 0 || buffer_get_size(device_key) != SodiumSize.KdfKey)
{
    if (device_key >= 0) buffer_delete(device_key);
    device_key = sodium_buffer_create(SodiumSize.KdfKey);
    sodium_kdf_keygen(device_key, 0);
    buffer_save(device_key, game_save_id + SD_DEVICE_KEY_FILE);
}
save_key = sodium_buffer_create(SodiumSize.SecretboxKey);
sodium_kdf_derive_from_key(save_key, 0, SodiumSize.SecretboxKey, 1, "SaveFile", device_key, 0);

hero = "Ada";
gold = "120";
level = "3";
encrypt = true;
file_text_shown = "";
status = "";
status_ok = true;

/// Writes the save: JSON, signed by the publisher, then encrypted with the save key if `encrypt`
save_game = function()
{
    var _json = json_stringify({ hero: hero, gold: real(string_digits(gold) == "" ? "0" : string_digits(gold)), level: real(string_digits(level) == "" ? "1" : string_digits(level)), version: 1 });
    var _sig = sodium_sign_string(_json, publisher_sk, 0);     // done by the server in a real game
    var _text = "SIG " + _sig + " " + _json;   // one line: base64 has no spaces
    if (encrypt) _text = "ENC " + sodium_secretbox_encrypt_string(_text, save_key, 0);
    var _f = file_text_open_write(game_save_id + SD_SAVE_FILE);
    file_text_write_string(_f, _text);
    file_text_close(_f);
    file_text_shown = _text;
    status = $"Saved ({string_byte_length(_text)} bytes, {encrypt ? "signed and encrypted" : "signed"}).";
    status_ok = true;
    sd_say(status);
};

/// Reads the save back; checks the signature with the PUBLIC key only. Returns true when it is genuine.
load_game = function()
{
    if (!file_exists(game_save_id + SD_SAVE_FILE)) { status = "No save yet: press Save first."; status_ok = false; return false; }
    var _text = "";
    var _f = file_text_open_read(game_save_id + SD_SAVE_FILE);
    _text = file_text_read_string(_f);
    file_text_close(_f);
    file_text_shown = _text;
    if (string_copy(_text, 1, 4) == "ENC ")
    {
        _text = sodium_secretbox_decrypt_string(string_delete(_text, 1, 4), save_key, 0);
        if (_text == "") { status = "REJECTED: the encrypted save was changed or made with another key (" + sd_last() + ")."; status_ok = false; sd_say(status, true); return false; }
    }
    var _nl = string_pos(" ", string_delete(_text, 1, 4)) + 4;   // the space after the signature
    if (string_copy(_text, 1, 4) != "SIG " || _nl == 4) { status = "REJECTED: not a save file."; status_ok = false; sd_say(status, true); return false; }
    var _sig = string_copy(_text, 5, _nl - 5);
    var _json = string_delete(_text, 1, _nl);
    if (!sodium_sign_verify_string(_sig, _json, publisher_pk, 0))
    {
        status = "REJECTED: the signature does not match the data (" + sd_last() + "). Someone edited this save.";
        status_ok = false;
        sd_say(status, true);
        return false;
    }
    var _data = json_parse(_json);
    hero = _data.hero; gold = string(_data.gold); level = string(_data.level);
    status = "Loaded: the signature is valid, the data is exactly what the publisher signed.";
    status_ok = true;
    sd_say(status);
    return true;
};

/// What a cheater does: edits the file (more gold), or flips one character of the encrypted text
cheat = function()
{
    if (!file_exists(game_save_id + SD_SAVE_FILE)) save_game();
    var _f = file_text_open_read(game_save_id + SD_SAVE_FILE);
    var _text = "";
    _text = file_text_read_string(_f);
    file_text_close(_f);
    if (string_copy(_text, 1, 4) == "ENC ")
    {
        var _p = 30;
        var _c = string_char_at(_text, _p);
        _text = string_copy(_text, 1, _p - 1) + ((_c == "A") ? "B" : "A") + string_delete(_text, 1, _p);
        status = "Changed one character of the encrypted save. Press Load.";
    }
    else
    {
        var _g = string_pos("\"gold\":", _text);
        if (_g > 0) _text = string_copy(_text, 1, _g + 6) + "999999" + string_delete(_text, 1, _g + 6 + string_length(string_digits(string_copy(_text, _g + 7, 12))));
        status = "Set gold to 999999 in the save file. Press Load.";
    }
    _f = file_text_open_write(game_save_id + SD_SAVE_FILE);
    file_text_write_string(_f, _text);
    file_text_close(_f);
    file_text_shown = _text;
    status_ok = true;
};
