/// Encrypted network messages between a client and a server (both simulated here; in a game the packet buffer goes
/// through network_send_raw / your transport).
///
///  1. Key exchange (sodium_kx): each side has a key pair and learns the other's PUBLIC key. Public keys may travel
///     in the clear, but the client must be sure it has the real server's key, or a man in the middle can swap it:
///     ship the server's public key inside the game (pinning). The client's key pair can be new for every session.
///  2. Each side derives two session keys: one to send (tx) and one to receive (rx). client tx = server rx.
///  3. Every packet: [u32 sequence][24-byte random nonce][XChaCha20-Poly1305 ciphertext + 16-byte tag].
///     The sequence number is authenticated as "additional data": changing it breaks the tag, and the receiver drops
///     any sequence it has already seen (replays).

server_pk = sodium_buffer_create(SodiumSize.KxPublicKey);   // pinned in the game in a real one
server_sk = sodium_buffer_create(SodiumSize.KxSecretKey);   // only on the server
client_pk = sodium_buffer_create(SodiumSize.KxPublicKey);
client_sk = sodium_buffer_create(SodiumSize.KxSecretKey);
sodium_kx_keypair(server_pk, 0, server_sk, 0);
sodium_kx_keypair(client_pk, 0, client_sk, 0);

// session keys: [rx 32][tx 32] for each side
client_keys = sodium_buffer_create(64);
server_keys = sodium_buffer_create(64);
var _a = sodium_kx_client_session_keys(client_keys, 0, client_keys, 32, client_pk, 0, client_sk, 0, server_pk, 0);
var _b = sodium_kx_server_session_keys(server_keys, 0, server_keys, 32, server_pk, 0, server_sk, 0, client_pk, 0);
if (_a != 0 || _b != 0) sd_say("key exchange failed: " + sd_last(), true);

message = "move 12 7; fire";
tamper = false;
next_seq = 1;           // client
last_seq = 0;           // server: highest sequence accepted
packet = -1;            // the last packet sent (to replay it)
log_lines = [];

add_log = function(_text, _ok)
{
    array_push(log_lines, [_text, _ok]);
    if (array_length(log_lines) > 9) array_delete(log_lines, 0, 1);
};

/// Client: makes a packet from `message`
send = function()
{
    var _msg = sodium_buffer_from_string(message);
    var _ml = string_byte_length(message);
    var _size = 4 + SodiumSize.AeadNonce + _ml + SodiumSize.AeadTag;
    if (packet >= 0) buffer_delete(packet);
    packet = sodium_buffer_create(_size);
    buffer_poke(packet, 0, buffer_u32, next_seq);
    sodium_randombytes_buf(packet, 4, SodiumSize.AeadNonce);
    var _r = sodium_aead_encrypt(_msg, 0, _ml, packet, 0, 4, packet, 4, client_keys, 32, packet, 4 + SodiumSize.AeadNonce);
    buffer_delete(_msg);
    if (_r < 0) { add_log("client: encrypt failed: " + sd_last(), false); return; }
    add_log($"client -> seq {next_seq}: " + sd_hex_short(packet, 0, _size, 20), true);
    next_seq++;
    if (tamper) buffer_poke(packet, _size - 3, buffer_u8, buffer_peek(packet, _size - 3, buffer_u8) ^ 4);
    receive(packet);
};

/// Server: opens a packet; returns the text or undefined
receive = function(_p)
{
    var _size = buffer_get_size(_p);
    if (_size < 4 + SodiumSize.AeadNonce + SodiumSize.AeadTag) { add_log("server: packet too short, dropped", false); return undefined; }
    var _seq = buffer_peek(_p, 0, buffer_u32);
    var _ml = _size - 4 - SodiumSize.AeadNonce - SodiumSize.AeadTag;
    var _out = sodium_buffer_create(_ml);
    var _r = sodium_aead_decrypt(_p, 4 + SodiumSize.AeadNonce, _size - 4 - SodiumSize.AeadNonce, _p, 0, 4, _p, 4, server_keys, 0, _out, 0);
    var _text = undefined;
    if (_r < 0) add_log($"server: seq {_seq} REJECTED ({sd_error_name(_r)}): changed on the way or wrong key", false);
    else if (_seq <= last_seq) add_log($"server: seq {_seq} REJECTED: replay (already have up to {last_seq})", false);
    else
    {
        last_seq = _seq;
        _text = sodium_buffer_to_string(_out, 0, _r);
        add_log($"server <- seq {_seq}: \"{_text}\"", true);
    }
    sodium_buffer_wipe_delete(_out);
    return _text;
};
