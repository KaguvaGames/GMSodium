// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum SodiumError
{
    Ok = 0,
    InvalidArgument = -1,
    BufferTooSmall = -2,
    VerifyFailed = -3,
    InvalidHandle = -4,
    NotReady = -5,
    OutOfMemory = -6,
    InvalidEncoding = -7,
    Failed = -8,
    Busy = -9
}

enum SodiumSize
{
    SecretboxKey = 32,
    SecretboxNonce = 24,
    SecretboxMac = 16,
    AeadKey = 32,
    AeadNonce = 24,
    AeadTag = 16,
    BoxPublicKey = 32,
    BoxSecretKey = 32,
    BoxSeed = 32,
    BoxNonce = 24,
    BoxMac = 16,
    BoxSeal = 48,
    SignPublicKey = 32,
    SignSecretKey = 64,
    SignSeed = 32,
    Signature = 64,
    KxPublicKey = 32,
    KxSecretKey = 32,
    KxSeed = 32,
    KxSessionKey = 32,
    KdfKey = 32,
    KdfContext = 8,
    KdfSubkeyMin = 16,
    KdfSubkeyMax = 64,
    Generichash = 32,
    GenerichashMin = 16,
    GenerichashMax = 64,
    GenerichashKey = 32,
    GenerichashKeyMin = 16,
    GenerichashKeyMax = 64,
    Sha256 = 32,
    Sha512 = 64,
    HmacSha256 = 32,
    HmacSha512 = 64,
    HmacKey = 32,
    Auth = 32,
    AuthKey = 32,
    ShorthashKey = 16,
    Shorthash = 8,
    PwhashSalt = 16,
    PwhashMin = 16,
    PwhashStr = 128,
    SecretstreamKey = 32,
    SecretstreamHeader = 24,
    SecretstreamOverhead = 17,
    RandomSeed = 32,
    ScalarmultBytes = 32
}

enum SodiumPwhashLimit
{
    OpsMin = 1,
    OpsInteractive = 2,
    OpsModerate = 3,
    OpsSensitive = 4,
    MemMin = 8192,
    MemInteractive = 67108864,
    MemModerate = 268435456,
    MemSensitive = 1073741824
}

enum SodiumPwhashAlg
{
    Argon2i13 = 1,
    Argon2id13 = 2
}

enum SodiumBase64
{
    Original = 1,
    OriginalNoPadding = 3,
    UrlSafe = 5,
    UrlSafeNoPadding = 7
}

enum SodiumStreamTag
{
    Message = 0,
    Push = 1,
    Rekey = 2,
    Final = 3
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.SodiumReadyResult}
 */
function SodiumReadyResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2056181700;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.version = undefined;

}

/**
 * @returns {Struct.SodiumPwhashResult}
 */
function SodiumPwhashResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3824849190;

    self.request = undefined;
    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.hash = undefined;
    self.valid = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __SodiumReadyResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SodiumReadyResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SodiumReadyResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: enum SodiumError

        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: version, type: String
        if (!is_string(self.version)) show_error($"{_where} :: self.version expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.version));
        buffer_write(_buffer, buffer_string, self.version);

    }
}

/**
 * @func __SodiumReadyResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SodiumReadyResult}
 * @ignore
 */
function __SodiumReadyResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SodiumReadyResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: enum SodiumError
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: version, type: String
        buffer_read(_buffer, buffer_u32);
        self.version = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __SodiumPwhashResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SodiumPwhashResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SodiumPwhashResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: request, type: Int32
        if (!is_numeric(self.request)) show_error($"{_where} :: self.request expected number", true);
        buffer_write(_buffer, buffer_s32, self.request);

        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: enum SodiumError

        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: hash, type: String
        if (!is_string(self.hash)) show_error($"{_where} :: self.hash expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.hash));
        buffer_write(_buffer, buffer_string, self.hash);

        // field: valid, type: Bool
        if (!is_bool(self.valid)) show_error($"{_where} :: self.valid expected bool", true);
        buffer_write(_buffer, buffer_bool, self.valid);

    }
}

/**
 * @func __SodiumPwhashResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SodiumPwhashResult}
 * @ignore
 */
