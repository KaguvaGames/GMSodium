// Makes the known-answer test vectors of the GMSodium autotest (scripts/scr_sd_vectors/scr_sd_vectors.gml).
//
//     node tools/vectors/gen_vectors.js <node_modules folder with libsodium-wrappers-sumo> <out .gml>
//
// Where each expected value comes from (every value that two sources can compute is computed by both and compared
// here, so a wrong value can't slip in from one library):
//   - RFC 8032 (Ed25519), RFC 7748 (X25519), RFC 4231 (HMAC-SHA-256/512), FIPS 180 ("abc"), the XChaCha20-Poly1305
//     draft (draft-irtf-cfrg-xchacha-03 A.3.1), libsodium's own test/default/*.exp files (kdf, secretbox, box):
//     values copied from those documents;
//   - Node's crypto (OpenSSL): SHA-2, HMAC, BLAKE2b-512, Ed25519, X25519, Argon2id;
//   - Python's hashlib (BLAKE2b with keys and other sizes), run by this script;
//   - libsodium.js 0.8.4 (libsodium compiled to WebAssembly): the libsodium-only constructions (secretbox, box,
//     sealed box, kdf, kx, SipHash, Ed25519ph, secretstream, Argon2 hash strings, deterministic random bytes).
// The GML autotest then checks every native platform and the web build against these.
"use strict";
const path = require("path");
const fs = require("fs");
const crypto = require("crypto");
const { execFileSync } = require("child_process");

const [modules, outFile] = process.argv.slice(2);
if (!modules || !outFile) { console.error("usage: node gen_vectors.js <node_modules> <out.gml>"); process.exit(2); }
const sodium = require(path.join(path.resolve(modules), "libsodium-wrappers-sumo"));

const hex = (b) => Buffer.from(b).toString("hex");
const unhex = (h) => Uint8Array.from(Buffer.from(h, "hex"));
const txt = (s) => Uint8Array.from(Buffer.from(s, "utf8"));
const seq = (n, start = 0) => Uint8Array.from({ length: n }, (_, i) => (start + i) & 255);
function same(a, b, what) { if (a !== b) throw new Error(`MISMATCH ${what}: ${a} != ${b}`); }

function python_blake2b(msgHex, keyHex, outlen) {
  const code = "import hashlib,sys;print(hashlib.blake2b(bytes.fromhex(sys.argv[1]),key=bytes.fromhex(sys.argv[2]),digest_size=int(sys.argv[3])).hexdigest())";
  return execFileSync("python", ["-I", "-c", code, msgHex, keyHex, String(outlen)]).toString().trim();
}

