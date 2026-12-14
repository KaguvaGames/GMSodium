pages = [
    ["Signed save files",  rm_sd_save,     "A save signed with Ed25519 and (optionally) encrypted with a key derived by sodium_kdf. Cheat on the file and load it again."],
    ["Encrypted messages", rm_sd_net,      "Client and server agree on keys (sodium_kx) and send XChaCha20-Poly1305 packets. Tamper with one or replay it."],
    ["Password hashing",   rm_sd_password, "Argon2id hash strings on a worker thread (sodium_pwhash_str_async) and checking a password against one."],
    ["Hashes and codecs",  rm_sd_hashes,   "SHA-256 / 512, BLAKE2b, HMAC, base64 and hex of any text; random bytes."],
    ["Self-test",          rm_sd_tests,    "Every known-answer vector (RFCs, libsodium's tests) and API check. The same bytes on every platform."],
];