function __SodiumPwhashResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SodiumPwhashResult();
    with (_inst)
    {
        // field: request, type: Int32
        self.request = buffer_read(_buffer, buffer_s32);

        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: enum SodiumError
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: hash, type: String
        buffer_read(_buffer, buffer_u32);
        self.hash = buffer_read(_buffer, buffer_string);

        // field: valid, type: Bool
        self.valid = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function sodium_init (no wrapper is required)


// Skipping function sodium_shutdown (no wrapper is required)


// Skipping function sodium_is_ready (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function sodium_on_ready(_callback)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSodium_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __sodium_on_ready(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sodium_get_version (no wrapper is required)


// Skipping function sodium_last_error_code (no wrapper is required)


// Skipping function sodium_last_error (no wrapper is required)


// Skipping function sodium_handle_count (no wrapper is required)


// Skipping function sodium_is_valid (no wrapper is required)


// Skipping function sodium_free (no wrapper is required)


/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function sodium_randombytes_buf(_out, _offset, _size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __sodium_randombytes_buf(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _seed
 * @param {Real} _seed_offset
 * @returns {Real}
 */
function sodium_randombytes_buf_deterministic(_out, _offset, _size, _seed, _seed_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _seed, type: Buffer
    if (!buffer_exists(_seed)) show_error($"{_GMFUNCTION_} :: _seed expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_seed), buffer_get_size(_seed));

    // param: _seed_offset, type: Int32
    if (!is_numeric(_seed_offset)) show_error($"{_GMFUNCTION_} :: _seed_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _seed_offset);

    var __return_value__ = __sodium_randombytes_buf_deterministic(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sodium_randombytes_uniform (no wrapper is required)


// Skipping function sodium_randombytes_random (no wrapper is required)


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {String}
 */
function sodium_bin2hex(_data, _offset, _size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __sodium_bin2hex(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _hex
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function sodium_hex2bin(_hex, _out, _offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _hex, type: String
    if (!is_string(_hex)) show_error($"{_GMFUNCTION_} :: _hex expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_hex));
    buffer_write(__args_buffer__, buffer_string, _hex);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __sodium_hex2bin(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Enum.SodiumBase64} _variant
 * @returns {String}
 */
function sodium_bin2base64(_data, _offset, _size, _variant)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _variant, type: enum SodiumBase64

    if (!is_numeric(_variant)) show_error($"{_GMFUNCTION_} :: _variant expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _variant);

    var __return_value__ = __sodium_bin2base64(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _base64
 * @param {Enum.SodiumBase64} _variant
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function sodium_base642bin(_base64, _variant, _out, _offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _base64, type: String
    if (!is_string(_base64)) show_error($"{_GMFUNCTION_} :: _base64 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_base64));
    buffer_write(__args_buffer__, buffer_string, _base64);

    // param: _variant, type: enum SodiumBase64

    if (!is_numeric(_variant)) show_error($"{_GMFUNCTION_} :: _variant expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _variant);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __sodium_base642bin(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _base64
 * @param {Enum.SodiumBase64} _variant
 * @returns {Real}
 */
function sodium_base64_decoded_size(_base64, _variant)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _base64, type: String
    if (!is_string(_base64)) show_error($"{_GMFUNCTION_} :: _base64 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_base64));
    buffer_write(__args_buffer__, buffer_string, _base64);

    // param: _variant, type: enum SodiumBase64

    if (!is_numeric(_variant)) show_error($"{_GMFUNCTION_} :: _variant expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _variant);

    var __return_value__ = __sodium_base64_decoded_size(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _a
 * @param {Real} _a_offset
 * @param {Id.Buffer} _b
 * @param {Real} _b_offset
 * @param {Real} _size
 * @returns {Bool}
 */
function sodium_memcmp(_a, _a_offset, _b, _b_offset, _size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _a, type: Buffer
    if (!buffer_exists(_a)) show_error($"{_GMFUNCTION_} :: _a expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_a), buffer_get_size(_a));

    // param: _a_offset, type: Int32
    if (!is_numeric(_a_offset)) show_error($"{_GMFUNCTION_} :: _a_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _a_offset);

    // param: _b, type: Buffer
    if (!buffer_exists(_b)) show_error($"{_GMFUNCTION_} :: _b expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_b), buffer_get_size(_b));

    // param: _b_offset, type: Int32
    if (!is_numeric(_b_offset)) show_error($"{_GMFUNCTION_} :: _b_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _b_offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __sodium_memcmp(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Id.Buffer} _a
 * @param {Real} _a_offset
 * @param {Id.Buffer} _b
 * @param {Real} _b_offset
 * @param {Real} _size
 * @returns {Real}
 */
function sodium_compare(_a, _a_offset, _b, _b_offset, _size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _a, type: Buffer
    if (!buffer_exists(_a)) show_error($"{_GMFUNCTION_} :: _a expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_a), buffer_get_size(_a));

    // param: _a_offset, type: Int32
    if (!is_numeric(_a_offset)) show_error($"{_GMFUNCTION_} :: _a_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _a_offset);

    // param: _b, type: Buffer
    if (!buffer_exists(_b)) show_error($"{_GMFUNCTION_} :: _b expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_b), buffer_get_size(_b));

    // param: _b_offset, type: Int32
    if (!is_numeric(_b_offset)) show_error($"{_GMFUNCTION_} :: _b_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _b_offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __sodium_compare(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Bool}
 */
function sodium_is_zero(_data, _offset, _size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __sodium_is_zero(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function sodium_memzero(_data, _offset, _size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __sodium_memzero(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function sodium_increment(_data, _offset, _size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __sodium_increment(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @param {Real} _hash_size
 * @returns {Real}
 */
function sodium_generichash(_data, _offset, _size, _out, _out_offset, _hash_size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    // param: _hash_size, type: Int32
    if (!is_numeric(_hash_size)) show_error($"{_GMFUNCTION_} :: _hash_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _hash_size);

    var __return_value__ = __sodium_generichash(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Real} _key_size
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @param {Real} _hash_size
 * @returns {Real}
 */
function sodium_generichash_keyed(_data, _offset, _size, _key, _key_offset, _key_size, _out, _out_offset, _hash_size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _key_size, type: Int32
    if (!is_numeric(_key_size)) show_error($"{_GMFUNCTION_} :: _key_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_size);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    // param: _hash_size, type: Int32
    if (!is_numeric(_hash_size)) show_error($"{_GMFUNCTION_} :: _hash_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _hash_size);

    var __return_value__ = __sodium_generichash_keyed(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function sodium_generichash_keygen(_out, _offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __sodium_generichash_keygen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sodium_generichash_init (no wrapper is required)


/**
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Real} _key_size
 * @param {Real} _hash_size
 * @returns {Real}
 */
function sodium_generichash_init_keyed(_key, _key_offset, _key_size, _hash_size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _key_size, type: Int32
    if (!is_numeric(_key_size)) show_error($"{_GMFUNCTION_} :: _key_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_size);

    // param: _hash_size, type: Int32
    if (!is_numeric(_hash_size)) show_error($"{_GMFUNCTION_} :: _hash_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _hash_size);

    var __return_value__ = __sodium_generichash_init_keyed(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _handle
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function sodium_hash_update(_handle, _data, _offset, _size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __sodium_hash_update(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _handle
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_hash_final(_handle, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_hash_final(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sodium_generichash_string (no wrapper is required)


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_sha256(_data, _offset, _size, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_sha256(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_sha512(_data, _offset, _size, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_sha512(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sodium_sha256_init (no wrapper is required)


// Skipping function sodium_sha512_init (no wrapper is required)


// Skipping function sodium_sha256_string (no wrapper is required)


// Skipping function sodium_sha512_string (no wrapper is required)


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Real} _key_size
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_hmac_sha256(_data, _offset, _size, _key, _key_offset, _key_size, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _key_size, type: Int32
    if (!is_numeric(_key_size)) show_error($"{_GMFUNCTION_} :: _key_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_size);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_hmac_sha256(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Real} _key_size
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_hmac_sha512(_data, _offset, _size, _key, _key_offset, _key_size, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _key_size, type: Int32
    if (!is_numeric(_key_size)) show_error($"{_GMFUNCTION_} :: _key_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_size);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_hmac_sha512(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _mac
 * @param {Real} _mac_offset
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Real} _key_size
 * @returns {Bool}
 */
function sodium_hmac_sha256_verify(_mac, _mac_offset, _data, _offset, _size, _key, _key_offset, _key_size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _mac, type: Buffer
    if (!buffer_exists(_mac)) show_error($"{_GMFUNCTION_} :: _mac expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_mac), buffer_get_size(_mac));

    // param: _mac_offset, type: Int32
    if (!is_numeric(_mac_offset)) show_error($"{_GMFUNCTION_} :: _mac_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mac_offset);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _key_size, type: Int32
    if (!is_numeric(_key_size)) show_error($"{_GMFUNCTION_} :: _key_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_size);

    var __return_value__ = __sodium_hmac_sha256_verify(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Id.Buffer} _mac
 * @param {Real} _mac_offset
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Real} _key_size
 * @returns {Bool}
 */
function sodium_hmac_sha512_verify(_mac, _mac_offset, _data, _offset, _size, _key, _key_offset, _key_size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _mac, type: Buffer
    if (!buffer_exists(_mac)) show_error($"{_GMFUNCTION_} :: _mac expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_mac), buffer_get_size(_mac));

    // param: _mac_offset, type: Int32
    if (!is_numeric(_mac_offset)) show_error($"{_GMFUNCTION_} :: _mac_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mac_offset);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _key_size, type: Int32
    if (!is_numeric(_key_size)) show_error($"{_GMFUNCTION_} :: _key_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_size);

    var __return_value__ = __sodium_hmac_sha512_verify(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Real} _key_size
 * @returns {Real}
 */
function sodium_hmac_sha256_init(_key, _key_offset, _key_size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _key_size, type: Int32
    if (!is_numeric(_key_size)) show_error($"{_GMFUNCTION_} :: _key_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_size);

    var __return_value__ = __sodium_hmac_sha256_init(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Real} _key_size
 * @returns {Real}
 */
function sodium_hmac_sha512_init(_key, _key_offset, _key_size)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _key_size, type: Int32
    if (!is_numeric(_key_size)) show_error($"{_GMFUNCTION_} :: _key_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_size);

    var __return_value__ = __sodium_hmac_sha512_init(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sodium_hmac_sha256_string (no wrapper is required)


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_auth(_data, _offset, _size, _key, _key_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_auth(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _mac
 * @param {Real} _mac_offset
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @returns {Bool}
 */
function sodium_auth_verify(_mac, _mac_offset, _data, _offset, _size, _key, _key_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _mac, type: Buffer
    if (!buffer_exists(_mac)) show_error($"{_GMFUNCTION_} :: _mac expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_mac), buffer_get_size(_mac));

    // param: _mac_offset, type: Int32
    if (!is_numeric(_mac_offset)) show_error($"{_GMFUNCTION_} :: _mac_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mac_offset);

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    var __return_value__ = __sodium_auth_verify(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function sodium_auth_keygen(_out, _offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __sodium_auth_keygen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_shorthash(_data, _offset, _size, _key, _key_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_shorthash(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sodium_pwhash_str (no wrapper is required)


// Skipping function sodium_pwhash_str_verify (no wrapper is required)


// Skipping function sodium_pwhash_str_needs_rehash (no wrapper is required)


/**
 * @param {String} _password
 * @param {Real} _opslimit
 * @param {Real} _memlimit
 * @param {Function} _callback
 * @returns {Real}
 */
function sodium_pwhash_str_async(_password, _opslimit, _memlimit, _callback)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSodium_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _password, type: String
    if (!is_string(_password)) show_error($"{_GMFUNCTION_} :: _password expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_password));
    buffer_write(__args_buffer__, buffer_string, _password);

    // param: _opslimit, type: Float64
    if (!is_numeric(_opslimit)) show_error($"{_GMFUNCTION_} :: _opslimit expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _opslimit);

    // param: _memlimit, type: Float64
    if (!is_numeric(_memlimit)) show_error($"{_GMFUNCTION_} :: _memlimit expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _memlimit);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __sodium_pwhash_str_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _hash
 * @param {String} _password
 * @param {Function} _callback
 * @returns {Real}
 */
function sodium_pwhash_str_verify_async(_hash, _password, _callback)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSodium_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _hash, type: String
    if (!is_string(_hash)) show_error($"{_GMFUNCTION_} :: _hash expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_hash));
    buffer_write(__args_buffer__, buffer_string, _hash);

    // param: _password, type: String
    if (!is_string(_password)) show_error($"{_GMFUNCTION_} :: _password expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_password));
    buffer_write(__args_buffer__, buffer_string, _password);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __sodium_pwhash_str_verify_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @param {Real} _key_size
 * @param {String} _password
 * @param {Id.Buffer} _salt
 * @param {Real} _salt_offset
 * @param {Real} _opslimit
 * @param {Real} _memlimit
 * @param {Enum.SodiumPwhashAlg} _alg
 * @returns {Real}
 */
function sodium_pwhash(_out, _out_offset, _key_size, _password, _salt, _salt_offset, _opslimit, _memlimit, _alg)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    // param: _key_size, type: Int32
    if (!is_numeric(_key_size)) show_error($"{_GMFUNCTION_} :: _key_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_size);

    // param: _password, type: String
    if (!is_string(_password)) show_error($"{_GMFUNCTION_} :: _password expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_password));
    buffer_write(__args_buffer__, buffer_string, _password);

    // param: _salt, type: Buffer
    if (!buffer_exists(_salt)) show_error($"{_GMFUNCTION_} :: _salt expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_salt), buffer_get_size(_salt));

    // param: _salt_offset, type: Int32
    if (!is_numeric(_salt_offset)) show_error($"{_GMFUNCTION_} :: _salt_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _salt_offset);

    // param: _opslimit, type: Float64
    if (!is_numeric(_opslimit)) show_error($"{_GMFUNCTION_} :: _opslimit expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _opslimit);

    // param: _memlimit, type: Float64
    if (!is_numeric(_memlimit)) show_error($"{_GMFUNCTION_} :: _memlimit expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _memlimit);

    // param: _alg, type: enum SodiumPwhashAlg

    if (!is_numeric(_alg)) show_error($"{_GMFUNCTION_} :: _alg expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _alg);

    var __return_value__ = __sodium_pwhash(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function sodium_secretbox_keygen(_out, _offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __sodium_secretbox_keygen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _msg
 * @param {Real} _msg_offset
 * @param {Real} _msg_size
 * @param {Id.Buffer} _nonce
 * @param {Real} _nonce_offset
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_secretbox_easy(_msg, _msg_offset, _msg_size, _nonce, _nonce_offset, _key, _key_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _msg, type: Buffer
    if (!buffer_exists(_msg)) show_error($"{_GMFUNCTION_} :: _msg expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_msg), buffer_get_size(_msg));

    // param: _msg_offset, type: Int32
    if (!is_numeric(_msg_offset)) show_error($"{_GMFUNCTION_} :: _msg_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_offset);

    // param: _msg_size, type: Int32
    if (!is_numeric(_msg_size)) show_error($"{_GMFUNCTION_} :: _msg_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_size);

    // param: _nonce, type: Buffer
    if (!buffer_exists(_nonce)) show_error($"{_GMFUNCTION_} :: _nonce expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_nonce), buffer_get_size(_nonce));

    // param: _nonce_offset, type: Int32
    if (!is_numeric(_nonce_offset)) show_error($"{_GMFUNCTION_} :: _nonce_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _nonce_offset);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_secretbox_easy(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _cipher
 * @param {Real} _cipher_offset
 * @param {Real} _cipher_size
 * @param {Id.Buffer} _nonce
 * @param {Real} _nonce_offset
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_secretbox_open_easy(_cipher, _cipher_offset, _cipher_size, _nonce, _nonce_offset, _key, _key_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _cipher, type: Buffer
    if (!buffer_exists(_cipher)) show_error($"{_GMFUNCTION_} :: _cipher expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_cipher), buffer_get_size(_cipher));

    // param: _cipher_offset, type: Int32
    if (!is_numeric(_cipher_offset)) show_error($"{_GMFUNCTION_} :: _cipher_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cipher_offset);

    // param: _cipher_size, type: Int32
    if (!is_numeric(_cipher_size)) show_error($"{_GMFUNCTION_} :: _cipher_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cipher_size);

    // param: _nonce, type: Buffer
    if (!buffer_exists(_nonce)) show_error($"{_GMFUNCTION_} :: _nonce expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_nonce), buffer_get_size(_nonce));

    // param: _nonce_offset, type: Int32
    if (!is_numeric(_nonce_offset)) show_error($"{_GMFUNCTION_} :: _nonce_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _nonce_offset);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_secretbox_open_easy(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _text
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @returns {String}
 */
function sodium_secretbox_encrypt_string(_text, _key, _key_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _text, type: String
    if (!is_string(_text)) show_error($"{_GMFUNCTION_} :: _text expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_text));
    buffer_write(__args_buffer__, buffer_string, _text);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    var __return_value__ = __sodium_secretbox_encrypt_string(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _base64
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @returns {String}
 */
function sodium_secretbox_decrypt_string(_base64, _key, _key_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _base64, type: String
    if (!is_string(_base64)) show_error($"{_GMFUNCTION_} :: _base64 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_base64));
    buffer_write(__args_buffer__, buffer_string, _base64);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    var __return_value__ = __sodium_secretbox_decrypt_string(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function sodium_aead_keygen(_out, _offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __sodium_aead_keygen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _msg
 * @param {Real} _msg_offset
 * @param {Real} _msg_size
 * @param {Id.Buffer} _ad
 * @param {Real} _ad_offset
 * @param {Real} _ad_size
 * @param {Id.Buffer} _nonce
 * @param {Real} _nonce_offset
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_aead_encrypt(_msg, _msg_offset, _msg_size, _ad, _ad_offset, _ad_size, _nonce, _nonce_offset, _key, _key_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _msg, type: Buffer
    if (!buffer_exists(_msg)) show_error($"{_GMFUNCTION_} :: _msg expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_msg), buffer_get_size(_msg));

    // param: _msg_offset, type: Int32
    if (!is_numeric(_msg_offset)) show_error($"{_GMFUNCTION_} :: _msg_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_offset);

    // param: _msg_size, type: Int32
    if (!is_numeric(_msg_size)) show_error($"{_GMFUNCTION_} :: _msg_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_size);

    // param: _ad, type: Buffer
    if (!buffer_exists(_ad)) show_error($"{_GMFUNCTION_} :: _ad expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_ad), buffer_get_size(_ad));

    // param: _ad_offset, type: Int32
    if (!is_numeric(_ad_offset)) show_error($"{_GMFUNCTION_} :: _ad_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _ad_offset);

    // param: _ad_size, type: Int32
    if (!is_numeric(_ad_size)) show_error($"{_GMFUNCTION_} :: _ad_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _ad_size);

    // param: _nonce, type: Buffer
    if (!buffer_exists(_nonce)) show_error($"{_GMFUNCTION_} :: _nonce expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_nonce), buffer_get_size(_nonce));

    // param: _nonce_offset, type: Int32
    if (!is_numeric(_nonce_offset)) show_error($"{_GMFUNCTION_} :: _nonce_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _nonce_offset);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_aead_encrypt(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _cipher
 * @param {Real} _cipher_offset
 * @param {Real} _cipher_size
 * @param {Id.Buffer} _ad
 * @param {Real} _ad_offset
 * @param {Real} _ad_size
 * @param {Id.Buffer} _nonce
 * @param {Real} _nonce_offset
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_aead_decrypt(_cipher, _cipher_offset, _cipher_size, _ad, _ad_offset, _ad_size, _nonce, _nonce_offset, _key, _key_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _cipher, type: Buffer
    if (!buffer_exists(_cipher)) show_error($"{_GMFUNCTION_} :: _cipher expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_cipher), buffer_get_size(_cipher));

    // param: _cipher_offset, type: Int32
    if (!is_numeric(_cipher_offset)) show_error($"{_GMFUNCTION_} :: _cipher_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cipher_offset);

    // param: _cipher_size, type: Int32
    if (!is_numeric(_cipher_size)) show_error($"{_GMFUNCTION_} :: _cipher_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cipher_size);

    // param: _ad, type: Buffer
    if (!buffer_exists(_ad)) show_error($"{_GMFUNCTION_} :: _ad expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_ad), buffer_get_size(_ad));

    // param: _ad_offset, type: Int32
    if (!is_numeric(_ad_offset)) show_error($"{_GMFUNCTION_} :: _ad_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _ad_offset);

    // param: _ad_size, type: Int32
    if (!is_numeric(_ad_size)) show_error($"{_GMFUNCTION_} :: _ad_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _ad_size);

    // param: _nonce, type: Buffer
    if (!buffer_exists(_nonce)) show_error($"{_GMFUNCTION_} :: _nonce expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_nonce), buffer_get_size(_nonce));

    // param: _nonce_offset, type: Int32
    if (!is_numeric(_nonce_offset)) show_error($"{_GMFUNCTION_} :: _nonce_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _nonce_offset);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_aead_decrypt(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _text
 * @param {String} _ad
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @returns {String}
 */
function sodium_aead_encrypt_string(_text, _ad, _key, _key_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _text, type: String
    if (!is_string(_text)) show_error($"{_GMFUNCTION_} :: _text expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_text));
    buffer_write(__args_buffer__, buffer_string, _text);

    // param: _ad, type: String
    if (!is_string(_ad)) show_error($"{_GMFUNCTION_} :: _ad expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_ad));
    buffer_write(__args_buffer__, buffer_string, _ad);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    var __return_value__ = __sodium_aead_encrypt_string(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _base64
 * @param {String} _ad
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @returns {String}
 */
function sodium_aead_decrypt_string(_base64, _ad, _key, _key_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _base64, type: String
    if (!is_string(_base64)) show_error($"{_GMFUNCTION_} :: _base64 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_base64));
    buffer_write(__args_buffer__, buffer_string, _base64);

    // param: _ad, type: String
    if (!is_string(_ad)) show_error($"{_GMFUNCTION_} :: _ad expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_ad));
    buffer_write(__args_buffer__, buffer_string, _ad);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    var __return_value__ = __sodium_aead_decrypt_string(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @returns {Real}
 */
function sodium_box_keypair(_public_key, _public_offset, _secret_key, _secret_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    var __return_value__ = __sodium_box_keypair(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _seed
 * @param {Real} _seed_offset
 * @returns {Real}
 */
function sodium_box_seed_keypair(_public_key, _public_offset, _secret_key, _secret_offset, _seed, _seed_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _seed, type: Buffer
    if (!buffer_exists(_seed)) show_error($"{_GMFUNCTION_} :: _seed expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_seed), buffer_get_size(_seed));

    // param: _seed_offset, type: Int32
    if (!is_numeric(_seed_offset)) show_error($"{_GMFUNCTION_} :: _seed_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _seed_offset);

    var __return_value__ = __sodium_box_seed_keypair(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_box_public_from_secret(_secret_key, _secret_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_box_public_from_secret(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _msg
 * @param {Real} _msg_offset
 * @param {Real} _msg_size
 * @param {Id.Buffer} _nonce
 * @param {Real} _nonce_offset
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_box_easy(_msg, _msg_offset, _msg_size, _nonce, _nonce_offset, _public_key, _public_offset, _secret_key, _secret_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _msg, type: Buffer
    if (!buffer_exists(_msg)) show_error($"{_GMFUNCTION_} :: _msg expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_msg), buffer_get_size(_msg));

    // param: _msg_offset, type: Int32
    if (!is_numeric(_msg_offset)) show_error($"{_GMFUNCTION_} :: _msg_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_offset);

    // param: _msg_size, type: Int32
    if (!is_numeric(_msg_size)) show_error($"{_GMFUNCTION_} :: _msg_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_size);

    // param: _nonce, type: Buffer
    if (!buffer_exists(_nonce)) show_error($"{_GMFUNCTION_} :: _nonce expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_nonce), buffer_get_size(_nonce));

    // param: _nonce_offset, type: Int32
    if (!is_numeric(_nonce_offset)) show_error($"{_GMFUNCTION_} :: _nonce_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _nonce_offset);

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_box_easy(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _cipher
 * @param {Real} _cipher_offset
 * @param {Real} _cipher_size
 * @param {Id.Buffer} _nonce
 * @param {Real} _nonce_offset
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_box_open_easy(_cipher, _cipher_offset, _cipher_size, _nonce, _nonce_offset, _public_key, _public_offset, _secret_key, _secret_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _cipher, type: Buffer
    if (!buffer_exists(_cipher)) show_error($"{_GMFUNCTION_} :: _cipher expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_cipher), buffer_get_size(_cipher));

    // param: _cipher_offset, type: Int32
    if (!is_numeric(_cipher_offset)) show_error($"{_GMFUNCTION_} :: _cipher_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cipher_offset);

    // param: _cipher_size, type: Int32
    if (!is_numeric(_cipher_size)) show_error($"{_GMFUNCTION_} :: _cipher_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cipher_size);

    // param: _nonce, type: Buffer
    if (!buffer_exists(_nonce)) show_error($"{_GMFUNCTION_} :: _nonce expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_nonce), buffer_get_size(_nonce));

    // param: _nonce_offset, type: Int32
    if (!is_numeric(_nonce_offset)) show_error($"{_GMFUNCTION_} :: _nonce_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _nonce_offset);

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_box_open_easy(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _msg
 * @param {Real} _msg_offset
 * @param {Real} _msg_size
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_box_seal(_msg, _msg_offset, _msg_size, _public_key, _public_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _msg, type: Buffer
    if (!buffer_exists(_msg)) show_error($"{_GMFUNCTION_} :: _msg expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_msg), buffer_get_size(_msg));

    // param: _msg_offset, type: Int32
    if (!is_numeric(_msg_offset)) show_error($"{_GMFUNCTION_} :: _msg_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_offset);

    // param: _msg_size, type: Int32
    if (!is_numeric(_msg_size)) show_error($"{_GMFUNCTION_} :: _msg_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_size);

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_box_seal(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _cipher
 * @param {Real} _cipher_offset
 * @param {Real} _cipher_size
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_box_seal_open(_cipher, _cipher_offset, _cipher_size, _public_key, _public_offset, _secret_key, _secret_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _cipher, type: Buffer
    if (!buffer_exists(_cipher)) show_error($"{_GMFUNCTION_} :: _cipher expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_cipher), buffer_get_size(_cipher));

    // param: _cipher_offset, type: Int32
    if (!is_numeric(_cipher_offset)) show_error($"{_GMFUNCTION_} :: _cipher_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cipher_offset);

    // param: _cipher_size, type: Int32
    if (!is_numeric(_cipher_size)) show_error($"{_GMFUNCTION_} :: _cipher_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cipher_size);

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_box_seal_open(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _text
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @returns {String}
 */
function sodium_box_seal_string(_text, _public_key, _public_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _text, type: String
    if (!is_string(_text)) show_error($"{_GMFUNCTION_} :: _text expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_text));
    buffer_write(__args_buffer__, buffer_string, _text);

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    var __return_value__ = __sodium_box_seal_string(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _base64
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @returns {String}
 */
function sodium_box_seal_open_string(_base64, _public_key, _public_offset, _secret_key, _secret_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _base64, type: String
    if (!is_string(_base64)) show_error($"{_GMFUNCTION_} :: _base64 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_base64));
    buffer_write(__args_buffer__, buffer_string, _base64);

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    var __return_value__ = __sodium_box_seal_open_string(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @returns {Real}
 */
function sodium_sign_keypair(_public_key, _public_offset, _secret_key, _secret_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    var __return_value__ = __sodium_sign_keypair(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _seed
 * @param {Real} _seed_offset
 * @returns {Real}
 */
function sodium_sign_seed_keypair(_public_key, _public_offset, _secret_key, _secret_offset, _seed, _seed_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _seed, type: Buffer
    if (!buffer_exists(_seed)) show_error($"{_GMFUNCTION_} :: _seed expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_seed), buffer_get_size(_seed));

    // param: _seed_offset, type: Int32
    if (!is_numeric(_seed_offset)) show_error($"{_GMFUNCTION_} :: _seed_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _seed_offset);

    var __return_value__ = __sodium_sign_seed_keypair(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_sign_public_from_secret(_secret_key, _secret_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_sign_public_from_secret(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _msg
 * @param {Real} _msg_offset
 * @param {Real} _msg_size
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_sign(_msg, _msg_offset, _msg_size, _secret_key, _secret_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _msg, type: Buffer
    if (!buffer_exists(_msg)) show_error($"{_GMFUNCTION_} :: _msg expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_msg), buffer_get_size(_msg));

    // param: _msg_offset, type: Int32
    if (!is_numeric(_msg_offset)) show_error($"{_GMFUNCTION_} :: _msg_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_offset);

    // param: _msg_size, type: Int32
    if (!is_numeric(_msg_size)) show_error($"{_GMFUNCTION_} :: _msg_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_size);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_sign(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _signed_msg
 * @param {Real} _signed_offset
 * @param {Real} _signed_size
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_sign_open(_signed_msg, _signed_offset, _signed_size, _public_key, _public_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _signed_msg, type: Buffer
    if (!buffer_exists(_signed_msg)) show_error($"{_GMFUNCTION_} :: _signed_msg expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_signed_msg), buffer_get_size(_signed_msg));

    // param: _signed_offset, type: Int32
    if (!is_numeric(_signed_offset)) show_error($"{_GMFUNCTION_} :: _signed_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _signed_offset);

    // param: _signed_size, type: Int32
    if (!is_numeric(_signed_size)) show_error($"{_GMFUNCTION_} :: _signed_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _signed_size);

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_sign_open(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _msg
 * @param {Real} _msg_offset
 * @param {Real} _msg_size
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_sign_detached(_msg, _msg_offset, _msg_size, _secret_key, _secret_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _msg, type: Buffer
    if (!buffer_exists(_msg)) show_error($"{_GMFUNCTION_} :: _msg expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_msg), buffer_get_size(_msg));

    // param: _msg_offset, type: Int32
    if (!is_numeric(_msg_offset)) show_error($"{_GMFUNCTION_} :: _msg_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_offset);

    // param: _msg_size, type: Int32
    if (!is_numeric(_msg_size)) show_error($"{_GMFUNCTION_} :: _msg_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_size);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_sign_detached(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _signature
 * @param {Real} _signature_offset
 * @param {Id.Buffer} _msg
 * @param {Real} _msg_offset
 * @param {Real} _msg_size
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @returns {Bool}
 */
function sodium_sign_verify_detached(_signature, _signature_offset, _msg, _msg_offset, _msg_size, _public_key, _public_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _signature, type: Buffer
    if (!buffer_exists(_signature)) show_error($"{_GMFUNCTION_} :: _signature expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_signature), buffer_get_size(_signature));

    // param: _signature_offset, type: Int32
    if (!is_numeric(_signature_offset)) show_error($"{_GMFUNCTION_} :: _signature_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _signature_offset);

    // param: _msg, type: Buffer
    if (!buffer_exists(_msg)) show_error($"{_GMFUNCTION_} :: _msg expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_msg), buffer_get_size(_msg));

    // param: _msg_offset, type: Int32
    if (!is_numeric(_msg_offset)) show_error($"{_GMFUNCTION_} :: _msg_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_offset);

    // param: _msg_size, type: Int32
    if (!is_numeric(_msg_size)) show_error($"{_GMFUNCTION_} :: _msg_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_size);

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    var __return_value__ = __sodium_sign_verify_detached(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

// Skipping function sodium_sign_init (no wrapper is required)


/**
 * @param {Real} _handle
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_sign_final_create(_handle, _secret_key, _secret_offset, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_sign_final_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _handle
 * @param {Id.Buffer} _signature
 * @param {Real} _signature_offset
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @returns {Bool}
 */
function sodium_sign_final_verify(_handle, _signature, _signature_offset, _public_key, _public_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _signature, type: Buffer
    if (!buffer_exists(_signature)) show_error($"{_GMFUNCTION_} :: _signature expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_signature), buffer_get_size(_signature));

    // param: _signature_offset, type: Int32
    if (!is_numeric(_signature_offset)) show_error($"{_GMFUNCTION_} :: _signature_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _signature_offset);

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    var __return_value__ = __sodium_sign_final_verify(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {String} _text
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @returns {String}
 */
function sodium_sign_string(_text, _secret_key, _secret_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _text, type: String
    if (!is_string(_text)) show_error($"{_GMFUNCTION_} :: _text expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_text));
    buffer_write(__args_buffer__, buffer_string, _text);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    var __return_value__ = __sodium_sign_string(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _signature_base64
 * @param {String} _text
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @returns {Bool}
 */
function sodium_sign_verify_string(_signature_base64, _text, _public_key, _public_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _signature_base64, type: String
    if (!is_string(_signature_base64)) show_error($"{_GMFUNCTION_} :: _signature_base64 expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_signature_base64));
    buffer_write(__args_buffer__, buffer_string, _signature_base64);

    // param: _text, type: String
    if (!is_string(_text)) show_error($"{_GMFUNCTION_} :: _text expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_text));
    buffer_write(__args_buffer__, buffer_string, _text);

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    var __return_value__ = __sodium_sign_verify_string(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @returns {Real}
 */
function sodium_kx_keypair(_public_key, _public_offset, _secret_key, _secret_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    var __return_value__ = __sodium_kx_keypair(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _public_key
 * @param {Real} _public_offset
 * @param {Id.Buffer} _secret_key
 * @param {Real} _secret_offset
 * @param {Id.Buffer} _seed
 * @param {Real} _seed_offset
 * @returns {Real}
 */
function sodium_kx_seed_keypair(_public_key, _public_offset, _secret_key, _secret_offset, _seed, _seed_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _public_key, type: Buffer
    if (!buffer_exists(_public_key)) show_error($"{_GMFUNCTION_} :: _public_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_public_key), buffer_get_size(_public_key));

    // param: _public_offset, type: Int32
    if (!is_numeric(_public_offset)) show_error($"{_GMFUNCTION_} :: _public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _public_offset);

    // param: _secret_key, type: Buffer
    if (!buffer_exists(_secret_key)) show_error($"{_GMFUNCTION_} :: _secret_key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_secret_key), buffer_get_size(_secret_key));

    // param: _secret_offset, type: Int32
    if (!is_numeric(_secret_offset)) show_error($"{_GMFUNCTION_} :: _secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _secret_offset);

    // param: _seed, type: Buffer
    if (!buffer_exists(_seed)) show_error($"{_GMFUNCTION_} :: _seed expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_seed), buffer_get_size(_seed));

    // param: _seed_offset, type: Int32
    if (!is_numeric(_seed_offset)) show_error($"{_GMFUNCTION_} :: _seed_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _seed_offset);

    var __return_value__ = __sodium_kx_seed_keypair(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _rx
 * @param {Real} _rx_offset
 * @param {Id.Buffer} _tx
 * @param {Real} _tx_offset
 * @param {Id.Buffer} _client_public
 * @param {Real} _client_public_offset
 * @param {Id.Buffer} _client_secret
 * @param {Real} _client_secret_offset
 * @param {Id.Buffer} _server_public
 * @param {Real} _server_public_offset
 * @returns {Real}
 */
function sodium_kx_client_session_keys(_rx, _rx_offset, _tx, _tx_offset, _client_public, _client_public_offset, _client_secret, _client_secret_offset, _server_public, _server_public_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _rx, type: Buffer
    if (!buffer_exists(_rx)) show_error($"{_GMFUNCTION_} :: _rx expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_rx), buffer_get_size(_rx));

    // param: _rx_offset, type: Int32
    if (!is_numeric(_rx_offset)) show_error($"{_GMFUNCTION_} :: _rx_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _rx_offset);

    // param: _tx, type: Buffer
    if (!buffer_exists(_tx)) show_error($"{_GMFUNCTION_} :: _tx expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_tx), buffer_get_size(_tx));

    // param: _tx_offset, type: Int32
    if (!is_numeric(_tx_offset)) show_error($"{_GMFUNCTION_} :: _tx_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tx_offset);

    // param: _client_public, type: Buffer
    if (!buffer_exists(_client_public)) show_error($"{_GMFUNCTION_} :: _client_public expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_client_public), buffer_get_size(_client_public));

    // param: _client_public_offset, type: Int32
    if (!is_numeric(_client_public_offset)) show_error($"{_GMFUNCTION_} :: _client_public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _client_public_offset);

    // param: _client_secret, type: Buffer
    if (!buffer_exists(_client_secret)) show_error($"{_GMFUNCTION_} :: _client_secret expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_client_secret), buffer_get_size(_client_secret));

    // param: _client_secret_offset, type: Int32
    if (!is_numeric(_client_secret_offset)) show_error($"{_GMFUNCTION_} :: _client_secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _client_secret_offset);

    // param: _server_public, type: Buffer
    if (!buffer_exists(_server_public)) show_error($"{_GMFUNCTION_} :: _server_public expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_server_public), buffer_get_size(_server_public));

    // param: _server_public_offset, type: Int32
    if (!is_numeric(_server_public_offset)) show_error($"{_GMFUNCTION_} :: _server_public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _server_public_offset);

    var __return_value__ = __sodium_kx_client_session_keys(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _rx
 * @param {Real} _rx_offset
 * @param {Id.Buffer} _tx
 * @param {Real} _tx_offset
 * @param {Id.Buffer} _server_public
 * @param {Real} _server_public_offset
 * @param {Id.Buffer} _server_secret
 * @param {Real} _server_secret_offset
 * @param {Id.Buffer} _client_public
 * @param {Real} _client_public_offset
 * @returns {Real}
 */
function sodium_kx_server_session_keys(_rx, _rx_offset, _tx, _tx_offset, _server_public, _server_public_offset, _server_secret, _server_secret_offset, _client_public, _client_public_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _rx, type: Buffer
    if (!buffer_exists(_rx)) show_error($"{_GMFUNCTION_} :: _rx expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_rx), buffer_get_size(_rx));

    // param: _rx_offset, type: Int32
    if (!is_numeric(_rx_offset)) show_error($"{_GMFUNCTION_} :: _rx_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _rx_offset);

    // param: _tx, type: Buffer
    if (!buffer_exists(_tx)) show_error($"{_GMFUNCTION_} :: _tx expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_tx), buffer_get_size(_tx));

    // param: _tx_offset, type: Int32
    if (!is_numeric(_tx_offset)) show_error($"{_GMFUNCTION_} :: _tx_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tx_offset);

    // param: _server_public, type: Buffer
    if (!buffer_exists(_server_public)) show_error($"{_GMFUNCTION_} :: _server_public expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_server_public), buffer_get_size(_server_public));

    // param: _server_public_offset, type: Int32
    if (!is_numeric(_server_public_offset)) show_error($"{_GMFUNCTION_} :: _server_public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _server_public_offset);

    // param: _server_secret, type: Buffer
    if (!buffer_exists(_server_secret)) show_error($"{_GMFUNCTION_} :: _server_secret expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_server_secret), buffer_get_size(_server_secret));

    // param: _server_secret_offset, type: Int32
    if (!is_numeric(_server_secret_offset)) show_error($"{_GMFUNCTION_} :: _server_secret_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _server_secret_offset);

    // param: _client_public, type: Buffer
    if (!buffer_exists(_client_public)) show_error($"{_GMFUNCTION_} :: _client_public expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_client_public), buffer_get_size(_client_public));

    // param: _client_public_offset, type: Int32
    if (!is_numeric(_client_public_offset)) show_error($"{_GMFUNCTION_} :: _client_public_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _client_public_offset);

    var __return_value__ = __sodium_kx_server_session_keys(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function sodium_kdf_keygen(_out, _offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __sodium_kdf_keygen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @param {Real} _subkey_size
 * @param {Real} _subkey_id
 * @param {String} _context
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @returns {Real}
 */
function sodium_kdf_derive_from_key(_out, _out_offset, _subkey_size, _subkey_id, _context, _key, _key_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    // param: _subkey_size, type: Int32
    if (!is_numeric(_subkey_size)) show_error($"{_GMFUNCTION_} :: _subkey_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _subkey_size);

    // param: _subkey_id, type: Float64
    if (!is_numeric(_subkey_id)) show_error($"{_GMFUNCTION_} :: _subkey_id expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _subkey_id);

    // param: _context, type: String
    if (!is_string(_context)) show_error($"{_GMFUNCTION_} :: _context expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_context));
    buffer_write(__args_buffer__, buffer_string, _context);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    var __return_value__ = __sodium_kdf_derive_from_key(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function sodium_secretstream_keygen(_out, _offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __sodium_secretstream_keygen(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @param {Id.Buffer} _header
 * @param {Real} _header_offset
 * @returns {Real}
 */
function sodium_secretstream_init_push(_key, _key_offset, _header, _header_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    // param: _header, type: Buffer
    if (!buffer_exists(_header)) show_error($"{_GMFUNCTION_} :: _header expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_header), buffer_get_size(_header));

    // param: _header_offset, type: Int32
    if (!is_numeric(_header_offset)) show_error($"{_GMFUNCTION_} :: _header_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _header_offset);

    var __return_value__ = __sodium_secretstream_init_push(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _handle
 * @param {Id.Buffer} _msg
 * @param {Real} _msg_offset
 * @param {Real} _msg_size
 * @param {Enum.SodiumStreamTag} _tag
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_secretstream_push(_handle, _msg, _msg_offset, _msg_size, _tag, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _msg, type: Buffer
    if (!buffer_exists(_msg)) show_error($"{_GMFUNCTION_} :: _msg expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_msg), buffer_get_size(_msg));

    // param: _msg_offset, type: Int32
    if (!is_numeric(_msg_offset)) show_error($"{_GMFUNCTION_} :: _msg_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_offset);

    // param: _msg_size, type: Int32
    if (!is_numeric(_msg_size)) show_error($"{_GMFUNCTION_} :: _msg_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _msg_size);

    // param: _tag, type: enum SodiumStreamTag

    if (!is_numeric(_tag)) show_error($"{_GMFUNCTION_} :: _tag expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tag);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_secretstream_push(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _header
 * @param {Real} _header_offset
 * @param {Id.Buffer} _key
 * @param {Real} _key_offset
 * @returns {Real}
 */
function sodium_secretstream_init_pull(_header, _header_offset, _key, _key_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _header, type: Buffer
    if (!buffer_exists(_header)) show_error($"{_GMFUNCTION_} :: _header expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_header), buffer_get_size(_header));

    // param: _header_offset, type: Int32
    if (!is_numeric(_header_offset)) show_error($"{_GMFUNCTION_} :: _header_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _header_offset);

    // param: _key, type: Buffer
    if (!buffer_exists(_key)) show_error($"{_GMFUNCTION_} :: _key expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_key), buffer_get_size(_key));

    // param: _key_offset, type: Int32
    if (!is_numeric(_key_offset)) show_error($"{_GMFUNCTION_} :: _key_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _key_offset);

    var __return_value__ = __sodium_secretstream_init_pull(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _handle
 * @param {Id.Buffer} _cipher
 * @param {Real} _cipher_offset
 * @param {Real} _cipher_size
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function sodium_secretstream_pull(_handle, _cipher, _cipher_offset, _cipher_size, _out, _out_offset)
{
    var __available__ = __GMSodium_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _handle, type: Int32
    if (!is_numeric(_handle)) show_error($"{_GMFUNCTION_} :: _handle expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _handle);

    // param: _cipher, type: Buffer
    if (!buffer_exists(_cipher)) show_error($"{_GMFUNCTION_} :: _cipher expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_cipher), buffer_get_size(_cipher));

    // param: _cipher_offset, type: Int32
    if (!is_numeric(_cipher_offset)) show_error($"{_GMFUNCTION_} :: _cipher_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cipher_offset);

    // param: _cipher_size, type: Int32
    if (!is_numeric(_cipher_size)) show_error($"{_GMFUNCTION_} :: _cipher_size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cipher_size);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMSodium_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __sodium_secretstream_pull(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sodium_secretstream_last_tag (no wrapper is required)


// Skipping function sodium_secretstream_rekey (no wrapper is required)


/// @ignore
function __GMSodium_get_decoders()
{
    static __decoders__ = [
        __SodiumReadyResult_decode,
        __SodiumPwhashResult_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMSodium_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMSodium_invocation_handler, __GMSodium_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMSodium_is_available()
{
    static __available__ = extension_exists("GMSodium");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export SodiumError, SodiumSize, SodiumPwhashLimit, SodiumPwhashAlg, SodiumBase64, SodiumStreamTag, SodiumReadyResult, SodiumPwhashResult, sodium_on_ready, sodium_randombytes_buf, sodium_randombytes_buf_deterministic, sodium_bin2hex, sodium_hex2bin, sodium_bin2base64, sodium_base642bin, sodium_base64_decoded_size, sodium_memcmp, sodium_compare, sodium_is_zero, sodium_memzero, sodium_increment, sodium_generichash, sodium_generichash_keyed, sodium_generichash_keygen, sodium_generichash_init_keyed, sodium_hash_update, sodium_hash_final, sodium_sha256, sodium_sha512, sodium_hmac_sha256, sodium_hmac_sha512, sodium_hmac_sha256_verify, sodium_hmac_sha512_verify, sodium_hmac_sha256_init, sodium_hmac_sha512_init, sodium_auth, sodium_auth_verify, sodium_auth_keygen, sodium_shorthash, sodium_pwhash_str_async, sodium_pwhash_str_verify_async, sodium_pwhash, sodium_secretbox_keygen, sodium_secretbox_easy, sodium_secretbox_open_easy, sodium_secretbox_encrypt_string, sodium_secretbox_decrypt_string, sodium_aead_keygen, sodium_aead_encrypt, sodium_aead_decrypt, sodium_aead_encrypt_string, sodium_aead_decrypt_string, sodium_box_keypair, sodium_box_seed_keypair, sodium_box_public_from_secret, sodium_box_easy, sodium_box_open_easy, sodium_box_seal, sodium_box_seal_open, sodium_box_seal_string, sodium_box_seal_open_string, sodium_sign_keypair, sodium_sign_seed_keypair, sodium_sign_public_from_secret, sodium_sign, sodium_sign_open, sodium_sign_detached, sodium_sign_verify_detached, sodium_sign_final_create, sodium_sign_final_verify, sodium_sign_string, sodium_sign_verify_string, sodium_kx_keypair, sodium_kx_seed_keypair, sodium_kx_client_session_keys, sodium_kx_server_session_keys, sodium_kdf_keygen, sodium_kdf_derive_from_key, sodium_secretstream_keygen, sodium_secretstream_init_push, sodium_secretstream_push, sodium_secretstream_init_pull, sodium_secretstream_pull