(async () => {
  await sodium.ready;
  const V = [];
  const add = (v) => V.push(v);
  const libver = sodium.sodium_version_string();

  // ---------------- BLAKE2b (generichash) ----------------
  for (const [name, msg, key, len] of [
    ["generichash empty 64", new Uint8Array(0), new Uint8Array(0), 64],
    ["generichash abc 32", txt("abc"), new Uint8Array(0), 32],
    ["generichash 0..255 16", seq(256), new Uint8Array(0), 16],
    ["generichash keyed 0..63 / key 0..63 64", seq(64), seq(64), 64],
    ["generichash keyed text / key 32 32", txt("The quick brown fox jumps over the lazy dog"), seq(32, 100), 32],
  ]) {
    const ls = hex(sodium.crypto_generichash(len, msg, key.length ? key : null));
    same(ls, python_blake2b(hex(msg), hex(key), len), name + " (python)");
    if (len === 64 && key.length === 0) same(ls, crypto.createHash("blake2b512").update(msg).digest("hex"), name + " (node)");
    add({ kind: "generichash", name, msg: hex(msg), key: hex(key), len, expect: ls });
  }

  // ---------------- SHA-2 ----------------
  for (const [name, msg] of [["abc", txt("abc")], ["empty", new Uint8Array(0)],
    ["448 bits", txt("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq")], ["1000 x 'a'", txt("a".repeat(1000))]]) {
    const s256 = hex(sodium.crypto_hash_sha256(msg)), s512 = hex(sodium.crypto_hash_sha512(msg));
    same(s256, crypto.createHash("sha256").update(msg).digest("hex"), "sha256 " + name);
    same(s512, crypto.createHash("sha512").update(msg).digest("hex"), "sha512 " + name);
    add({ kind: "sha256", name: "sha256 " + name, msg: hex(msg), expect: s256 });
    add({ kind: "sha512", name: "sha512 " + name, msg: hex(msg), expect: s512 });
  }
  same(V.find((v) => v.name === "sha256 abc").expect, "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", "FIPS 180 sha256 abc");

  // ---------------- HMAC (RFC 4231) and crypto_auth ----------------
  const rfc4231 = [
    ["RFC 4231 case 1", "0b".repeat(20), hex(txt("Hi There")),
      "b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7",
      "87aa7cdea5ef619d4ff0b4241a1d6cb02379f4e2ce4ec2787ad0b30545e17cdedaa833b7d6b8a702038b274eaea3f4e4be9d914eeb61f1702e696c203a126854"],
    ["RFC 4231 case 2", hex(txt("Jefe")), hex(txt("what do ya want for nothing?")),
      "5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843",
      "164b7a7bfcf819e2e395fbe73b56e0a387bd64222e831fd610270cd7ea2505549758bf75c05a994a6d034f65f8f0e6fdcaeab1a34d4a6b4b636e070a38bce737"],
    ["RFC 4231 case 6 (131-byte key)", "aa".repeat(131), hex(txt("Test Using Larger Than Block-Size Key - Hash Key First")),
      "60e431591ee0b67f0d8a26aacbf5b77f8e0bc6213728c5140546040f0ee37f54",
      "80b24263c7c1a3ebb71493c1dd7be8b49b46d1f41b4aeec1121b013783f8f3526b56d037e05f2598bd0fd2215d6a1e5295e64f73f63f0aec8b915a985d786598"],
  ];
  for (const [name, key, msg, e256, e512] of rfc4231) {
    const k = unhex(key), m = unhex(msg);
    same(crypto.createHmac("sha256", k).update(m).digest("hex"), e256, name + " node 256");
    same(crypto.createHmac("sha512", k).update(m).digest("hex"), e512, name + " node 512");
    // libsodium.js: the multi-part API takes keys of any size
    const st = sodium.crypto_auth_hmacsha256_init(k); sodium.crypto_auth_hmacsha256_update(st, m);
    same(hex(sodium.crypto_auth_hmacsha256_final(st)), e256, name + " libsodium 256");
    add({ kind: "hmac256", name: "hmac-sha256 " + name, msg, key, expect: e256 });
    add({ kind: "hmac512", name: "hmac-sha512 " + name, msg, key, expect: e512 });
  }
  {
    const k = seq(32, 7), m = txt("crypto_auth is HMAC-SHA-512 cut to 256 bits");
    const e = hex(sodium.crypto_auth(m, k));
    same(e, crypto.createHmac("sha512", k).update(m).digest("hex").slice(0, 64), "crypto_auth vs node");
    add({ kind: "auth", name: "auth (HMAC-SHA-512-256)", msg: hex(m), key: hex(k), expect: e });
  }

  // ---------------- SipHash-2-4 (reference vectors: key 00..0f, message 00..n-1) ----------------
  for (const n of [0, 1, 7, 15, 63]) {
    const e = hex(sodium.crypto_shorthash(seq(n), seq(16)));
    add({ kind: "shorthash", name: "siphash-2-4 len " + n, msg: hex(seq(n)), key: hex(seq(16)), expect: e });
  }
  same(V.find((v) => v.name === "siphash-2-4 len 0").expect, "310e0edd47db6f72", "SipHash paper vector 0");
  same(V.find((v) => v.name === "siphash-2-4 len 63").expect, "724506eb4c328a95", "SipHash paper vector 63 (0x958a324ceb064572 as little-endian bytes)");

  // ---------------- KDF (libsodium test/default/kdf.exp: key 00..1f, context "KDF test") ----------------
  for (const id of [0, 1, 9]) {
    const e = hex(sodium.crypto_kdf_derive_from_key(64, id, "KDF test", seq(32)));
    add({ kind: "kdf", name: "kdf id " + id, key: hex(seq(32)), id, ctx: "KDF test", len: 64, expect: e });
  }
  same(V.find((v) => v.name === "kdf id 0").expect,
    "a0c724404728c8bb95e5433eb6a9716171144d61efb23e74b873fcbeda51d8071b5d70aae12066dfc94ce943f145aa176c055040c3dd73b0a15e36254d450614", "kdf.exp line 1");
  { const e = hex(sodium.crypto_kdf_derive_from_key(16, BigInt(123456789012), "SaveFile", seq(32, 50)));
    add({ kind: "kdf", name: "kdf 16 bytes, big id", key: hex(seq(32, 50)), id: 123456789012, ctx: "SaveFile", len: 16, expect: e }); }

  // ---------------- Ed25519 (RFC 8032 section 7.1) ----------------
  const rfc8032 = [
    ["RFC 8032 test 1", "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60", "",
      "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a",
      "e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e065224901555fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b"],
    ["RFC 8032 test 2", "4ccd089b28ff96da9db6c346ec114e0f5b8a319f35aba624da8cf6ed4fb8a6fb", "72",
      "3d4017c3e843895a92b70aa74d1b7ebc9c982ccf2ec4968cc0cd55f12af4660c",
      "92a009a9f0d4cab8720e820b5f642540a2b27b5416503f8fb3762223ebdb69da085ac1e43e15996e458f3613d0f11d8c387b2eaeb4302aeeb00d291612bb0c00"],
    ["RFC 8032 test 3", "c5aa8df43f9f837bedb7442f31dcb7b166d38535076f094b85ce3a2e0b4458f7", "af82",
      "fc51cd8e6218a1a38da47ed00230f0580816ed13ba3303ac5deb911548908025",
      "6291d657deec24024827e69c3abe01a30ce548a284743a445e3680d7db5ac3ac18ff9b538d16f290ae67f760984dc6594a7c15e9716ed28dc027beceea1ec40a"],
  ];
  for (const [name, seed, msg, pk, sig] of rfc8032) {
    const kp = sodium.crypto_sign_seed_keypair(unhex(seed));
    same(hex(kp.publicKey), pk, name + " pk");
    same(hex(sodium.crypto_sign_detached(unhex(msg), kp.privateKey)), sig, name + " sig");
    const nodeKey = crypto.createPrivateKey({ key: Buffer.concat([Buffer.from("302e020100300506032b657004220420", "hex"), Buffer.from(seed, "hex")]), format: "der", type: "pkcs8" });
    same(crypto.sign(null, Buffer.from(msg, "hex"), nodeKey).toString("hex"), sig, name + " node sig");
    add({ kind: "sign", name: "ed25519 " + name, seed, msg, pk, sig });
  }
  { // Ed25519ph (multi-part), libsodium only
    const kp = sodium.crypto_sign_seed_keypair(seq(32, 1));
    const st = sodium.crypto_sign_init(); sodium.crypto_sign_update(st, txt("part one, ")); sodium.crypto_sign_update(st, txt("part two"));
    const sig = hex(sodium.crypto_sign_final_create(st, kp.privateKey));
    add({ kind: "signph", name: "ed25519ph two parts", seed: hex(seq(32, 1)), msg1: hex(txt("part one, ")), msg2: hex(txt("part two")), pk: hex(kp.publicKey), sig });
  }

  // ---------------- X25519 (RFC 7748 section 6.1) ----------------
  const alice = ["77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a", "8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a"];
  const bob = ["5dab087e624a8a4b79e17f8b83800ee66f3bb1292618b6fd1c2f8b27ff88e0eb", "de9edb7d7b7dc1b4d35b61c2ece435373f8343c85b78674dadfc7e146f882b4f"];
  for (const [name, [sk, pk]] of [["RFC 7748 Alice", alice], ["RFC 7748 Bob", bob]]) {
    same(hex(sodium.crypto_scalarmult_base(unhex(sk))), pk, name);
    const nk = crypto.createPrivateKey({ key: Buffer.concat([Buffer.from("302e020100300506032b656e04220420", "hex"), Buffer.from(sk, "hex")]), format: "der", type: "pkcs8" });
    same(crypto.createPublicKey(nk).export({ format: "der", type: "spki" }).subarray(12).toString("hex"), pk, name + " node");
    add({ kind: "x25519", name: "x25519 " + name, sk, pk });
  }
  { const kp = sodium.crypto_box_seed_keypair(seq(32, 9));
    add({ kind: "box_seed", name: "box seed keypair", seed: hex(seq(32, 9)), pk: hex(kp.publicKey), sk: hex(kp.privateKey) }); }

  // ---------------- secretbox (libsodium test/default/secretbox.c: the NaCl key, nonce and message) ----------------
  {
    const key = "1b27556473e985d462cd51197a9a46c76009549eac6474f206c4ee0844f68389";
    const nonce = "69696ee955b62b73cd62bda875fc73d68219e0036b7a0b37";
    const msg = "be075fc53c81f2d5cf141316ebeb0c7b5228c52a4c62cbd44b66849b64244ffce5ecbaaf33bd751a1ac728d45e6c61296cdc3c01233561f41db66cce314adb310e3be8250c46f06dceea3a7fa1348057e2f6556ad6b1318a024a838f21af1fde048977eb48f59ffd4924ca1c60902e52f0a089bc76897040e082f937763848645e0705";
    const c = hex(sodium.crypto_secretbox_easy(unhex(msg), unhex(nonce), unhex(key)));
    same(c.slice(0, 32), "f3ffc7703f9400e52a7dfb4b3d3305d9", "secretbox.exp MAC");
    same(c.slice(32, 64), "8e993b9f48681273c29650ba32fc76ce", "secretbox.exp first ciphertext bytes");
    add({ kind: "secretbox", name: "secretbox NaCl vector", key, nonce, msg, expect: c });
  }

  // ---------------- box (the NaCl Alice / Bob vector of libsodium test/default/box.c) ----------------
  {
    const nonce = "69696ee955b62b73cd62bda875fc73d68219e0036b7a0b37";
    const msg = "be075fc53c81f2d5cf141316ebeb0c7b5228c52a4c62cbd44b66849b64244ffce5ecbaaf33bd751a1ac728d45e6c61296cdc3c01233561f41db66cce314adb310e3be8250c46f06dceea3a7fa1348057e2f6556ad6b1318a024a838f21af1fde048977eb48f59ffd4924ca1c60902e52f0a089bc76897040e082f937763848645e0705";
    const c = hex(sodium.crypto_box_easy(unhex(msg), unhex(nonce), unhex(bob[1]), unhex(alice[0])));
    same(c.slice(0, 32), "f3ffc7703f9400e52a7dfb4b3d3305d9", "box.exp MAC");
    add({ kind: "box", name: "box NaCl vector (Alice to Bob)", sender_sk: alice[0], sender_pk: alice[1], receiver_sk: bob[0], receiver_pk: bob[1], nonce, msg, expect: c });
  }

  // ---------------- XChaCha20-Poly1305-IETF (draft-irtf-cfrg-xchacha-03 A.3.1) ----------------
  {
    const msg = hex(txt("Ladies and Gentlemen of the class of '99: If I could offer you only one tip for the future, sunscreen would be it."));
    const ad = "50515253c0c1c2c3c4c5c6c7";
    const key = "808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9f";
    const nonce = "404142434445464748494a4b4c4d4e4f5051525354555657";
    const expect = "bd6d179d3e83d43b9576579493c0e939572a1700252bfaccbed2902c21396cbb731c7f1b0b4aa6440bf3a82f4eda7e39ae64c6708c54c216cb96b72e1213b4522f8c9ba40db5d945b11b69b982c1bb9e3f3fac2bc369488f76b2383565d3fff921f9664c97637da9768812f615c68b13b52e" + "c0875924c1c7987947deafd8780acf49";
    same(hex(sodium.crypto_aead_xchacha20poly1305_ietf_encrypt(unhex(msg), unhex(ad), null, unhex(nonce), unhex(key))), expect, "xchacha draft A.3.1");
    add({ kind: "aead", name: "xchacha20poly1305 draft A.3.1", key, nonce, ad, msg, expect });
    const e2 = hex(sodium.crypto_aead_xchacha20poly1305_ietf_encrypt(new Uint8Array(0), null, null, seq(24), seq(32)));
    add({ kind: "aead", name: "xchacha20poly1305 empty message, no ad", key: hex(seq(32)), nonce: hex(seq(24)), ad: "", msg: "", expect: e2 });
  }

  // ---------------- kx ----------------
  {
    const c = sodium.crypto_kx_seed_keypair(seq(32, 3)), s = sodium.crypto_kx_seed_keypair(seq(32, 4));
    const ck = sodium.crypto_kx_client_session_keys(c.publicKey, c.privateKey, s.publicKey);
    const sk = sodium.crypto_kx_server_session_keys(s.publicKey, s.privateKey, c.publicKey);
    same(hex(ck.sharedRx), hex(sk.sharedTx), "kx rx/tx");
    add({ kind: "kx", name: "kx seeded client / server", client_seed: hex(seq(32, 3)), server_seed: hex(seq(32, 4)),
      client_pk: hex(c.publicKey), server_pk: hex(s.publicKey), client_rx: hex(ck.sharedRx), client_tx: hex(ck.sharedTx) });
  }

  // ---------------- deterministic random bytes ----------------
  { const e = hex(sodium.randombytes_buf_deterministic(100, seq(32)));
    add({ kind: "random_det", name: "randombytes_buf_deterministic 100", seed: hex(seq(32)), len: 100, expect: e }); }

  // ---------------- Argon2id (node's OpenSSL Argon2id vs libsodium) ----------------
  for (const [pw, ops, mem, len] of [["correct horse battery staple", 2, 1048576, 32], ["pässwörd ✓", 3, 8388608, 64], ["hunter2", 2, 67108864, 32]]) {
    const salt = seq(16, 33);
    const ls = hex(sodium.crypto_pwhash(len, txt(pw), salt, ops, mem, sodium.crypto_pwhash_ALG_ARGON2ID13));
    const nd = crypto.argon2Sync("argon2id", { message: Buffer.from(pw, "utf8"), nonce: Buffer.from(salt), parallelism: 1, tagLength: len, memory: mem / 1024, passes: ops }).toString("hex");
    same(ls, nd, "argon2id " + pw);
    add({ kind: "pwhash", name: `argon2id ops ${ops} mem ${mem / 1048576} MiB`, password: pw, salt: hex(salt), ops, mem, len, alg: 2, expect: ls });
  }
  { const ls = hex(sodium.crypto_pwhash(32, txt("argon2i"), seq(16), 3, 1048576, sodium.crypto_pwhash_ALG_ARGON2I13));
    const nd = crypto.argon2Sync("argon2i", { message: Buffer.from("argon2i"), nonce: Buffer.from(seq(16)), parallelism: 1, tagLength: 32, memory: 1024, passes: 3 }).toString("hex");
    same(ls, nd, "argon2i");
    add({ kind: "pwhash", name: "argon2i ops 3 mem 1 MiB", password: "argon2i", salt: hex(seq(16)), ops: 3, mem: 1048576, len: 32, alg: 1, expect: ls }); }

  // ---------------- made by libsodium.js, opened by every platform ----------------
  {
    const pwstr = sodium.crypto_pwhash_str("open sesame", 2, 1048576);
    add({ kind: "pwhash_str", name: "argon2id hash string from libsodium.js", hash: pwstr, password: "open sesame" });
    const kp = sodium.crypto_box_seed_keypair(seq(32, 77));
    const sealed = hex(sodium.crypto_box_seal(txt("only the server can read this"), kp.publicKey));
    add({ kind: "seal", name: "sealed box from libsodium.js", seed: hex(seq(32, 77)), cipher: sealed, msg: hex(txt("only the server can read this")) });
    const key = seq(32, 200);
    const pushed = sodium.crypto_secretstream_xchacha20poly1305_init_push(key);
    const parts = [["chunk one", 0], ["", 0], ["chunk three, a bit longer than the others", 1], ["last", 3]];
    const chunks = parts.map(([m, t]) => hex(sodium.crypto_secretstream_xchacha20poly1305_push(pushed.state, txt(m), null, t)));
    add({ kind: "secretstream", name: "secretstream from libsodium.js (4 chunks)", key: hex(key), header: hex(pushed.header),
      chunks, msgs: parts.map(([m]) => hex(txt(m))), tags: parts.map(([, t]) => t) });
    const box = sodium.crypto_secretbox_easy(txt("{\"gold\":120}"), seq(24, 5), seq(32, 6));
    add({ kind: "secretbox_string", name: "secretbox string from libsodium.js", key: hex(seq(32, 6)),
      base64: sodium.to_base64(new Uint8Array([...seq(24, 5), ...box]), sodium.base64_variants.ORIGINAL), text: "{\"gold\":120}" });
  }

  // ---------------- base64 variants ----------------
  for (const [n, variant] of [[0, 1], [1, 1], [2, 3], [5, 5], [32, 7], [33, 1]]) {
    const b = seq(n, 250);
    add({ kind: "base64", name: `base64 ${n} bytes variant ${variant}`, bin: hex(b), variant, text: sodium.to_base64(b, variant) });
  }

  // ---------------- GML ----------------
  const gml = (v) => {
    if (typeof v === "string") return JSON.stringify(v).replace(/\\u([0-9a-f]{4})/g, (_, h) => String.fromCharCode(parseInt(h, 16)));
    if (Array.isArray(v)) return "[" + v.map(gml).join(", ") + "]";
    return String(v);
  };
  const lines = V.map((v) => "        { " + Object.keys(v).map((k) => `${k}: ${gml(v[k])}`).join(", ") + " },");
  const out = `// GMSodium known-answer test vectors. MADE BY tools/vectors/gen_vectors.js (${V.length} vectors, libsodium.js ${libver}):
// do not edit by hand. Each value was checked against a second source where one exists (RFCs, libsodium's .exp files,
// Node's OpenSSL, Python's hashlib); see the generator.
function sd_vectors()
{
    return [
${lines.join("\n")}
    ];
}
`;
  fs.writeFileSync(outFile, out.replace(/\n/g, "\r\n"));
  console.log(`wrote ${V.length} vectors to ${outFile}`);
})().catch((e) => { console.error(e); process.exit(1); });
