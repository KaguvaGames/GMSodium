// GMSodium helpers written in GML. Part of the extension: copy this script with GMSodium_API and ExtensionCore_api.
//
// Buffers: GMSodium writes straight into a buffer's memory, which does not move GameMaker's "used size" of the
// buffer. buffer_copy, buffer_save, buffer_base64_encode, buffer_md5... only see the used size, so make output buffers
// with sodium_buffer_create (filled with zeros: the used size is the whole size from the start).

/// @func sodium_buffer_create(size)
/// @desc A fixed buffer of `size` bytes, filled with zeros, ready to receive GMSodium output.
/// @param {Real} size bytes (keys: SodiumSize.SecretboxKey...; ciphertexts: message size + the Mac/Tag/Seal size)
/// @returns {Id.Buffer}
function sodium_buffer_create(_size)
{
    var _b = buffer_create(max(1, _size), buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u8, 0, max(1, _size));
    return _b;
}

/// @func sodium_buffer_from_string(text)
/// @desc A new buffer holding the UTF-8 bytes of `text` (no terminating zero). Its size is the byte count.
/// @param {String} text
/// @returns {Id.Buffer}
function sodium_buffer_from_string(_text)
{
    var _n = string_byte_length(_text);
    var _b = sodium_buffer_create(_n);
    if (_n > 0) buffer_write(_b, buffer_text, _text);
    buffer_seek(_b, buffer_seek_start, 0);
    return _b;
}

/// @func sodium_buffer_to_string(buffer, offset, size)
/// @desc The `size` bytes at `offset` read as UTF-8 text (works on bytes written by the extension too).
/// @param {Id.Buffer} buffer
/// @param {Real} offset
/// @param {Real} size
/// @returns {String}
function sodium_buffer_to_string(_buffer, _offset, _size)
{
    if (_size <= 0) return "";
    var _t = buffer_create(_size + 1, buffer_fixed, 1);
    for (var _i = 0; _i < _size; _i++) buffer_poke(_t, _i, buffer_u8, buffer_peek(_buffer, _offset + _i, buffer_u8));
    buffer_poke(_t, _size, buffer_u8, 0);
    var _s = buffer_peek(_t, 0, buffer_string);
    buffer_delete(_t);
    return _s;
}

/// @func sodium_buffer_wipe_delete(buffer)
/// @desc Overwrites a buffer with zeros (sodium_memzero) and deletes it: for buffers that held keys or plain text.
/// @param {Id.Buffer} buffer
function sodium_buffer_wipe_delete(_buffer)
{
    if (!buffer_exists(_buffer)) return;
    sodium_memzero(_buffer, 0, buffer_get_size(_buffer));
    buffer_delete(_buffer);
}

// ---------------------------------------------------------------------------------------------------------------------
// HTML5: two fixes for extgen's ExtensionCore in the web runner (found by the GMSensors extension). Runs once at start.
// 1) GMSodium_API hands the extension function __GMSodium_invocation_handler to ExtensionCore's callback dispatcher as
//    a value; the HTML5 compiler turns an extension function used as a value into a lookup on `self`, so the
//    dispatcher would get undefined. Making the dispatcher here, inside a struct that has a field of that name holding
//    a real function, gives it a callable handler.
// 2) buffer_read(buffer_string) on HTML5 stops at the buffer's used size, and bytes written by JavaScript don't move it:
//    filling the shared return and callback buffers once makes their used size their full size.
// (ExtensionCore_api itself is patched by tools/patch_extcore_web.pl for its callback handles.)
// ---------------------------------------------------------------------------------------------------------------------
if (os_browser != browser_not_a_browser && extension_exists("GMSodium"))
{
    with ({ __GMSodium_invocation_handler: function(_address, _size) { return __GMSodium_invocation_handler(_address, _size); } })
    {
        __GMSodium_get_dispatcher();
    }
    var _gmsd_ret = __ext_core_get_ret_buffer();
    buffer_fill(_gmsd_ret, 0, buffer_u8, 0, buffer_get_size(_gmsd_ret));
    var _gmsd_async = __ext_core_get_async_buffer();
    buffer_fill(_gmsd_async, 0, buffer_u8, 0, buffer_get_size(_gmsd_async));
}
