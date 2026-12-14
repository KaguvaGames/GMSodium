// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class SodiumError : std::int32_t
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
    };

    enum class SodiumSize : std::int32_t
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
    };

    enum class SodiumPwhashLimit : std::int32_t
    {
        OpsMin = 1,
        OpsInteractive = 2,
        OpsModerate = 3,
        OpsSensitive = 4,
        MemMin = 8192,
        MemInteractive = 67108864,
        MemModerate = 268435456,
        MemSensitive = 1073741824
    };

    enum class SodiumPwhashAlg : std::int32_t
    {
        Argon2i13 = 1,
        Argon2id13 = 2
    };

    enum class SodiumBase64 : std::int32_t
    {
        Original = 1,
        OriginalNoPadding = 3,
        UrlSafe = 5,
        UrlSafeNoPadding = 7
    };

    enum class SodiumStreamTag : std::int32_t
    {
        Message = 0,
        Push = 1,
        Rekey = 2,
        Final = 3
    };

}


namespace gm_structs
{
    struct SodiumReadyResult;
    struct SodiumPwhashResult;

    struct SodiumReadyResult
    {
        bool success;
        gm_enums::SodiumError error;
        std::string message;
        std::string version;
    };

    struct SodiumPwhashResult
    {
        std::int32_t request;
        bool success;
        gm_enums::SodiumError error;
        std::string message;
        std::string hash;
        bool valid;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::SodiumReadyResult>(gm::byteio::IByteWriter& _buf, const gm_structs::SodiumReadyResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.version);
    }

    template<>
    inline gm_structs::SodiumReadyResult readValue<gm_structs::SodiumReadyResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SodiumReadyResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<gm_enums::SodiumError>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.version = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SodiumPwhashResult>(gm::byteio::IByteWriter& _buf, const gm_structs::SodiumPwhashResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.request);
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.hash);
        gm::wire::codec::writeValue(_buf, obj.valid);
    }

    template<>
    inline gm_structs::SodiumPwhashResult readValue<gm_structs::SodiumPwhashResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SodiumPwhashResult obj;
        obj.request = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<gm_enums::SodiumError>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.hash = gm::wire::codec::readValue<std::string>(_buf);
        obj.valid = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::SodiumReadyResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::SodiumPwhashResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

}

