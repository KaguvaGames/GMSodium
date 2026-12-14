// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMSodiumInternal_native.h"
#include "GMSodiumInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMSodium_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMSodium_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT double __EXT_NATIVE__sodium_init()
{
    auto&& __result = sodium_init();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_shutdown()
{
    sodium_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__sodium_is_ready()
{
    auto&& __result = sodium_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_on_ready(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = sodium_on_ready(callback);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_get_version()
{
    static std::string __result;
    __result = sodium_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_last_error_code()
{
    auto&& __result = sodium_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_last_error()
{
    static std::string __result;
    __result = sodium_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_handle_count()
{
    auto&& __result = sodium_handle_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_is_valid(double handle)
{
    auto&& __result = sodium_is_valid(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_free(double handle)
{
    auto&& __result = sodium_free(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_randombytes_buf(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_randombytes_buf(out, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_randombytes_buf_deterministic(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: seed, type: Buffer
    gm::wire::GMBuffer seed = __buffer_queue.front();
    __buffer_queue.pop();

    // field: seed_offset, type: Int32
    std::int32_t seed_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_randombytes_buf_deterministic(out, offset, size, seed, seed_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_randombytes_uniform(double upper_bound)
{
    auto&& __result = sodium_randombytes_uniform(static_cast<double>(upper_bound));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_randombytes_random()
{
    auto&& __result = sodium_randombytes_random();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_bin2hex(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    static std::string __result;
    __result = sodium_bin2hex(data, offset, size);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_hex2bin(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: hex, type: String
    std::string_view hex = gm::wire::codec::readValue<std::string_view>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_hex2bin(hex, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_bin2base64(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: variant, type: enum SodiumBase64
    gm_enums::SodiumBase64 variant = gm::wire::codec::readValue<gm_enums::SodiumBase64>(__br);

    static std::string __result;
    __result = sodium_bin2base64(data, offset, size, variant);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_base642bin(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: base64, type: String
    std::string_view base64 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: variant, type: enum SodiumBase64
    gm_enums::SodiumBase64 variant = gm::wire::codec::readValue<gm_enums::SodiumBase64>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_base642bin(base64, variant, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_base64_decoded_size(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: base64, type: String
    std::string_view base64 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: variant, type: enum SodiumBase64
    gm_enums::SodiumBase64 variant = gm::wire::codec::readValue<gm_enums::SodiumBase64>(__br);

    auto&& __result = sodium_base64_decoded_size(base64, variant);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_memcmp(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: a, type: Buffer
    gm::wire::GMBuffer a = __buffer_queue.front();
    __buffer_queue.pop();

    // field: a_offset, type: Int32
    std::int32_t a_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: b, type: Buffer
    gm::wire::GMBuffer b = __buffer_queue.front();
    __buffer_queue.pop();

    // field: b_offset, type: Int32
    std::int32_t b_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_memcmp(a, a_offset, b, b_offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_compare(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: a, type: Buffer
    gm::wire::GMBuffer a = __buffer_queue.front();
    __buffer_queue.pop();

    // field: a_offset, type: Int32
    std::int32_t a_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: b, type: Buffer
    gm::wire::GMBuffer b = __buffer_queue.front();
    __buffer_queue.pop();

    // field: b_offset, type: Int32
    std::int32_t b_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_compare(a, a_offset, b, b_offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_is_zero(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_is_zero(data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_memzero(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_memzero(data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_increment(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_increment(data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_generichash(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: hash_size, type: Int32
    std::int32_t hash_size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_generichash(data, offset, size, out, out_offset, hash_size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_generichash_keyed(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key_size, type: Int32
    std::int32_t key_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: hash_size, type: Int32
    std::int32_t hash_size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_generichash_keyed(data, offset, size, key, key_offset, key_size, out, out_offset, hash_size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_generichash_keygen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_generichash_keygen(out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_generichash_init(double hash_size)
{
    auto&& __result = sodium_generichash_init(static_cast<std::int32_t>(hash_size));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_generichash_init_keyed(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key_size, type: Int32
    std::int32_t key_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: hash_size, type: Int32
    std::int32_t hash_size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_generichash_init_keyed(key, key_offset, key_size, hash_size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_hash_update(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handle, type: Int32
    std::int32_t handle = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_hash_update(handle, data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_hash_final(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handle, type: Int32
    std::int32_t handle = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_hash_final(handle, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_generichash_string(char* text, double hash_size)
{
    static std::string __result;
    __result = sodium_generichash_string(text, static_cast<std::int32_t>(hash_size));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_sha256(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sha256(data, offset, size, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sha512(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sha512(data, offset, size, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sha256_init()
{
    auto&& __result = sodium_sha256_init();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sha512_init()
{
    auto&& __result = sodium_sha512_init();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_sha256_string(char* text)
{
    static std::string __result;
    __result = sodium_sha256_string(text);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__sodium_sha512_string(char* text)
{
    static std::string __result;
    __result = sodium_sha512_string(text);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_hmac_sha256(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key_size, type: Int32
    std::int32_t key_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_hmac_sha256(data, offset, size, key, key_offset, key_size, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_hmac_sha512(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key_size, type: Int32
    std::int32_t key_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_hmac_sha512(data, offset, size, key, key_offset, key_size, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_hmac_sha256_verify(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: mac, type: Buffer
    gm::wire::GMBuffer mac = __buffer_queue.front();
    __buffer_queue.pop();

    // field: mac_offset, type: Int32
    std::int32_t mac_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key_size, type: Int32
    std::int32_t key_size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_hmac_sha256_verify(mac, mac_offset, data, offset, size, key, key_offset, key_size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_hmac_sha512_verify(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: mac, type: Buffer
    gm::wire::GMBuffer mac = __buffer_queue.front();
    __buffer_queue.pop();

    // field: mac_offset, type: Int32
    std::int32_t mac_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key_size, type: Int32
    std::int32_t key_size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_hmac_sha512_verify(mac, mac_offset, data, offset, size, key, key_offset, key_size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_hmac_sha256_init(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key_size, type: Int32
    std::int32_t key_size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_hmac_sha256_init(key, key_offset, key_size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_hmac_sha512_init(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key_size, type: Int32
    std::int32_t key_size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_hmac_sha512_init(key, key_offset, key_size);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_hmac_sha256_string(char* text, char* key)
{
    static std::string __result;
    __result = sodium_hmac_sha256_string(text, key);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_auth(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_auth(data, offset, size, key, key_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_auth_verify(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: mac, type: Buffer
    gm::wire::GMBuffer mac = __buffer_queue.front();
    __buffer_queue.pop();

    // field: mac_offset, type: Int32
    std::int32_t mac_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_auth_verify(mac, mac_offset, data, offset, size, key, key_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_auth_keygen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_auth_keygen(out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_shorthash(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_shorthash(data, offset, size, key, key_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_pwhash_str(char* password, double opslimit, double memlimit)
{
    static std::string __result;
    __result = sodium_pwhash_str(password, static_cast<double>(opslimit), static_cast<double>(memlimit));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_pwhash_str_verify(char* hash, char* password)
{
    auto&& __result = sodium_pwhash_str_verify(hash, password);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_pwhash_str_needs_rehash(char* hash, double opslimit, double memlimit)
{
    auto&& __result = sodium_pwhash_str_needs_rehash(hash, static_cast<double>(opslimit), static_cast<double>(memlimit));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_pwhash_str_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: password, type: String
    std::string_view password = gm::wire::codec::readValue<std::string_view>(__br);

    // field: opslimit, type: Float64
    double opslimit = gm::wire::codec::readValue<double>(__br);

    // field: memlimit, type: Float64
    double memlimit = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = sodium_pwhash_str_async(password, opslimit, memlimit, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_pwhash_str_verify_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: hash, type: String
    std::string_view hash = gm::wire::codec::readValue<std::string_view>(__br);

    // field: password, type: String
    std::string_view password = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = sodium_pwhash_str_verify_async(hash, password, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_pwhash(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key_size, type: Int32
    std::int32_t key_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: password, type: String
    std::string_view password = gm::wire::codec::readValue<std::string_view>(__br);

    // field: salt, type: Buffer
    gm::wire::GMBuffer salt = __buffer_queue.front();
    __buffer_queue.pop();

    // field: salt_offset, type: Int32
    std::int32_t salt_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: opslimit, type: Float64
    double opslimit = gm::wire::codec::readValue<double>(__br);

    // field: memlimit, type: Float64
    double memlimit = gm::wire::codec::readValue<double>(__br);

    // field: alg, type: enum SodiumPwhashAlg
    gm_enums::SodiumPwhashAlg alg = gm::wire::codec::readValue<gm_enums::SodiumPwhashAlg>(__br);

    auto&& __result = sodium_pwhash(out, out_offset, key_size, password, salt, salt_offset, opslimit, memlimit, alg);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_secretbox_keygen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_secretbox_keygen(out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_secretbox_easy(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: msg, type: Buffer
    gm::wire::GMBuffer msg = __buffer_queue.front();
    __buffer_queue.pop();

    // field: msg_offset, type: Int32
    std::int32_t msg_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: msg_size, type: Int32
    std::int32_t msg_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: nonce, type: Buffer
    gm::wire::GMBuffer nonce = __buffer_queue.front();
    __buffer_queue.pop();

    // field: nonce_offset, type: Int32
    std::int32_t nonce_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_secretbox_easy(msg, msg_offset, msg_size, nonce, nonce_offset, key, key_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_secretbox_open_easy(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: cipher, type: Buffer
    gm::wire::GMBuffer cipher = __buffer_queue.front();
    __buffer_queue.pop();

    // field: cipher_offset, type: Int32
    std::int32_t cipher_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cipher_size, type: Int32
    std::int32_t cipher_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: nonce, type: Buffer
    gm::wire::GMBuffer nonce = __buffer_queue.front();
    __buffer_queue.pop();

    // field: nonce_offset, type: Int32
    std::int32_t nonce_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_secretbox_open_easy(cipher, cipher_offset, cipher_size, nonce, nonce_offset, key, key_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_secretbox_encrypt_string(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: text, type: String
    std::string_view text = gm::wire::codec::readValue<std::string_view>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    static std::string __result;
    __result = sodium_secretbox_encrypt_string(text, key, key_offset);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__sodium_secretbox_decrypt_string(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: base64, type: String
    std::string_view base64 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    static std::string __result;
    __result = sodium_secretbox_decrypt_string(base64, key, key_offset);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_aead_keygen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_aead_keygen(out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_aead_encrypt(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: msg, type: Buffer
    gm::wire::GMBuffer msg = __buffer_queue.front();
    __buffer_queue.pop();

    // field: msg_offset, type: Int32
    std::int32_t msg_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: msg_size, type: Int32
    std::int32_t msg_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: ad, type: Buffer
    gm::wire::GMBuffer ad = __buffer_queue.front();
    __buffer_queue.pop();

    // field: ad_offset, type: Int32
    std::int32_t ad_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: ad_size, type: Int32
    std::int32_t ad_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: nonce, type: Buffer
    gm::wire::GMBuffer nonce = __buffer_queue.front();
    __buffer_queue.pop();

    // field: nonce_offset, type: Int32
    std::int32_t nonce_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_aead_encrypt(msg, msg_offset, msg_size, ad, ad_offset, ad_size, nonce, nonce_offset, key, key_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_aead_decrypt(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: cipher, type: Buffer
    gm::wire::GMBuffer cipher = __buffer_queue.front();
    __buffer_queue.pop();

    // field: cipher_offset, type: Int32
    std::int32_t cipher_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cipher_size, type: Int32
    std::int32_t cipher_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: ad, type: Buffer
    gm::wire::GMBuffer ad = __buffer_queue.front();
    __buffer_queue.pop();

    // field: ad_offset, type: Int32
    std::int32_t ad_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: ad_size, type: Int32
    std::int32_t ad_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: nonce, type: Buffer
    gm::wire::GMBuffer nonce = __buffer_queue.front();
    __buffer_queue.pop();

    // field: nonce_offset, type: Int32
    std::int32_t nonce_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_aead_decrypt(cipher, cipher_offset, cipher_size, ad, ad_offset, ad_size, nonce, nonce_offset, key, key_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_aead_encrypt_string(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: text, type: String
    std::string_view text = gm::wire::codec::readValue<std::string_view>(__br);

    // field: ad, type: String
    std::string_view ad = gm::wire::codec::readValue<std::string_view>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    static std::string __result;
    __result = sodium_aead_encrypt_string(text, ad, key, key_offset);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__sodium_aead_decrypt_string(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: base64, type: String
    std::string_view base64 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: ad, type: String
    std::string_view ad = gm::wire::codec::readValue<std::string_view>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    static std::string __result;
    __result = sodium_aead_decrypt_string(base64, ad, key, key_offset);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_box_keypair(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_box_keypair(public_key, public_offset, secret_key, secret_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_box_seed_keypair(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: seed, type: Buffer
    gm::wire::GMBuffer seed = __buffer_queue.front();
    __buffer_queue.pop();

    // field: seed_offset, type: Int32
    std::int32_t seed_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_box_seed_keypair(public_key, public_offset, secret_key, secret_offset, seed, seed_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_box_public_from_secret(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_box_public_from_secret(secret_key, secret_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_box_easy(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: msg, type: Buffer
    gm::wire::GMBuffer msg = __buffer_queue.front();
    __buffer_queue.pop();

    // field: msg_offset, type: Int32
    std::int32_t msg_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: msg_size, type: Int32
    std::int32_t msg_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: nonce, type: Buffer
    gm::wire::GMBuffer nonce = __buffer_queue.front();
    __buffer_queue.pop();

    // field: nonce_offset, type: Int32
    std::int32_t nonce_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_box_easy(msg, msg_offset, msg_size, nonce, nonce_offset, public_key, public_offset, secret_key, secret_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_box_open_easy(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: cipher, type: Buffer
    gm::wire::GMBuffer cipher = __buffer_queue.front();
    __buffer_queue.pop();

    // field: cipher_offset, type: Int32
    std::int32_t cipher_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cipher_size, type: Int32
    std::int32_t cipher_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: nonce, type: Buffer
    gm::wire::GMBuffer nonce = __buffer_queue.front();
    __buffer_queue.pop();

    // field: nonce_offset, type: Int32
    std::int32_t nonce_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_box_open_easy(cipher, cipher_offset, cipher_size, nonce, nonce_offset, public_key, public_offset, secret_key, secret_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_box_seal(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: msg, type: Buffer
    gm::wire::GMBuffer msg = __buffer_queue.front();
    __buffer_queue.pop();

    // field: msg_offset, type: Int32
    std::int32_t msg_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: msg_size, type: Int32
    std::int32_t msg_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_box_seal(msg, msg_offset, msg_size, public_key, public_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_box_seal_open(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: cipher, type: Buffer
    gm::wire::GMBuffer cipher = __buffer_queue.front();
    __buffer_queue.pop();

    // field: cipher_offset, type: Int32
    std::int32_t cipher_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cipher_size, type: Int32
    std::int32_t cipher_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_box_seal_open(cipher, cipher_offset, cipher_size, public_key, public_offset, secret_key, secret_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_box_seal_string(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: text, type: String
    std::string_view text = gm::wire::codec::readValue<std::string_view>(__br);

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    static std::string __result;
    __result = sodium_box_seal_string(text, public_key, public_offset);
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__sodium_box_seal_open_string(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: base64, type: String
    std::string_view base64 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    static std::string __result;
    __result = sodium_box_seal_open_string(base64, public_key, public_offset, secret_key, secret_offset);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_sign_keypair(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sign_keypair(public_key, public_offset, secret_key, secret_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sign_seed_keypair(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: seed, type: Buffer
    gm::wire::GMBuffer seed = __buffer_queue.front();
    __buffer_queue.pop();

    // field: seed_offset, type: Int32
    std::int32_t seed_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sign_seed_keypair(public_key, public_offset, secret_key, secret_offset, seed, seed_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sign_public_from_secret(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sign_public_from_secret(secret_key, secret_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sign(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: msg, type: Buffer
    gm::wire::GMBuffer msg = __buffer_queue.front();
    __buffer_queue.pop();

    // field: msg_offset, type: Int32
    std::int32_t msg_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: msg_size, type: Int32
    std::int32_t msg_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sign(msg, msg_offset, msg_size, secret_key, secret_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sign_open(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: signed_msg, type: Buffer
    gm::wire::GMBuffer signed_msg = __buffer_queue.front();
    __buffer_queue.pop();

    // field: signed_offset, type: Int32
    std::int32_t signed_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: signed_size, type: Int32
    std::int32_t signed_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sign_open(signed_msg, signed_offset, signed_size, public_key, public_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sign_detached(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: msg, type: Buffer
    gm::wire::GMBuffer msg = __buffer_queue.front();
    __buffer_queue.pop();

    // field: msg_offset, type: Int32
    std::int32_t msg_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: msg_size, type: Int32
    std::int32_t msg_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sign_detached(msg, msg_offset, msg_size, secret_key, secret_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sign_verify_detached(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: signature, type: Buffer
    gm::wire::GMBuffer signature = __buffer_queue.front();
    __buffer_queue.pop();

    // field: signature_offset, type: Int32
    std::int32_t signature_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: msg, type: Buffer
    gm::wire::GMBuffer msg = __buffer_queue.front();
    __buffer_queue.pop();

    // field: msg_offset, type: Int32
    std::int32_t msg_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: msg_size, type: Int32
    std::int32_t msg_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sign_verify_detached(signature, signature_offset, msg, msg_offset, msg_size, public_key, public_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sign_init()
{
    auto&& __result = sodium_sign_init();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sign_final_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handle, type: Int32
    std::int32_t handle = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sign_final_create(handle, secret_key, secret_offset, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_sign_final_verify(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handle, type: Int32
    std::int32_t handle = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: signature, type: Buffer
    gm::wire::GMBuffer signature = __buffer_queue.front();
    __buffer_queue.pop();

    // field: signature_offset, type: Int32
    std::int32_t signature_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sign_final_verify(handle, signature, signature_offset, public_key, public_offset);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sodium_sign_string(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: text, type: String
    std::string_view text = gm::wire::codec::readValue<std::string_view>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    static std::string __result;
    __result = sodium_sign_string(text, secret_key, secret_offset);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sodium_sign_verify_string(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: signature_base64, type: String
    std::string_view signature_base64 = gm::wire::codec::readValue<std::string_view>(__br);

    // field: text, type: String
    std::string_view text = gm::wire::codec::readValue<std::string_view>(__br);

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_sign_verify_string(signature_base64, text, public_key, public_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_kx_keypair(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_kx_keypair(public_key, public_offset, secret_key, secret_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_kx_seed_keypair(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: public_key, type: Buffer
    gm::wire::GMBuffer public_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: public_offset, type: Int32
    std::int32_t public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: secret_key, type: Buffer
    gm::wire::GMBuffer secret_key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: secret_offset, type: Int32
    std::int32_t secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: seed, type: Buffer
    gm::wire::GMBuffer seed = __buffer_queue.front();
    __buffer_queue.pop();

    // field: seed_offset, type: Int32
    std::int32_t seed_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_kx_seed_keypair(public_key, public_offset, secret_key, secret_offset, seed, seed_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_kx_client_session_keys(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: rx, type: Buffer
    gm::wire::GMBuffer rx = __buffer_queue.front();
    __buffer_queue.pop();

    // field: rx_offset, type: Int32
    std::int32_t rx_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: tx, type: Buffer
    gm::wire::GMBuffer tx = __buffer_queue.front();
    __buffer_queue.pop();

    // field: tx_offset, type: Int32
    std::int32_t tx_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: client_public, type: Buffer
    gm::wire::GMBuffer client_public = __buffer_queue.front();
    __buffer_queue.pop();

    // field: client_public_offset, type: Int32
    std::int32_t client_public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: client_secret, type: Buffer
    gm::wire::GMBuffer client_secret = __buffer_queue.front();
    __buffer_queue.pop();

    // field: client_secret_offset, type: Int32
    std::int32_t client_secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: server_public, type: Buffer
    gm::wire::GMBuffer server_public = __buffer_queue.front();
    __buffer_queue.pop();

    // field: server_public_offset, type: Int32
    std::int32_t server_public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_kx_client_session_keys(rx, rx_offset, tx, tx_offset, client_public, client_public_offset, client_secret, client_secret_offset, server_public, server_public_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_kx_server_session_keys(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: rx, type: Buffer
    gm::wire::GMBuffer rx = __buffer_queue.front();
    __buffer_queue.pop();

    // field: rx_offset, type: Int32
    std::int32_t rx_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: tx, type: Buffer
    gm::wire::GMBuffer tx = __buffer_queue.front();
    __buffer_queue.pop();

    // field: tx_offset, type: Int32
    std::int32_t tx_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: server_public, type: Buffer
    gm::wire::GMBuffer server_public = __buffer_queue.front();
    __buffer_queue.pop();

    // field: server_public_offset, type: Int32
    std::int32_t server_public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: server_secret, type: Buffer
    gm::wire::GMBuffer server_secret = __buffer_queue.front();
    __buffer_queue.pop();

    // field: server_secret_offset, type: Int32
    std::int32_t server_secret_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: client_public, type: Buffer
    gm::wire::GMBuffer client_public = __buffer_queue.front();
    __buffer_queue.pop();

    // field: client_public_offset, type: Int32
    std::int32_t client_public_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_kx_server_session_keys(rx, rx_offset, tx, tx_offset, server_public, server_public_offset, server_secret, server_secret_offset, client_public, client_public_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_kdf_keygen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_kdf_keygen(out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_kdf_derive_from_key(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: subkey_size, type: Int32
    std::int32_t subkey_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: subkey_id, type: Float64
    double subkey_id = gm::wire::codec::readValue<double>(__br);

    // field: context, type: String
    std::string_view context = gm::wire::codec::readValue<std::string_view>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_kdf_derive_from_key(out, out_offset, subkey_size, subkey_id, context, key, key_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_secretstream_keygen(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_secretstream_keygen(out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_secretstream_init_push(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: header, type: Buffer
    gm::wire::GMBuffer header = __buffer_queue.front();
    __buffer_queue.pop();

    // field: header_offset, type: Int32
    std::int32_t header_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_secretstream_init_push(key, key_offset, header, header_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_secretstream_push(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handle, type: Int32
    std::int32_t handle = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: msg, type: Buffer
    gm::wire::GMBuffer msg = __buffer_queue.front();
    __buffer_queue.pop();

    // field: msg_offset, type: Int32
    std::int32_t msg_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: msg_size, type: Int32
    std::int32_t msg_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: tag, type: enum SodiumStreamTag
    gm_enums::SodiumStreamTag tag = gm::wire::codec::readValue<gm_enums::SodiumStreamTag>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_secretstream_push(handle, msg, msg_offset, msg_size, tag, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_secretstream_init_pull(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: header, type: Buffer
    gm::wire::GMBuffer header = __buffer_queue.front();
    __buffer_queue.pop();

    // field: header_offset, type: Int32
    std::int32_t header_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: key, type: Buffer
    gm::wire::GMBuffer key = __buffer_queue.front();
    __buffer_queue.pop();

    // field: key_offset, type: Int32
    std::int32_t key_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_secretstream_init_pull(header, header_offset, key, key_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_secretstream_pull(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: handle, type: Int32
    std::int32_t handle = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cipher, type: Buffer
    gm::wire::GMBuffer cipher = __buffer_queue.front();
    __buffer_queue.pop();

    // field: cipher_offset, type: Int32
    std::int32_t cipher_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cipher_size, type: Int32
    std::int32_t cipher_size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = sodium_secretstream_pull(handle, cipher, cipher_offset, cipher_size, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_secretstream_last_tag(double handle)
{
    auto&& __result = sodium_secretstream_last_tag(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sodium_secretstream_rekey(double handle)
{
    auto&& __result = sodium_secretstream_rekey(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

