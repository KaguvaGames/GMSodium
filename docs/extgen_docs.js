/**
 * @function_partial sodium_init
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_shutdown
 * @function_end
 */

/**
 * @function_partial sodium_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_on_ready
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_handle_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_is_valid
 * @param {Real} handle
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_free
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_randombytes_buf
 * @param {Buffer} out
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_randombytes_buf_deterministic
 * @param {Buffer} out
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} seed
 * @param {Real} seed_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_randombytes_uniform
 * @param {Real} upper_bound
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_randombytes_random
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_bin2hex
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_hex2bin
 * @param {String} hex
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_bin2base64
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Enum.SodiumBase64} variant
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_base642bin
 * @param {String} base64
 * @param {Enum.SodiumBase64} variant
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_base64_decoded_size
 * @param {String} base64
 * @param {Enum.SodiumBase64} variant
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_memcmp
 * @param {Buffer} a
 * @param {Real} a_offset
 * @param {Buffer} b
 * @param {Real} b_offset
 * @param {Real} size
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_compare
 * @param {Buffer} a
 * @param {Real} a_offset
 * @param {Buffer} b
 * @param {Real} b_offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_is_zero
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_memzero
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_increment
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_generichash
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} out
 * @param {Real} out_offset
 * @param {Real} hash_size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_generichash_keyed
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Real} key_size
 * @param {Buffer} out
 * @param {Real} out_offset
 * @param {Real} hash_size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_generichash_keygen
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_generichash_init
 * @param {Real} hash_size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_generichash_init_keyed
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Real} key_size
 * @param {Real} hash_size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_hash_update
 * @param {Real} handle
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_hash_final
 * @param {Real} handle
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_generichash_string
 * @param {String} text
 * @param {Real} hash_size
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_sha256
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sha512
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sha256_init
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sha512_init
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sha256_string
 * @param {String} text
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_sha512_string
 * @param {String} text
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_hmac_sha256
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Real} key_size
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_hmac_sha512
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Real} key_size
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_hmac_sha256_verify
 * @param {Buffer} mac
 * @param {Real} mac_offset
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Real} key_size
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_hmac_sha512_verify
 * @param {Buffer} mac
 * @param {Real} mac_offset
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Real} key_size
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_hmac_sha256_init
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Real} key_size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_hmac_sha512_init
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Real} key_size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_hmac_sha256_string
 * @param {String} text
 * @param {String} key
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_auth
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_auth_verify
 * @param {Buffer} mac
 * @param {Real} mac_offset
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} key
 * @param {Real} key_offset
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_auth_keygen
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_shorthash
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_pwhash_str
 * @param {String} password
 * @param {Real} opslimit
 * @param {Real} memlimit
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_pwhash_str_verify
 * @param {String} hash
 * @param {String} password
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_pwhash_str_needs_rehash
 * @param {String} hash
 * @param {Real} opslimit
 * @param {Real} memlimit
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_pwhash_str_async
 * @param {String} password
 * @param {Real} opslimit
 * @param {Real} memlimit
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_pwhash_str_verify_async
 * @param {String} hash
 * @param {String} password
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_pwhash
 * @param {Buffer} out
 * @param {Real} out_offset
 * @param {Real} key_size
 * @param {String} password
 * @param {Buffer} salt
 * @param {Real} salt_offset
 * @param {Real} opslimit
 * @param {Real} memlimit
 * @param {Enum.SodiumPwhashAlg} alg
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretbox_keygen
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretbox_easy
 * @param {Buffer} msg
 * @param {Real} msg_offset
 * @param {Real} msg_size
 * @param {Buffer} nonce
 * @param {Real} nonce_offset
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretbox_open_easy
 * @param {Buffer} cipher
 * @param {Real} cipher_offset
 * @param {Real} cipher_size
 * @param {Buffer} nonce
 * @param {Real} nonce_offset
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretbox_encrypt_string
 * @param {String} text
 * @param {Buffer} key
 * @param {Real} key_offset
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_secretbox_decrypt_string
 * @param {String} base64
 * @param {Buffer} key
 * @param {Real} key_offset
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_aead_keygen
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_aead_encrypt
 * @param {Buffer} msg
 * @param {Real} msg_offset
 * @param {Real} msg_size
 * @param {Buffer} ad
 * @param {Real} ad_offset
 * @param {Real} ad_size
 * @param {Buffer} nonce
 * @param {Real} nonce_offset
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_aead_decrypt
 * @param {Buffer} cipher
 * @param {Real} cipher_offset
 * @param {Real} cipher_size
 * @param {Buffer} ad
 * @param {Real} ad_offset
 * @param {Real} ad_size
 * @param {Buffer} nonce
 * @param {Real} nonce_offset
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_aead_encrypt_string
 * @param {String} text
 * @param {String} ad
 * @param {Buffer} key
 * @param {Real} key_offset
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_aead_decrypt_string
 * @param {String} base64
 * @param {String} ad
 * @param {Buffer} key
 * @param {Real} key_offset
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_box_keypair
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_box_seed_keypair
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} seed
 * @param {Real} seed_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_box_public_from_secret
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_box_easy
 * @param {Buffer} msg
 * @param {Real} msg_offset
 * @param {Real} msg_size
 * @param {Buffer} nonce
 * @param {Real} nonce_offset
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_box_open_easy
 * @param {Buffer} cipher
 * @param {Real} cipher_offset
 * @param {Real} cipher_size
 * @param {Buffer} nonce
 * @param {Real} nonce_offset
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_box_seal
 * @param {Buffer} msg
 * @param {Real} msg_offset
 * @param {Real} msg_size
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_box_seal_open
 * @param {Buffer} cipher
 * @param {Real} cipher_offset
 * @param {Real} cipher_size
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_box_seal_string
 * @param {String} text
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_box_seal_open_string
 * @param {String} base64
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_sign_keypair
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sign_seed_keypair
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} seed
 * @param {Real} seed_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sign_public_from_secret
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sign
 * @param {Buffer} msg
 * @param {Real} msg_offset
 * @param {Real} msg_size
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sign_open
 * @param {Buffer} signed_msg
 * @param {Real} signed_offset
 * @param {Real} signed_size
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sign_detached
 * @param {Buffer} msg
 * @param {Real} msg_offset
 * @param {Real} msg_size
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sign_verify_detached
 * @param {Buffer} signature
 * @param {Real} signature_offset
 * @param {Buffer} msg
 * @param {Real} msg_offset
 * @param {Real} msg_size
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_sign_init
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sign_final_create
 * @param {Real} handle
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_sign_final_verify
 * @param {Real} handle
 * @param {Buffer} signature
 * @param {Real} signature_offset
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_sign_string
 * @param {String} text
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial sodium_sign_verify_string
 * @param {String} signature_base64
 * @param {String} text
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial sodium_kx_keypair
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_kx_seed_keypair
 * @param {Buffer} public_key
 * @param {Real} public_offset
 * @param {Buffer} secret_key
 * @param {Real} secret_offset
 * @param {Buffer} seed
 * @param {Real} seed_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_kx_client_session_keys
 * @param {Buffer} rx
 * @param {Real} rx_offset
 * @param {Buffer} tx
 * @param {Real} tx_offset
 * @param {Buffer} client_public
 * @param {Real} client_public_offset
 * @param {Buffer} client_secret
 * @param {Real} client_secret_offset
 * @param {Buffer} server_public
 * @param {Real} server_public_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_kx_server_session_keys
 * @param {Buffer} rx
 * @param {Real} rx_offset
 * @param {Buffer} tx
 * @param {Real} tx_offset
 * @param {Buffer} server_public
 * @param {Real} server_public_offset
 * @param {Buffer} server_secret
 * @param {Real} server_secret_offset
 * @param {Buffer} client_public
 * @param {Real} client_public_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_kdf_keygen
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_kdf_derive_from_key
 * @param {Buffer} out
 * @param {Real} out_offset
 * @param {Real} subkey_size
 * @param {Real} subkey_id
 * @param {String} context
 * @param {Buffer} key
 * @param {Real} key_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretstream_keygen
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretstream_init_push
 * @param {Buffer} key
 * @param {Real} key_offset
 * @param {Buffer} header
 * @param {Real} header_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretstream_push
 * @param {Real} handle
 * @param {Buffer} msg
 * @param {Real} msg_offset
 * @param {Real} msg_size
 * @param {Enum.SodiumStreamTag} tag
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretstream_init_pull
 * @param {Buffer} header
 * @param {Real} header_offset
 * @param {Buffer} key
 * @param {Real} key_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretstream_pull
 * @param {Real} handle
 * @param {Buffer} cipher
 * @param {Real} cipher_offset
 * @param {Real} cipher_size
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretstream_last_tag
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial sodium_secretstream_rekey
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial SodiumReadyResult
 * @member {Bool} success
 * @member {Enum.SodiumError} error
 * @member {String} message
 * @member {String} version
 * @struct_end
 */

