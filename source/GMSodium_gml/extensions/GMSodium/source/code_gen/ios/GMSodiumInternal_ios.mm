// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMSodiumInternal_ios.h"
#import "native/GMSodiumInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMSodiumInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMSodiumInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (double)__EXT_NATIVE__sodium_init
{
    return __EXT_NATIVE__sodium_init();
}
- (double)__EXT_NATIVE__sodium_shutdown
{
    return __EXT_NATIVE__sodium_shutdown();
}
- (double)__EXT_NATIVE__sodium_is_ready
{
    return __EXT_NATIVE__sodium_is_ready();
}
- (double)__EXT_NATIVE__sodium_on_ready:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_on_ready(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_get_version
{
    return __EXT_NATIVE__sodium_get_version();
}
- (double)__EXT_NATIVE__sodium_last_error_code
{
    return __EXT_NATIVE__sodium_last_error_code();
}
- (char*)__EXT_NATIVE__sodium_last_error
{
    return __EXT_NATIVE__sodium_last_error();
}
- (double)__EXT_NATIVE__sodium_handle_count
{
    return __EXT_NATIVE__sodium_handle_count();
}
- (double)__EXT_NATIVE__sodium_is_valid:(double)handle
{
    return __EXT_NATIVE__sodium_is_valid(handle);
}
- (double)__EXT_NATIVE__sodium_free:(double)handle
{
    return __EXT_NATIVE__sodium_free(handle);
}
- (double)__EXT_NATIVE__sodium_randombytes_buf:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_randombytes_buf(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_randombytes_buf_deterministic:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_randombytes_buf_deterministic(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_randombytes_uniform:(double)upper_bound
{
    return __EXT_NATIVE__sodium_randombytes_uniform(upper_bound);
}
- (double)__EXT_NATIVE__sodium_randombytes_random
{
    return __EXT_NATIVE__sodium_randombytes_random();
}
- (char*)__EXT_NATIVE__sodium_bin2hex:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_bin2hex(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_hex2bin:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_hex2bin(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_bin2base64:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_bin2base64(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_base642bin:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_base642bin(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_base64_decoded_size:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_base64_decoded_size(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_memcmp:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_memcmp(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_compare:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_compare(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_is_zero:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_is_zero(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_memzero:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_memzero(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_increment:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_increment(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_generichash:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_generichash(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_generichash_keyed:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_generichash_keyed(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_generichash_keygen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_generichash_keygen(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_generichash_init:(double)hash_size
{
    return __EXT_NATIVE__sodium_generichash_init(hash_size);
}
- (double)__EXT_NATIVE__sodium_generichash_init_keyed:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_generichash_init_keyed(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_hash_update:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_hash_update(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_hash_final:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_hash_final(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_generichash_string:(char*)text arg1:(double)hash_size
{
    return __EXT_NATIVE__sodium_generichash_string(text, hash_size);
}
- (double)__EXT_NATIVE__sodium_sha256:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sha256(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sha512:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sha512(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sha256_init
{
    return __EXT_NATIVE__sodium_sha256_init();
}
- (double)__EXT_NATIVE__sodium_sha512_init
{
    return __EXT_NATIVE__sodium_sha512_init();
}
- (char*)__EXT_NATIVE__sodium_sha256_string:(char*)text
{
    return __EXT_NATIVE__sodium_sha256_string(text);
}
- (char*)__EXT_NATIVE__sodium_sha512_string:(char*)text
{
    return __EXT_NATIVE__sodium_sha512_string(text);
}
- (double)__EXT_NATIVE__sodium_hmac_sha256:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_hmac_sha256(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_hmac_sha512:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_hmac_sha512(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_hmac_sha256_verify:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_hmac_sha256_verify(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_hmac_sha512_verify:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_hmac_sha512_verify(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_hmac_sha256_init:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_hmac_sha256_init(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_hmac_sha512_init:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_hmac_sha512_init(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_hmac_sha256_string:(char*)text arg1:(char*)key
{
    return __EXT_NATIVE__sodium_hmac_sha256_string(text, key);
}
- (double)__EXT_NATIVE__sodium_auth:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_auth(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_auth_verify:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_auth_verify(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_auth_keygen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_auth_keygen(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_shorthash:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_shorthash(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_pwhash_str:(char*)password arg1:(double)opslimit arg2:(double)memlimit
{
    return __EXT_NATIVE__sodium_pwhash_str(password, opslimit, memlimit);
}
- (double)__EXT_NATIVE__sodium_pwhash_str_verify:(char*)hash arg1:(char*)password
{
    return __EXT_NATIVE__sodium_pwhash_str_verify(hash, password);
}
- (double)__EXT_NATIVE__sodium_pwhash_str_needs_rehash:(char*)hash arg1:(double)opslimit arg2:(double)memlimit
{
    return __EXT_NATIVE__sodium_pwhash_str_needs_rehash(hash, opslimit, memlimit);
}
- (double)__EXT_NATIVE__sodium_pwhash_str_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_pwhash_str_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_pwhash_str_verify_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_pwhash_str_verify_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_pwhash:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_pwhash(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_secretbox_keygen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_secretbox_keygen(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_secretbox_easy:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_secretbox_easy(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_secretbox_open_easy:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_secretbox_open_easy(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_secretbox_encrypt_string:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_secretbox_encrypt_string(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_secretbox_decrypt_string:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_secretbox_decrypt_string(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_aead_keygen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_aead_keygen(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_aead_encrypt:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_aead_encrypt(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_aead_decrypt:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_aead_decrypt(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_aead_encrypt_string:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_aead_encrypt_string(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_aead_decrypt_string:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_aead_decrypt_string(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_box_keypair:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_box_keypair(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_box_seed_keypair:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_box_seed_keypair(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_box_public_from_secret:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_box_public_from_secret(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_box_easy:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_box_easy(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_box_open_easy:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_box_open_easy(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_box_seal:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_box_seal(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_box_seal_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_box_seal_open(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_box_seal_string:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_box_seal_string(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_box_seal_open_string:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_box_seal_open_string(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sign_keypair:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign_keypair(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sign_seed_keypair:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign_seed_keypair(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sign_public_from_secret:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign_public_from_secret(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sign:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sign_open:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign_open(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sign_detached:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign_detached(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sign_verify_detached:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign_verify_detached(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sign_init
{
    return __EXT_NATIVE__sodium_sign_init();
}
- (double)__EXT_NATIVE__sodium_sign_final_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign_final_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sign_final_verify:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign_final_verify(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__sodium_sign_string:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign_string(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_sign_verify_string:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_sign_verify_string(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_kx_keypair:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_kx_keypair(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_kx_seed_keypair:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_kx_seed_keypair(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_kx_client_session_keys:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_kx_client_session_keys(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_kx_server_session_keys:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_kx_server_session_keys(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_kdf_keygen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_kdf_keygen(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_kdf_derive_from_key:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_kdf_derive_from_key(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_secretstream_keygen:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_secretstream_keygen(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_secretstream_init_push:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_secretstream_init_push(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_secretstream_push:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_secretstream_push(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_secretstream_init_pull:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_secretstream_init_pull(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_secretstream_pull:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__sodium_secretstream_pull(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__sodium_secretstream_last_tag:(double)handle
{
    return __EXT_NATIVE__sodium_secretstream_last_tag(handle);
}
- (double)__EXT_NATIVE__sodium_secretstream_rekey:(double)handle
{
    return __EXT_NATIVE__sodium_secretstream_rekey(handle);
}
- (double)__EXT_NATIVE__GMSodium_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMSodium_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMSodium_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMSodium_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

