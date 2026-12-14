{
  "$GMExtension": "",
  "%Name": "GMSodium",
  "androidactivityinject": null,
  "androidclassname": "GMSodium",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMSodium",
  "copyToTargets": -1,
  "description": "Modern cryptography (libsodium): hashing, encryption, signatures, key exchange, password hashing",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMSodium.ext",
      "final": "sodium_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_init",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_init",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_on_ready",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_on_ready",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_on_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_handle_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_handle_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_handle_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_randombytes_buf",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_randombytes_buf",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_randombytes_buf",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_randombytes_buf_deterministic",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_randombytes_buf_deterministic",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_randombytes_buf_deterministic",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_randombytes_uniform",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} upper_bound\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_randombytes_uniform",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_randombytes_uniform",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_randombytes_random",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_randombytes_random",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_randombytes_random",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_bin2hex",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_bin2hex",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_bin2hex",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_hex2bin",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_hex2bin",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_hex2bin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_bin2base64",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_bin2base64",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_bin2base64",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_base642bin",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_base642bin",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_base642bin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_base64_decoded_size",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_base64_decoded_size",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_base64_decoded_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_memcmp",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_memcmp",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_memcmp",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_compare",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_compare",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_compare",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_is_zero",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_is_zero",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_is_zero",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_memzero",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_memzero",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_memzero",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_increment",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_increment",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_increment",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_generichash",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_generichash",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_generichash",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_generichash_keyed",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_generichash_keyed",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_generichash_keyed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_generichash_keygen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_generichash_keygen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_generichash_keygen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_generichash_init",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} hash_size\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_generichash_init",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_generichash_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_generichash_init_keyed",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_generichash_init_keyed",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_generichash_init_keyed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_hash_update",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_hash_update",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_hash_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_hash_final",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_hash_final",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_hash_final",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_generichash_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {String} text\n@param {Real} hash_size\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_generichash_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_generichash_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sha256",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sha256",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sha256",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sha512",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sha512",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sha512",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_sha256_init",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sha256_init",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_sha256_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_sha512_init",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sha512_init",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_sha512_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_sha256_string",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} text\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_sha256_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_sha256_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_sha512_string",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} text\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_sha512_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_sha512_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_hmac_sha256",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_hmac_sha256",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_hmac_sha256",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_hmac_sha512",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_hmac_sha512",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_hmac_sha512",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_hmac_sha256_verify",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_hmac_sha256_verify",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_hmac_sha256_verify",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_hmac_sha512_verify",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_hmac_sha512_verify",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_hmac_sha512_verify",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_hmac_sha256_init",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_hmac_sha256_init",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_hmac_sha256_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_hmac_sha512_init",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_hmac_sha512_init",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_hmac_sha512_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_hmac_sha256_string",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} text\n@param {String} key\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_hmac_sha256_string",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_hmac_sha256_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_auth",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_auth",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_auth",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_auth_verify",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_auth_verify",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_auth_verify",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_auth_keygen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_auth_keygen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_auth_keygen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_shorthash",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_shorthash",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_shorthash",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_pwhash_str",
          "argCount": 3,
          "args": [
            1,
            2,
            2
          ],
          "documentation": "@param {String} password\n@param {Real} opslimit\n@param {Real} memlimit\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_pwhash_str",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_pwhash_str",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_pwhash_str_verify",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} hash\n@param {String} password\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_pwhash_str_verify",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_pwhash_str_verify",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_pwhash_str_needs_rehash",
          "argCount": 3,
          "args": [
            1,
            2,
            2
          ],
          "documentation": "@param {String} hash\n@param {Real} opslimit\n@param {Real} memlimit\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_pwhash_str_needs_rehash",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_pwhash_str_needs_rehash",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_pwhash_str_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_pwhash_str_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_pwhash_str_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_pwhash_str_verify_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_pwhash_str_verify_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_pwhash_str_verify_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_pwhash",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_pwhash",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_pwhash",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_secretbox_keygen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_secretbox_keygen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_secretbox_keygen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_secretbox_easy",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_secretbox_easy",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_secretbox_easy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_secretbox_open_easy",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_secretbox_open_easy",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_secretbox_open_easy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_secretbox_encrypt_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_secretbox_encrypt_string",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_secretbox_encrypt_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_secretbox_decrypt_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_secretbox_decrypt_string",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_secretbox_decrypt_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_aead_keygen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_aead_keygen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_aead_keygen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_aead_encrypt",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_aead_encrypt",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_aead_encrypt",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_aead_decrypt",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_aead_decrypt",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_aead_decrypt",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_aead_encrypt_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_aead_encrypt_string",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_aead_encrypt_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_aead_decrypt_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_aead_decrypt_string",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_aead_decrypt_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_box_keypair",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_box_keypair",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_box_keypair",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_box_seed_keypair",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_box_seed_keypair",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_box_seed_keypair",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_box_public_from_secret",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_box_public_from_secret",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_box_public_from_secret",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_box_easy",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_box_easy",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_box_easy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_box_open_easy",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_box_open_easy",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_box_open_easy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_box_seal",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_box_seal",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_box_seal",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_box_seal_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_box_seal_open",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_box_seal_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_box_seal_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_box_seal_string",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_box_seal_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_box_seal_open_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_box_seal_open_string",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_box_seal_open_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign_keypair",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign_keypair",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign_keypair",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign_seed_keypair",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign_seed_keypair",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign_seed_keypair",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign_public_from_secret",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign_public_from_secret",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign_public_from_secret",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign_open",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign_detached",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign_detached",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign_detached",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign_verify_detached",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign_verify_detached",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign_verify_detached",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_sign_init",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign_init",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_sign_init",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign_final_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign_final_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign_final_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign_final_verify",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign_final_verify",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign_final_verify",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {String}",
          "externalName": "__EXT_NATIVE__sodium_sign_string",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_sign_verify_string",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_sign_verify_string",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_sign_verify_string",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_kx_keypair",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_kx_keypair",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_kx_keypair",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_kx_seed_keypair",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_kx_seed_keypair",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_kx_seed_keypair",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_kx_client_session_keys",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_kx_client_session_keys",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_kx_client_session_keys",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_kx_server_session_keys",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_kx_server_session_keys",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_kx_server_session_keys",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_kdf_keygen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_kdf_keygen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_kdf_keygen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_kdf_derive_from_key",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_kdf_derive_from_key",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_kdf_derive_from_key",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_secretstream_keygen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_secretstream_keygen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_secretstream_keygen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_secretstream_init_push",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_secretstream_init_push",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_secretstream_init_push",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_secretstream_push",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_secretstream_push",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_secretstream_push",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_secretstream_init_pull",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_secretstream_init_pull",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_secretstream_init_pull",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__sodium_secretstream_pull",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_secretstream_pull",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__sodium_secretstream_pull",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_secretstream_last_tag",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_secretstream_last_tag",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_secretstream_last_tag",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "sodium_secretstream_rekey",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__sodium_secretstream_rekey",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "sodium_secretstream_rekey",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMSodium_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMSodium_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMSodium_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMSodium_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMSodium_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMSodium_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "sodium_init",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMSodium.dll",
          "name": "GMSodium.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMSodium.dylib",
          "name": "libGMSodium.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMSodium.so",
          "name": "libGMSodium.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMSodium.js",
          "name": "GMSodium.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMSodium.xcframework",
      "embed": 0,
      "name": "GMSodium.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Apache-2.0",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMSodium",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMSodium",
    "path": "folders/GMSodium.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}