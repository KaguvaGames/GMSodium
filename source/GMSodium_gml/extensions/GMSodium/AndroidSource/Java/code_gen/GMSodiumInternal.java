package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMSodiumBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMSodiumInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMSodium_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMSodium_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMSodium_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMSodium_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_init()
    {
        return __EXT_JNI__sodium_init();
    }
    public double __EXT_NATIVE__sodium_shutdown()
    {
        return __EXT_JNI__sodium_shutdown();
    }
    public double __EXT_NATIVE__sodium_is_ready()
    {
        return __EXT_JNI__sodium_is_ready();
    }
    public double __EXT_NATIVE__sodium_on_ready(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_on_ready(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_get_version()
    {
        return __EXT_JNI__sodium_get_version();
    }
    public double __EXT_NATIVE__sodium_last_error_code()
    {
        return __EXT_JNI__sodium_last_error_code();
    }
    public String __EXT_NATIVE__sodium_last_error()
    {
        return __EXT_JNI__sodium_last_error();
    }
    public double __EXT_NATIVE__sodium_handle_count()
    {
        return __EXT_JNI__sodium_handle_count();
    }
    public double __EXT_NATIVE__sodium_is_valid(double handle)
    {
        return __EXT_JNI__sodium_is_valid(handle);
    }
    public double __EXT_NATIVE__sodium_free(double handle)
    {
        return __EXT_JNI__sodium_free(handle);
    }
    public double __EXT_NATIVE__sodium_randombytes_buf(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_randombytes_buf(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_randombytes_buf_deterministic(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_randombytes_buf_deterministic(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_randombytes_uniform(double upper_bound)
    {
        return __EXT_JNI__sodium_randombytes_uniform(upper_bound);
    }
    public double __EXT_NATIVE__sodium_randombytes_random()
    {
        return __EXT_JNI__sodium_randombytes_random();
    }
    public String __EXT_NATIVE__sodium_bin2hex(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_bin2hex(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_hex2bin(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_hex2bin(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_bin2base64(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_bin2base64(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_base642bin(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_base642bin(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_base64_decoded_size(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_base64_decoded_size(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_memcmp(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_memcmp(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_compare(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_compare(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_is_zero(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_is_zero(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_memzero(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_memzero(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_increment(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_increment(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_generichash(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_generichash(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_generichash_keyed(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_generichash_keyed(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_generichash_keygen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_generichash_keygen(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_generichash_init(double hash_size)
    {
        return __EXT_JNI__sodium_generichash_init(hash_size);
    }
    public double __EXT_NATIVE__sodium_generichash_init_keyed(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_generichash_init_keyed(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_hash_update(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_hash_update(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_hash_final(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_hash_final(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_generichash_string(String text, double hash_size)
    {
        return __EXT_JNI__sodium_generichash_string(text, hash_size);
    }
    public double __EXT_NATIVE__sodium_sha256(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sha256(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sha512(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sha512(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sha256_init()
    {
        return __EXT_JNI__sodium_sha256_init();
    }
    public double __EXT_NATIVE__sodium_sha512_init()
    {
        return __EXT_JNI__sodium_sha512_init();
    }
    public String __EXT_NATIVE__sodium_sha256_string(String text)
    {
        return __EXT_JNI__sodium_sha256_string(text);
    }
    public String __EXT_NATIVE__sodium_sha512_string(String text)
    {
        return __EXT_JNI__sodium_sha512_string(text);
    }
    public double __EXT_NATIVE__sodium_hmac_sha256(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_hmac_sha256(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_hmac_sha512(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_hmac_sha512(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_hmac_sha256_verify(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_hmac_sha256_verify(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_hmac_sha512_verify(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_hmac_sha512_verify(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_hmac_sha256_init(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_hmac_sha256_init(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_hmac_sha512_init(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_hmac_sha512_init(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_hmac_sha256_string(String text, String key)
    {
        return __EXT_JNI__sodium_hmac_sha256_string(text, key);
    }
    public double __EXT_NATIVE__sodium_auth(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_auth(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_auth_verify(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_auth_verify(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_auth_keygen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_auth_keygen(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_shorthash(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_shorthash(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_pwhash_str(String password, double opslimit, double memlimit)
    {
        return __EXT_JNI__sodium_pwhash_str(password, opslimit, memlimit);
    }
    public double __EXT_NATIVE__sodium_pwhash_str_verify(String hash, String password)
    {
        return __EXT_JNI__sodium_pwhash_str_verify(hash, password);
    }
    public double __EXT_NATIVE__sodium_pwhash_str_needs_rehash(String hash, double opslimit, double memlimit)
    {
        return __EXT_JNI__sodium_pwhash_str_needs_rehash(hash, opslimit, memlimit);
    }
    public double __EXT_NATIVE__sodium_pwhash_str_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_pwhash_str_async(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_pwhash_str_verify_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_pwhash_str_verify_async(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_pwhash(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_pwhash(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_secretbox_keygen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_secretbox_keygen(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_secretbox_easy(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_secretbox_easy(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_secretbox_open_easy(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_secretbox_open_easy(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_secretbox_encrypt_string(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_secretbox_encrypt_string(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_secretbox_decrypt_string(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_secretbox_decrypt_string(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_aead_keygen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_aead_keygen(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_aead_encrypt(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_aead_encrypt(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_aead_decrypt(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_aead_decrypt(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_aead_encrypt_string(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_aead_encrypt_string(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_aead_decrypt_string(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_aead_decrypt_string(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_box_keypair(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_box_keypair(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_box_seed_keypair(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_box_seed_keypair(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_box_public_from_secret(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_box_public_from_secret(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_box_easy(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_box_easy(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_box_open_easy(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_box_open_easy(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_box_seal(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_box_seal(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_box_seal_open(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_box_seal_open(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_box_seal_string(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_box_seal_string(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_box_seal_open_string(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_box_seal_open_string(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sign_keypair(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign_keypair(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sign_seed_keypair(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign_seed_keypair(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sign_public_from_secret(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign_public_from_secret(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sign(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sign_open(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign_open(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sign_detached(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign_detached(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sign_verify_detached(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign_verify_detached(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sign_init()
    {
        return __EXT_JNI__sodium_sign_init();
    }
    public double __EXT_NATIVE__sodium_sign_final_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign_final_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sign_final_verify(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign_final_verify(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__sodium_sign_string(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign_string(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_sign_verify_string(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_sign_verify_string(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_kx_keypair(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_kx_keypair(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_kx_seed_keypair(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_kx_seed_keypair(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_kx_client_session_keys(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_kx_client_session_keys(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_kx_server_session_keys(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_kx_server_session_keys(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_kdf_keygen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_kdf_keygen(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_kdf_derive_from_key(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_kdf_derive_from_key(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_secretstream_keygen(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_secretstream_keygen(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_secretstream_init_push(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_secretstream_init_push(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_secretstream_push(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_secretstream_push(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_secretstream_init_pull(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_secretstream_init_pull(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_secretstream_pull(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__sodium_secretstream_pull(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__sodium_secretstream_last_tag(double handle)
    {
        return __EXT_JNI__sodium_secretstream_last_tag(handle);
    }
    public double __EXT_NATIVE__sodium_secretstream_rekey(double handle)
    {
        return __EXT_JNI__sodium_secretstream_rekey(handle);
    }
}