std::int32_t sodium_init();
void sodium_shutdown();
bool sodium_is_ready();
std::int32_t sodium_on_ready(const gm::wire::GMFunction& callback);
std::string sodium_get_version();
std::int32_t sodium_last_error_code();
std::string sodium_last_error();
std::int32_t sodium_handle_count();
bool sodium_is_valid(std::int32_t handle);
std::int32_t sodium_free(std::int32_t handle);
std::int32_t sodium_randombytes_buf(gm::wire::GMBuffer out, std::int32_t offset, std::int32_t size);
std::int32_t sodium_randombytes_buf_deterministic(gm::wire::GMBuffer out, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer seed, std::int32_t seed_offset);
double sodium_randombytes_uniform(double upper_bound);
double sodium_randombytes_random();
std::string sodium_bin2hex(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t sodium_hex2bin(std::string_view hex, gm::wire::GMBuffer out, std::int32_t offset);
std::string sodium_bin2base64(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm_enums::SodiumBase64 variant);
std::int32_t sodium_base642bin(std::string_view base64, gm_enums::SodiumBase64 variant, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t sodium_base64_decoded_size(std::string_view base64, gm_enums::SodiumBase64 variant);
bool sodium_memcmp(gm::wire::GMBuffer a, std::int32_t a_offset, gm::wire::GMBuffer b, std::int32_t b_offset, std::int32_t size);
std::int32_t sodium_compare(gm::wire::GMBuffer a, std::int32_t a_offset, gm::wire::GMBuffer b, std::int32_t b_offset, std::int32_t size);
bool sodium_is_zero(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t sodium_memzero(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t sodium_increment(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t sodium_generichash(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer out, std::int32_t out_offset, std::int32_t hash_size);
std::int32_t sodium_generichash_keyed(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer key, std::int32_t key_offset, std::int32_t key_size, gm::wire::GMBuffer out, std::int32_t out_offset, std::int32_t hash_size);
std::int32_t sodium_generichash_keygen(gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t sodium_generichash_init(std::int32_t hash_size);
std::int32_t sodium_generichash_init_keyed(gm::wire::GMBuffer key, std::int32_t key_offset, std::int32_t key_size, std::int32_t hash_size);
std::int32_t sodium_hash_update(std::int32_t handle, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t sodium_hash_final(std::int32_t handle, gm::wire::GMBuffer out, std::int32_t out_offset);
std::string sodium_generichash_string(std::string_view text, std::int32_t hash_size);
std::int32_t sodium_sha256(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_sha512(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_sha256_init();
std::int32_t sodium_sha512_init();
std::string sodium_sha256_string(std::string_view text);
std::string sodium_sha512_string(std::string_view text);
std::int32_t sodium_hmac_sha256(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer key, std::int32_t key_offset, std::int32_t key_size, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_hmac_sha512(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer key, std::int32_t key_offset, std::int32_t key_size, gm::wire::GMBuffer out, std::int32_t out_offset);
bool sodium_hmac_sha256_verify(gm::wire::GMBuffer mac, std::int32_t mac_offset, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer key, std::int32_t key_offset, std::int32_t key_size);
bool sodium_hmac_sha512_verify(gm::wire::GMBuffer mac, std::int32_t mac_offset, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer key, std::int32_t key_offset, std::int32_t key_size);
std::int32_t sodium_hmac_sha256_init(gm::wire::GMBuffer key, std::int32_t key_offset, std::int32_t key_size);
std::int32_t sodium_hmac_sha512_init(gm::wire::GMBuffer key, std::int32_t key_offset, std::int32_t key_size);
std::string sodium_hmac_sha256_string(std::string_view text, std::string_view key);
std::int32_t sodium_auth(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer key, std::int32_t key_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
bool sodium_auth_verify(gm::wire::GMBuffer mac, std::int32_t mac_offset, gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer key, std::int32_t key_offset);
std::int32_t sodium_auth_keygen(gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t sodium_shorthash(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size, gm::wire::GMBuffer key, std::int32_t key_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::string sodium_pwhash_str(std::string_view password, double opslimit, double memlimit);
bool sodium_pwhash_str_verify(std::string_view hash, std::string_view password);
std::int32_t sodium_pwhash_str_needs_rehash(std::string_view hash, double opslimit, double memlimit);
std::int32_t sodium_pwhash_str_async(std::string_view password, double opslimit, double memlimit, const gm::wire::GMFunction& callback);
std::int32_t sodium_pwhash_str_verify_async(std::string_view hash, std::string_view password, const gm::wire::GMFunction& callback);
std::int32_t sodium_pwhash(gm::wire::GMBuffer out, std::int32_t out_offset, std::int32_t key_size, std::string_view password, gm::wire::GMBuffer salt, std::int32_t salt_offset, double opslimit, double memlimit, gm_enums::SodiumPwhashAlg alg);
std::int32_t sodium_secretbox_keygen(gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t sodium_secretbox_easy(gm::wire::GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, gm::wire::GMBuffer nonce, std::int32_t nonce_offset, gm::wire::GMBuffer key, std::int32_t key_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_secretbox_open_easy(gm::wire::GMBuffer cipher, std::int32_t cipher_offset, std::int32_t cipher_size, gm::wire::GMBuffer nonce, std::int32_t nonce_offset, gm::wire::GMBuffer key, std::int32_t key_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::string sodium_secretbox_encrypt_string(std::string_view text, gm::wire::GMBuffer key, std::int32_t key_offset);
std::string sodium_secretbox_decrypt_string(std::string_view base64, gm::wire::GMBuffer key, std::int32_t key_offset);
std::int32_t sodium_aead_keygen(gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t sodium_aead_encrypt(gm::wire::GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, gm::wire::GMBuffer ad, std::int32_t ad_offset, std::int32_t ad_size, gm::wire::GMBuffer nonce, std::int32_t nonce_offset, gm::wire::GMBuffer key, std::int32_t key_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_aead_decrypt(gm::wire::GMBuffer cipher, std::int32_t cipher_offset, std::int32_t cipher_size, gm::wire::GMBuffer ad, std::int32_t ad_offset, std::int32_t ad_size, gm::wire::GMBuffer nonce, std::int32_t nonce_offset, gm::wire::GMBuffer key, std::int32_t key_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::string sodium_aead_encrypt_string(std::string_view text, std::string_view ad, gm::wire::GMBuffer key, std::int32_t key_offset);
std::string sodium_aead_decrypt_string(std::string_view base64, std::string_view ad, gm::wire::GMBuffer key, std::int32_t key_offset);
std::int32_t sodium_box_keypair(gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer secret_key, std::int32_t secret_offset);
std::int32_t sodium_box_seed_keypair(gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer seed, std::int32_t seed_offset);
std::int32_t sodium_box_public_from_secret(gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_box_easy(gm::wire::GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, gm::wire::GMBuffer nonce, std::int32_t nonce_offset, gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_box_open_easy(gm::wire::GMBuffer cipher, std::int32_t cipher_offset, std::int32_t cipher_size, gm::wire::GMBuffer nonce, std::int32_t nonce_offset, gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_box_seal(gm::wire::GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_box_seal_open(gm::wire::GMBuffer cipher, std::int32_t cipher_offset, std::int32_t cipher_size, gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::string sodium_box_seal_string(std::string_view text, gm::wire::GMBuffer public_key, std::int32_t public_offset);
std::string sodium_box_seal_open_string(std::string_view base64, gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer secret_key, std::int32_t secret_offset);
std::int32_t sodium_sign_keypair(gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer secret_key, std::int32_t secret_offset);
std::int32_t sodium_sign_seed_keypair(gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer seed, std::int32_t seed_offset);
std::int32_t sodium_sign_public_from_secret(gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_sign(gm::wire::GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_sign_open(gm::wire::GMBuffer signed_msg, std::int32_t signed_offset, std::int32_t signed_size, gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_sign_detached(gm::wire::GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
bool sodium_sign_verify_detached(gm::wire::GMBuffer signature, std::int32_t signature_offset, gm::wire::GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, gm::wire::GMBuffer public_key, std::int32_t public_offset);
std::int32_t sodium_sign_init();
std::int32_t sodium_sign_final_create(std::int32_t handle, gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer out, std::int32_t out_offset);
bool sodium_sign_final_verify(std::int32_t handle, gm::wire::GMBuffer signature, std::int32_t signature_offset, gm::wire::GMBuffer public_key, std::int32_t public_offset);
std::string sodium_sign_string(std::string_view text, gm::wire::GMBuffer secret_key, std::int32_t secret_offset);
bool sodium_sign_verify_string(std::string_view signature_base64, std::string_view text, gm::wire::GMBuffer public_key, std::int32_t public_offset);
std::int32_t sodium_kx_keypair(gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer secret_key, std::int32_t secret_offset);
std::int32_t sodium_kx_seed_keypair(gm::wire::GMBuffer public_key, std::int32_t public_offset, gm::wire::GMBuffer secret_key, std::int32_t secret_offset, gm::wire::GMBuffer seed, std::int32_t seed_offset);
std::int32_t sodium_kx_client_session_keys(gm::wire::GMBuffer rx, std::int32_t rx_offset, gm::wire::GMBuffer tx, std::int32_t tx_offset, gm::wire::GMBuffer client_public, std::int32_t client_public_offset, gm::wire::GMBuffer client_secret, std::int32_t client_secret_offset, gm::wire::GMBuffer server_public, std::int32_t server_public_offset);
std::int32_t sodium_kx_server_session_keys(gm::wire::GMBuffer rx, std::int32_t rx_offset, gm::wire::GMBuffer tx, std::int32_t tx_offset, gm::wire::GMBuffer server_public, std::int32_t server_public_offset, gm::wire::GMBuffer server_secret, std::int32_t server_secret_offset, gm::wire::GMBuffer client_public, std::int32_t client_public_offset);
std::int32_t sodium_kdf_keygen(gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t sodium_kdf_derive_from_key(gm::wire::GMBuffer out, std::int32_t out_offset, std::int32_t subkey_size, double subkey_id, std::string_view context, gm::wire::GMBuffer key, std::int32_t key_offset);
std::int32_t sodium_secretstream_keygen(gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t sodium_secretstream_init_push(gm::wire::GMBuffer key, std::int32_t key_offset, gm::wire::GMBuffer header, std::int32_t header_offset);
std::int32_t sodium_secretstream_push(std::int32_t handle, gm::wire::GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, gm_enums::SodiumStreamTag tag, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_secretstream_init_pull(gm::wire::GMBuffer header, std::int32_t header_offset, gm::wire::GMBuffer key, std::int32_t key_offset);
std::int32_t sodium_secretstream_pull(std::int32_t handle, gm::wire::GMBuffer cipher, std::int32_t cipher_offset, std::int32_t cipher_size, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t sodium_secretstream_last_tag(std::int32_t handle);
std::int32_t sodium_secretstream_rekey(std::int32_t handle);