/**
 * @struct_partial SodiumPwhashResult
 * @member {Real} request
 * @member {Bool} success
 * @member {Enum.SodiumError} error
 * @member {String} message
 * @member {String} hash
 * @member {Bool} valid
 * @struct_end
 */

/**
 * @enum_partial SodiumError
 * @member Ok
 * @member InvalidArgument
 * @member BufferTooSmall
 * @member VerifyFailed
 * @member InvalidHandle
 * @member NotReady
 * @member OutOfMemory
 * @member InvalidEncoding
 * @member Failed
 * @member Busy
 * @enum_end
 */

/**
 * @enum_partial SodiumSize
 * @member SecretboxKey
 * @member SecretboxNonce
 * @member SecretboxMac
 * @member AeadKey
 * @member AeadNonce
 * @member AeadTag
 * @member BoxPublicKey
 * @member BoxSecretKey
 * @member BoxSeed
 * @member BoxNonce
 * @member BoxMac
 * @member BoxSeal
 * @member SignPublicKey
 * @member SignSecretKey
 * @member SignSeed
 * @member Signature
 * @member KxPublicKey
 * @member KxSecretKey
 * @member KxSeed
 * @member KxSessionKey
 * @member KdfKey
 * @member KdfContext
 * @member KdfSubkeyMin
 * @member KdfSubkeyMax
 * @member Generichash
 * @member GenerichashMin
 * @member GenerichashMax
 * @member GenerichashKey
 * @member GenerichashKeyMin
 * @member GenerichashKeyMax
 * @member Sha256
 * @member Sha512
 * @member HmacSha256
 * @member HmacSha512
 * @member HmacKey
 * @member Auth
 * @member AuthKey
 * @member ShorthashKey
 * @member Shorthash
 * @member PwhashSalt
 * @member PwhashMin
 * @member PwhashStr
 * @member SecretstreamKey
 * @member SecretstreamHeader
 * @member SecretstreamOverhead
 * @member RandomSeed
 * @member ScalarmultBytes
 * @enum_end
 */

/**
 * @enum_partial SodiumPwhashLimit
 * @member OpsMin
 * @member OpsInteractive
 * @member OpsModerate
 * @member OpsSensitive
 * @member MemMin
 * @member MemInteractive
 * @member MemModerate
 * @member MemSensitive
 * @enum_end
 */

/**
 * @enum_partial SodiumPwhashAlg
 * @member Argon2i13
 * @member Argon2id13
 * @enum_end
 */

/**
 * @enum_partial SodiumBase64
 * @member Original
 * @member OriginalNoPadding
 * @member UrlSafe
 * @member UrlSafeNoPadding
 * @enum_end
 */

/**
 * @enum_partial SodiumStreamTag
 * @member Message
 * @member Push
 * @member Rekey
 * @member Final
 * @enum_end
 */

