// GMSodium: the GML API (generated declarations in code_gen/native/GMSodiumInternal_native.h), on libsodium.
//
// Every call validates its buffers first (offset and size inside the GameMaker buffer, output big enough), sets the
// last error (per thread; GML calls come from the runner thread) and returns bytes written / a SodiumError / a bool.
// When an output range overlaps an input range, the input is copied first, so any in-place use is safe.
// Streaming states (hashes, Ed25519ph, secretstream) live in sodium_malloc'd memory (guard pages, wiped on free)
// behind int32 handles. Password hashing has async versions on detached worker threads; their callbacks go through
// extgen's GMFunction queue (delivered on the game thread next frame).
//
// libsodium's own functions are declared inside namespace `ls`: several GML names are also libsodium names
// (sodium_init, sodium_memcmp, sodium_bin2hex...), and the generated header declares the GML ones globally.
#include "GMSodium_native.h"

#include <atomic>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <limits.h>
#include <memory>
#include <mutex>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string>
#include <string_view>
#include <sys/types.h>
#include <thread>
#include <unordered_map>
#include <vector>

namespace ls
{
extern "C"
{
#include <sodium.h>
}
}  // namespace ls

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

#define GMSODIUM_VERSION "1.0.0"

namespace
{
    // Same values as the SodiumError enum of spec.gmidl
    enum Err : std::int32_t
    {
        kOk = 0,
        kInvalidArgument = -1,
        kBufferTooSmall = -2,
        kVerifyFailed = -3,
        kInvalidHandle = -4,
        kNotReady = -5,
        kOutOfMemory = -6,
        kInvalidEncoding = -7,
        kFailed = -8,
        kBusy = -9,
    };

    constexpr int kMaxPwhashJobs = 16;

    // ------------------------------------------------------------------------------------------------------------
    // Last error (per thread)
    // ------------------------------------------------------------------------------------------------------------
    thread_local std::int32_t tl_err_code = kOk;
    thread_local std::string tl_err_msg;

    void ok()
    {
        tl_err_code = kOk;
        tl_err_msg.clear();
    }

    std::int32_t fail(std::int32_t code, std::string msg)
    {
        tl_err_code = code;
        tl_err_msg = std::move(msg);
        return code;
    }

    bool fail_false(std::int32_t code, std::string msg)
    {
        fail(code, std::move(msg));
        return false;
    }

    std::string fail_str(std::int32_t code, std::string msg)
    {
        fail(code, std::move(msg));
        return std::string();
    }

    std::atomic<bool> g_ready{false};

    bool ready(const char* fn)
    {
        if (g_ready.load()) return true;
        fail(kNotReady, std::string(fn) + ": libsodium is not initialised");
        return false;
    }

    // ------------------------------------------------------------------------------------------------------------
    // Buffer ranges
    // ------------------------------------------------------------------------------------------------------------
    std::uint8_t g_empty[1] = {0};

    struct Range
    {
        std::uint8_t* p = g_empty;
        std::size_t n = 0;
    };

    // An input range: offset + size inside the buffer
    bool in_range(const GMBuffer& b, std::int64_t off, std::int64_t size, const char* fn, const char* what, Range& r)
    {
        std::uint64_t len = b.length();
        if (b.data() == nullptr && len > 0)
            return fail_false(kInvalidArgument, std::string(fn) + ": " + what + " is not a buffer");
        if (off < 0 || size < 0 || static_cast<std::uint64_t>(off) + static_cast<std::uint64_t>(size) > len)
            return fail_false(kInvalidArgument, std::string(fn) + ": " + what + " offset " + std::to_string(off) + " + size " +
                                                    std::to_string(size) + " is outside its buffer (" + std::to_string(len) +
                                                    " bytes)");
        r.p = size > 0 ? static_cast<std::uint8_t*>(b.data()) + off : g_empty;
        r.n = static_cast<std::size_t>(size);
        return true;
    }

    // An output range: `size` bytes must fit at `off`
    bool out_range(const GMBuffer& b, std::int64_t off, std::int64_t size, const char* fn, const char* what, Range& r)
    {
        std::uint64_t len = b.length();
        if (b.data() == nullptr && len > 0)
            return fail_false(kInvalidArgument, std::string(fn) + ": " + what + " is not a buffer");
        if (off < 0 || static_cast<std::uint64_t>(off) > len)
            return fail_false(kInvalidArgument, std::string(fn) + ": " + what + " offset " + std::to_string(off) +
                                                    " is outside its buffer (" + std::to_string(len) + " bytes)");
        if (size < 0) return fail_false(kInvalidArgument, std::string(fn) + ": negative size");
        if (static_cast<std::uint64_t>(off) + static_cast<std::uint64_t>(size) > len)
            return fail_false(kBufferTooSmall, std::string(fn) + ": " + what + " needs " + std::to_string(size) +
                                                   " bytes at offset " + std::to_string(off) + " but its buffer has " +
                                                   std::to_string(len) + " bytes");
        r.p = size > 0 ? static_cast<std::uint8_t*>(b.data()) + off : g_empty;
        r.n = static_cast<std::size_t>(size);
        return true;
    }

    bool overlaps(const Range& a, const Range& b)
    {
        if (a.n == 0 || b.n == 0) return false;
        return a.p < b.p + b.n && b.p < a.p + a.n;
    }

    // Inputs that overlap the output are copied first (keeps every call safe for in-place use)
    struct Detach
    {
        std::vector<std::vector<std::uint8_t>> copies;
        void operator()(Range& in, const Range& out)
        {
            if (!overlaps(in, out)) return;
            copies.emplace_back(in.p, in.p + in.n);
            in.p = copies.back().data();
        }
        ~Detach()
        {
            for (auto& c : copies)
                if (!c.empty()) ls::sodium_memzero(c.data(), c.size());
        }
    };

    // ------------------------------------------------------------------------------------------------------------
    // Text helpers
    // ------------------------------------------------------------------------------------------------------------
    std::string to_hex(const std::uint8_t* p, std::size_t n)
    {
        if (n == 0) return std::string();
        std::string s(n * 2 + 1, '\0');
        ls::sodium_bin2hex(&s[0], s.size(), p, n);
        s.resize(n * 2);
        return s;
    }

    bool valid_variant(std::int32_t v)
    {
        return v == sodium_base64_VARIANT_ORIGINAL || v == sodium_base64_VARIANT_ORIGINAL_NO_PADDING ||
               v == sodium_base64_VARIANT_URLSAFE || v == sodium_base64_VARIANT_URLSAFE_NO_PADDING;
    }

    std::string to_b64(const std::uint8_t* p, std::size_t n, int variant)
    {
        if (n == 0) return std::string();
        std::size_t cap = sodium_base64_ENCODED_LEN(n, variant);
        std::string s(cap, '\0');
        ls::sodium_bin2base64(&s[0], cap, p, n, variant);
        s.resize(std::strlen(s.c_str()));
        return s;
    }

    // Strict base64 decode (whole string, no whitespace). false = invalid.
    bool from_b64(std::string_view text, int variant, std::vector<std::uint8_t>& out)
    {
        out.assign(text.size() / 4 * 3 + 3, 0);
        std::size_t len = 0;
        const char* end = nullptr;
        if (ls::sodium_base642bin(out.data(), out.size(), text.data(), text.size(), nullptr, &len, &end, variant) != 0 ||
            end != text.data() + text.size())
        {
            out.clear();
            return false;
        }
        out.resize(len);
        return true;
    }

    // ------------------------------------------------------------------------------------------------------------
    // State handles
    // ------------------------------------------------------------------------------------------------------------
    enum class Kind
    {
        Generichash,
        Sha256,
        Sha512,
        HmacSha256,
        HmacSha512,
        Sign,
        StreamPush,
        StreamPull
    };

    const char* kind_name(Kind k)
    {
        switch (k)
        {
            case Kind::Generichash: return "generichash";
            case Kind::Sha256: return "sha256";
            case Kind::Sha512: return "sha512";
            case Kind::HmacSha256: return "hmac_sha256";
            case Kind::HmacSha512: return "hmac_sha512";
            case Kind::Sign: return "sign";
            case Kind::StreamPush: return "secretstream push";
            case Kind::StreamPull: return "secretstream pull";
        }
        return "?";
    }

    struct State
    {
        Kind kind;
        void* mem = nullptr;
        std::size_t size = 0;
        std::size_t out_size = 0;  // hash size (generichash) or fixed digest size
        std::int32_t last_tag = 0;

        State(Kind k, std::size_t bytes) : kind(k), size(bytes) { mem = ls::sodium_malloc(bytes); }
        ~State()
        {
            if (mem) ls::sodium_free(mem);
        }
        State(const State&) = delete;
        State& operator=(const State&) = delete;
    };

    std::mutex g_mtx;
    std::unordered_map<std::int32_t, std::unique_ptr<State>> g_states;
    std::int32_t g_next_handle = 1;

    std::int32_t add_state(std::unique_ptr<State> s)
    {
        std::lock_guard<std::mutex> lk(g_mtx);
        if (g_next_handle >= INT32_MAX - 1) g_next_handle = 1;
        std::int32_t h = g_next_handle++;
        g_states[h] = std::move(s);
        return h;
    }

    // The state of a handle (nullptr + InvalidHandle when missing or of another kind). Runner thread only.
    State* get_state(std::int32_t h, const char* fn, std::initializer_list<Kind> kinds)
    {
        std::lock_guard<std::mutex> lk(g_mtx);
        auto it = g_states.find(h);
        if (it == g_states.end())
        {
            fail(kInvalidHandle, std::string(fn) + ": " + std::to_string(h) + " is not a live handle");
            return nullptr;
        }
        for (Kind k : kinds)
            if (it->second->kind == k) return it->second.get();
        fail(kInvalidHandle, std::string(fn) + ": handle " + std::to_string(h) + " is a " + kind_name(it->second->kind) + " state");
        return nullptr;
    }

    void drop_state(std::int32_t h)
    {
        std::unique_ptr<State> s;
        {
            std::lock_guard<std::mutex> lk(g_mtx);
            auto it = g_states.find(h);
            if (it == g_states.end()) return;
            s = std::move(it->second);
            g_states.erase(it);
        }
    }

    std::int32_t new_state(Kind k, std::size_t bytes, const char* fn, std::unique_ptr<State>& out)
    {
        out = std::make_unique<State>(k, bytes);
        if (!out->mem)
        {
            out.reset();
            return fail(kOutOfMemory, std::string(fn) + ": out of memory");
        }
        return kOk;
    }

    // ------------------------------------------------------------------------------------------------------------
    // Password hashing limits
    // ------------------------------------------------------------------------------------------------------------
    bool pw_limits(double ops, double mem, const char* fn, unsigned long long& o, std::size_t& m)
    {
        if (!(ops >= 1) || ops != std::floor(ops) || ops > 4294967295.0)
            return fail_false(kInvalidArgument, std::string(fn) + ": opslimit must be a whole number from 1 to 4294967295");
        if (!(mem >= 0) || mem != std::floor(mem) || mem > static_cast<double>(ls::crypto_pwhash_memlimit_max()))
            return fail_false(kInvalidArgument, std::string(fn) + ": memlimit out of range");
        o = static_cast<unsigned long long>(ops);
        m = static_cast<std::size_t>(mem);
        if (o < ls::crypto_pwhash_opslimit_min())
            return fail_false(kInvalidArgument, std::string(fn) + ": opslimit below " + std::to_string(ls::crypto_pwhash_opslimit_min()));
        if (m < ls::crypto_pwhash_memlimit_min())
            return fail_false(kInvalidArgument, std::string(fn) + ": memlimit below " + std::to_string(ls::crypto_pwhash_memlimit_min()));
        return true;
    }

    bool looks_like_pwhash(std::string_view h)
    {
        return h.size() < crypto_pwhash_STRBYTES && (h.rfind("$argon2id$", 0) == 0 || h.rfind("$argon2i$", 0) == 0);
    }

    // ------------------------------------------------------------------------------------------------------------
    // Async password hashing
    // ------------------------------------------------------------------------------------------------------------
    std::atomic<int> g_jobs{0};
    std::atomic<std::uint32_t> g_generation{1};
    std::atomic<std::int32_t> g_next_request{1};

    std::int32_t next_request()
    {
        std::int32_t r = g_next_request.fetch_add(1);
        if (r <= 0 || r >= INT32_MAX - 1)
        {
            g_next_request.store(2);
            r = 1;
        }
        return r;
    }

    SodiumPwhashResult pw_result(std::int32_t request, std::int32_t err, std::string msg)
    {
        SodiumPwhashResult r{};
        r.request = request;
        r.success = (err == kOk);
        r.error = static_cast<SodiumError>(err);
        r.message = std::move(msg);
        r.valid = false;
        return r;
    }

    // Stores the bytes of a string in memory that is wiped when released
    struct Secret
    {
        std::vector<char> v;
        explicit Secret(std::string_view s) : v(s.begin(), s.end()) {}
        ~Secret()
        {
            if (!v.empty()) ls::sodium_memzero(v.data(), v.size());
        }
        const char* data() const { return v.empty() ? "" : v.data(); }
        std::size_t size() const { return v.size(); }
    };
}  // namespace

// =====================================================================================================================
// Library
// =====================================================================================================================

std::int32_t sodium_init()
{
    if (ls::sodium_init() < 0) return fail(kFailed, "sodium_init: libsodium could not start");
    g_ready.store(true);
    ok();
    return kOk;
}

void sodium_shutdown()
{
    g_generation.fetch_add(1);  // running password hashes finish without calling back
    std::unordered_map<std::int32_t, std::unique_ptr<State>> old;
    {
        std::lock_guard<std::mutex> lk(g_mtx);
        old.swap(g_states);
    }
    old.clear();
    ok();
}

bool sodium_is_ready() { return g_ready.load(); }

std::int32_t sodium_on_ready(const GMFunction& callback)
{
    if (!g_ready.load()) ::sodium_init();
    SodiumReadyResult r{};
    r.success = g_ready.load();
    r.error = r.success ? SodiumError::Ok : SodiumError::Failed;
    r.message = r.success ? "" : "libsodium could not start";
    r.version = sodium_get_version();
    callback.call(r);
    ok();
    return kOk;
}

std::string sodium_get_version()
{
    return std::string("GMSodium " GMSODIUM_VERSION " (libsodium ") + ls::sodium_version_string() + ")";
}

std::int32_t sodium_last_error_code() { return tl_err_code; }

std::string sodium_last_error() { return tl_err_msg; }

std::int32_t sodium_handle_count()
{
    std::lock_guard<std::mutex> lk(g_mtx);
    return static_cast<std::int32_t>(g_states.size());
}

bool sodium_is_valid(std::int32_t handle)
{
    std::lock_guard<std::mutex> lk(g_mtx);
    return g_states.find(handle) != g_states.end();
}

std::int32_t sodium_free(std::int32_t handle)
{
    {
        std::lock_guard<std::mutex> lk(g_mtx);
        if (g_states.find(handle) == g_states.end())
            return fail(kInvalidHandle, "sodium_free: " + std::to_string(handle) + " is not a live handle");
    }
    drop_state(handle);
    ok();
    return kOk;
}

// =====================================================================================================================
// Random data
// =====================================================================================================================

std::int32_t sodium_randombytes_buf(GMBuffer out, std::int32_t offset, std::int32_t size)
{
    static const char* fn = "sodium_randombytes_buf";
    if (!ready(fn)) return tl_err_code;
    Range o;
    if (!out_range(out, offset, size, fn, "out", o)) return tl_err_code;
    ls::randombytes_buf(o.p, o.n);
    ok();
    return size;
}

std::int32_t sodium_randombytes_buf_deterministic(GMBuffer out, std::int32_t offset, std::int32_t size, GMBuffer seed, std::int32_t seed_offset)
{
    static const char* fn = "sodium_randombytes_buf_deterministic";
    if (!ready(fn)) return tl_err_code;
    Range o, s;
    if (!in_range(seed, seed_offset, randombytes_SEEDBYTES, fn, "seed", s)) return tl_err_code;
    if (!out_range(out, offset, size, fn, "out", o)) return tl_err_code;
    Detach d;
    d(s, o);
    ls::randombytes_buf_deterministic(o.p, o.n, s.p);
    ok();
    return size;
}

double sodium_randombytes_uniform(double upper_bound)
{
    if (!ready("sodium_randombytes_uniform")) return -1;
    if (!(upper_bound >= 1) || upper_bound > 4294967295.0 || upper_bound != std::floor(upper_bound))
    {
        fail(kInvalidArgument, "sodium_randombytes_uniform: upper_bound must be a whole number from 1 to 4294967295");
        return -1;
    }
    ok();
    return static_cast<double>(ls::randombytes_uniform(static_cast<std::uint32_t>(upper_bound)));
}

double sodium_randombytes_random()
{
    if (!ready("sodium_randombytes_random")) return -1;
    ok();
    return static_cast<double>(ls::randombytes_random());
}

// =====================================================================================================================
// Helpers
// =====================================================================================================================

std::string sodium_bin2hex(GMBuffer data, std::int32_t offset, std::int32_t size)
{
    static const char* fn = "sodium_bin2hex";
    if (!ready(fn)) return std::string();
    Range r;
    if (!in_range(data, offset, size, fn, "data", r)) return std::string();
    ok();
    return to_hex(r.p, r.n);
}

std::int32_t sodium_hex2bin(std::string_view hex, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "sodium_hex2bin";
    if (!ready(fn)) return tl_err_code;
    if (hex.size() % 2 != 0) return fail(kInvalidEncoding, std::string(fn) + ": odd number of hex digits");
    for (char c : hex)
        if (!((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')))
            return fail(kInvalidEncoding, std::string(fn) + ": not a hex digit: '" + std::string(1, c) + "'");
    std::int64_t n = static_cast<std::int64_t>(hex.size() / 2);
    Range o;
    if (!out_range(out, offset, n, fn, "out", o)) return tl_err_code;
    std::size_t len = 0;
    if (n > 0 && ls::sodium_hex2bin(o.p, o.n, hex.data(), hex.size(), nullptr, &len, nullptr) != 0)
        return fail(kInvalidEncoding, std::string(fn) + ": invalid hex");
    ok();
    return static_cast<std::int32_t>(n);
}

std::string sodium_bin2base64(GMBuffer data, std::int32_t offset, std::int32_t size, SodiumBase64 variant)
{
    static const char* fn = "sodium_bin2base64";
    if (!ready(fn)) return std::string();
    if (!valid_variant(static_cast<std::int32_t>(variant))) return fail_str(kInvalidArgument, std::string(fn) + ": unknown variant");
    Range r;
    if (!in_range(data, offset, size, fn, "data", r)) return std::string();
    ok();
    return to_b64(r.p, r.n, static_cast<int>(variant));
}

std::int32_t sodium_base642bin(std::string_view base64, SodiumBase64 variant, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "sodium_base642bin";
    if (!ready(fn)) return tl_err_code;
    if (!valid_variant(static_cast<std::int32_t>(variant))) return fail(kInvalidArgument, std::string(fn) + ": unknown variant");
    std::vector<std::uint8_t> bin;
    if (!from_b64(base64, static_cast<int>(variant), bin)) return fail(kInvalidEncoding, std::string(fn) + ": invalid base64 for this variant");
    Range o;
    if (!out_range(out, offset, static_cast<std::int64_t>(bin.size()), fn, "out", o)) return tl_err_code;
    if (!bin.empty()) std::memcpy(o.p, bin.data(), bin.size());
    ok();
    return static_cast<std::int32_t>(bin.size());
}

std::int32_t sodium_base64_decoded_size(std::string_view base64, SodiumBase64 variant)
{
    static const char* fn = "sodium_base64_decoded_size";
    if (!ready(fn)) return tl_err_code;
    if (!valid_variant(static_cast<std::int32_t>(variant))) return fail(kInvalidArgument, std::string(fn) + ": unknown variant");
    std::vector<std::uint8_t> bin;
    if (!from_b64(base64, static_cast<int>(variant), bin)) return fail(kInvalidEncoding, std::string(fn) + ": invalid base64 for this variant");
    ok();
    return static_cast<std::int32_t>(bin.size());
}

bool sodium_memcmp(GMBuffer a, std::int32_t a_offset, GMBuffer b, std::int32_t b_offset, std::int32_t size)
{
    static const char* fn = "sodium_memcmp";
    if (!ready(fn)) return false;
    Range ra, rb;
    if (!in_range(a, a_offset, size, fn, "a", ra) || !in_range(b, b_offset, size, fn, "b", rb)) return false;
    ok();
    return ra.n == 0 || ls::sodium_memcmp(ra.p, rb.p, ra.n) == 0;
}

std::int32_t sodium_compare(GMBuffer a, std::int32_t a_offset, GMBuffer b, std::int32_t b_offset, std::int32_t size)
{
    static const char* fn = "sodium_compare";
    if (!ready(fn)) return -2;
    Range ra, rb;
    if (!in_range(a, a_offset, size, fn, "a", ra) || !in_range(b, b_offset, size, fn, "b", rb)) return -2;
    ok();
    return ra.n == 0 ? 0 : ls::sodium_compare(ra.p, rb.p, ra.n);
}

bool sodium_is_zero(GMBuffer data, std::int32_t offset, std::int32_t size)
{
    static const char* fn = "sodium_is_zero";
    if (!ready(fn)) return false;
    Range r;
    if (!in_range(data, offset, size, fn, "data", r)) return false;
    ok();
    return r.n == 0 || ls::sodium_is_zero(r.p, r.n) == 1;
}

std::int32_t sodium_memzero(GMBuffer data, std::int32_t offset, std::int32_t size)
{
    static const char* fn = "sodium_memzero";
    Range r;
    if (!in_range(data, offset, size, fn, "data", r)) return tl_err_code;
    if (r.n > 0) ls::sodium_memzero(r.p, r.n);
    ok();
    return kOk;
}

std::int32_t sodium_increment(GMBuffer data, std::int32_t offset, std::int32_t size)
{
    static const char* fn = "sodium_increment";
    if (!ready(fn)) return tl_err_code;
    Range r;
    if (!in_range(data, offset, size, fn, "data", r)) return tl_err_code;
    if (r.n > 0) ls::sodium_increment(r.p, r.n);
    ok();
    return kOk;
}

// =====================================================================================================================
// Generic hashing (BLAKE2b)
// =====================================================================================================================

namespace
{
    bool check_hash_size(std::int32_t hash_size, const char* fn)
    {
        if (hash_size < static_cast<std::int32_t>(crypto_generichash_BYTES_MIN) || hash_size > static_cast<std::int32_t>(crypto_generichash_BYTES_MAX))
            return fail_false(kInvalidArgument, std::string(fn) + ": hash_size must be 16..64");
        return true;
    }

    bool check_gh_key(std::int32_t key_size, const char* fn)
    {
        if (key_size < static_cast<std::int32_t>(crypto_generichash_KEYBYTES_MIN) || key_size > static_cast<std::int32_t>(crypto_generichash_KEYBYTES_MAX))
            return fail_false(kInvalidArgument, std::string(fn) + ": key_size must be 16..64");
        return true;
    }

    // keygen-style functions: fill `n` bytes at out/offset with random data
    std::int32_t keygen(GMBuffer out, std::int32_t offset, std::size_t n, const char* fn)
    {
        if (!ready(fn)) return tl_err_code;
        Range o;
        if (!out_range(out, offset, static_cast<std::int64_t>(n), fn, "out", o)) return tl_err_code;
        ls::randombytes_buf(o.p, o.n);
        ok();
        return static_cast<std::int32_t>(n);
    }

    std::int32_t generichash_impl(GMBuffer data, std::int32_t offset, std::int32_t size, const GMBuffer* key, std::int32_t key_offset,
                                  std::int32_t key_size, GMBuffer out, std::int32_t out_offset, std::int32_t hash_size, const char* fn)
    {
        if (!ready(fn)) return tl_err_code;
        if (!check_hash_size(hash_size, fn)) return tl_err_code;
        Range d, k, o;
        if (!in_range(data, offset, size, fn, "data", d)) return tl_err_code;
        if (key)
        {
            if (!check_gh_key(key_size, fn)) return tl_err_code;
            if (!in_range(*key, key_offset, key_size, fn, "key", k)) return tl_err_code;
        }
        if (!out_range(out, out_offset, hash_size, fn, "out", o)) return tl_err_code;
        Detach det;
        det(d, o);
        if (key) det(k, o);
        ls::crypto_generichash(o.p, o.n, d.p, d.n, key ? k.p : nullptr, key ? k.n : 0);
        ok();
        return hash_size;
    }
}  // namespace

std::int32_t sodium_generichash(GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer out, std::int32_t out_offset, std::int32_t hash_size)
{
    return generichash_impl(data, offset, size, nullptr, 0, 0, out, out_offset, hash_size, "sodium_generichash");
}

std::int32_t sodium_generichash_keyed(GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer key, std::int32_t key_offset, std::int32_t key_size,
                                      GMBuffer out, std::int32_t out_offset, std::int32_t hash_size)
{
    return generichash_impl(data, offset, size, &key, key_offset, key_size, out, out_offset, hash_size, "sodium_generichash_keyed");
}

std::int32_t sodium_generichash_keygen(GMBuffer out, std::int32_t offset)
{
    return keygen(out, offset, crypto_generichash_KEYBYTES, "sodium_generichash_keygen");
}

namespace
{
    std::int32_t gh_init(const std::uint8_t* key, std::size_t key_size, std::int32_t hash_size, const char* fn)
    {
        std::unique_ptr<State> s;
        if (new_state(Kind::Generichash, ls::crypto_generichash_statebytes(), fn, s) != kOk) return tl_err_code;
        s->out_size = static_cast<std::size_t>(hash_size);
        ls::crypto_generichash_init(static_cast<ls::crypto_generichash_state*>(s->mem), key, key_size, s->out_size);
        ok();
        return add_state(std::move(s));
    }
}  // namespace

std::int32_t sodium_generichash_init(std::int32_t hash_size)
{
    static const char* fn = "sodium_generichash_init";
    if (!ready(fn)) return tl_err_code;
    if (!check_hash_size(hash_size, fn)) return tl_err_code;
    return gh_init(nullptr, 0, hash_size, fn);
}

std::int32_t sodium_generichash_init_keyed(GMBuffer key, std::int32_t key_offset, std::int32_t key_size, std::int32_t hash_size)
{
    static const char* fn = "sodium_generichash_init_keyed";
    if (!ready(fn)) return tl_err_code;
    if (!check_hash_size(hash_size, fn) || !check_gh_key(key_size, fn)) return tl_err_code;
    Range k;
    if (!in_range(key, key_offset, key_size, fn, "key", k)) return tl_err_code;
    return gh_init(k.p, k.n, hash_size, fn);
}

std::int32_t sodium_hash_update(std::int32_t handle, GMBuffer data, std::int32_t offset, std::int32_t size)
{
    static const char* fn = "sodium_hash_update";
    if (!ready(fn)) return tl_err_code;
    State* s = get_state(handle, fn, {Kind::Generichash, Kind::Sha256, Kind::Sha512, Kind::HmacSha256, Kind::HmacSha512, Kind::Sign});
    if (!s) return tl_err_code;
    Range d;
    if (!in_range(data, offset, size, fn, "data", d)) return tl_err_code;
    switch (s->kind)
    {
        case Kind::Generichash: ls::crypto_generichash_update(static_cast<ls::crypto_generichash_state*>(s->mem), d.p, d.n); break;
        case Kind::Sha256: ls::crypto_hash_sha256_update(static_cast<ls::crypto_hash_sha256_state*>(s->mem), d.p, d.n); break;
        case Kind::Sha512: ls::crypto_hash_sha512_update(static_cast<ls::crypto_hash_sha512_state*>(s->mem), d.p, d.n); break;
        case Kind::HmacSha256: ls::crypto_auth_hmacsha256_update(static_cast<ls::crypto_auth_hmacsha256_state*>(s->mem), d.p, d.n); break;
        case Kind::HmacSha512: ls::crypto_auth_hmacsha512_update(static_cast<ls::crypto_auth_hmacsha512_state*>(s->mem), d.p, d.n); break;
        case Kind::Sign: ls::crypto_sign_update(static_cast<ls::crypto_sign_state*>(s->mem), d.p, d.n); break;
        default: break;
    }
    ok();
    return kOk;
}

std::int32_t sodium_hash_final(std::int32_t handle, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_hash_final";
    if (!ready(fn)) return tl_err_code;
    State* s = get_state(handle, fn, {Kind::Generichash, Kind::Sha256, Kind::Sha512, Kind::HmacSha256, Kind::HmacSha512});
    if (!s)
    {
        if (sodium_is_valid(handle)) fail(kInvalidHandle, std::string(fn) + ": handle " + std::to_string(handle) +
                                                              " is not a hash state (sign states end with sodium_sign_final_create / _verify)");
        return tl_err_code;
    }
    std::size_t n = 0;
    switch (s->kind)
    {
        case Kind::Generichash: n = s->out_size; break;
        case Kind::Sha256: n = crypto_hash_sha256_BYTES; break;
        case Kind::Sha512: n = crypto_hash_sha512_BYTES; break;
        case Kind::HmacSha256: n = crypto_auth_hmacsha256_BYTES; break;
        case Kind::HmacSha512: n = crypto_auth_hmacsha512_BYTES; break;
        default: break;
    }
    Range o;
    if (!out_range(out, out_offset, static_cast<std::int64_t>(n), fn, "out", o)) return tl_err_code;  // the state stays: retry
    switch (s->kind)
    {
        case Kind::Generichash: ls::crypto_generichash_final(static_cast<ls::crypto_generichash_state*>(s->mem), o.p, n); break;
        case Kind::Sha256: ls::crypto_hash_sha256_final(static_cast<ls::crypto_hash_sha256_state*>(s->mem), o.p); break;
        case Kind::Sha512: ls::crypto_hash_sha512_final(static_cast<ls::crypto_hash_sha512_state*>(s->mem), o.p); break;
        case Kind::HmacSha256: ls::crypto_auth_hmacsha256_final(static_cast<ls::crypto_auth_hmacsha256_state*>(s->mem), o.p); break;
        case Kind::HmacSha512: ls::crypto_auth_hmacsha512_final(static_cast<ls::crypto_auth_hmacsha512_state*>(s->mem), o.p); break;
        default: break;
    }
    drop_state(handle);
    ok();
    return static_cast<std::int32_t>(n);
}

std::string sodium_generichash_string(std::string_view text, std::int32_t hash_size)
{
    static const char* fn = "sodium_generichash_string";
    if (!ready(fn)) return std::string();
    if (!check_hash_size(hash_size, fn)) return std::string();
    std::uint8_t h[crypto_generichash_BYTES_MAX];
    ls::crypto_generichash(h, static_cast<std::size_t>(hash_size), reinterpret_cast<const std::uint8_t*>(text.data()), text.size(), nullptr, 0);
    ok();
    return to_hex(h, static_cast<std::size_t>(hash_size));
}

// =====================================================================================================================
// SHA-2, HMAC, auth, shorthash
// =====================================================================================================================

std::int32_t sodium_sha256(GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_sha256";
    if (!ready(fn)) return tl_err_code;
    Range d, o;
    if (!in_range(data, offset, size, fn, "data", d) || !out_range(out, out_offset, crypto_hash_sha256_BYTES, fn, "out", o)) return tl_err_code;
    Detach det;
    det(d, o);
    ls::crypto_hash_sha256(o.p, d.p, d.n);
    ok();
    return crypto_hash_sha256_BYTES;
}

std::int32_t sodium_sha512(GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_sha512";
    if (!ready(fn)) return tl_err_code;
    Range d, o;
    if (!in_range(data, offset, size, fn, "data", d) || !out_range(out, out_offset, crypto_hash_sha512_BYTES, fn, "out", o)) return tl_err_code;
    Detach det;
    det(d, o);
    ls::crypto_hash_sha512(o.p, d.p, d.n);
    ok();
    return crypto_hash_sha512_BYTES;
}

std::int32_t sodium_sha256_init()
{
    static const char* fn = "sodium_sha256_init";
    if (!ready(fn)) return tl_err_code;
    std::unique_ptr<State> s;
    if (new_state(Kind::Sha256, ls::crypto_hash_sha256_statebytes(), fn, s) != kOk) return tl_err_code;
    ls::crypto_hash_sha256_init(static_cast<ls::crypto_hash_sha256_state*>(s->mem));
    ok();
    return add_state(std::move(s));
}

std::int32_t sodium_sha512_init()
{
    static const char* fn = "sodium_sha512_init";
    if (!ready(fn)) return tl_err_code;
    std::unique_ptr<State> s;
    if (new_state(Kind::Sha512, ls::crypto_hash_sha512_statebytes(), fn, s) != kOk) return tl_err_code;
    ls::crypto_hash_sha512_init(static_cast<ls::crypto_hash_sha512_state*>(s->mem));
    ok();
    return add_state(std::move(s));
}

std::string sodium_sha256_string(std::string_view text)
{
    if (!ready("sodium_sha256_string")) return std::string();
    std::uint8_t h[crypto_hash_sha256_BYTES];
    ls::crypto_hash_sha256(h, reinterpret_cast<const std::uint8_t*>(text.data()), text.size());
    ok();
    return to_hex(h, sizeof h);
}

std::string sodium_sha512_string(std::string_view text)
{
    if (!ready("sodium_sha512_string")) return std::string();
    std::uint8_t h[crypto_hash_sha512_BYTES];
    ls::crypto_hash_sha512(h, reinterpret_cast<const std::uint8_t*>(text.data()), text.size());
    ok();
    return to_hex(h, sizeof h);
}

namespace
{
    void hmac256(std::uint8_t* out, const std::uint8_t* d, std::size_t dn, const std::uint8_t* k, std::size_t kn)
    {
        ls::crypto_auth_hmacsha256_state st;
        ls::crypto_auth_hmacsha256_init(&st, k, kn);
        ls::crypto_auth_hmacsha256_update(&st, d, dn);
        ls::crypto_auth_hmacsha256_final(&st, out);
        ls::sodium_memzero(&st, sizeof st);
    }

    void hmac512(std::uint8_t* out, const std::uint8_t* d, std::size_t dn, const std::uint8_t* k, std::size_t kn)
    {
        ls::crypto_auth_hmacsha512_state st;
        ls::crypto_auth_hmacsha512_init(&st, k, kn);
        ls::crypto_auth_hmacsha512_update(&st, d, dn);
        ls::crypto_auth_hmacsha512_final(&st, out);
        ls::sodium_memzero(&st, sizeof st);
    }

    std::int32_t hmac_impl(bool big, GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer key, std::int32_t key_offset, std::int32_t key_size,
                           GMBuffer out, std::int32_t out_offset, const char* fn)
    {
        if (!ready(fn)) return tl_err_code;
        std::size_t n = big ? crypto_auth_hmacsha512_BYTES : crypto_auth_hmacsha256_BYTES;
        Range d, k, o;
        if (!in_range(data, offset, size, fn, "data", d) || !in_range(key, key_offset, key_size, fn, "key", k) ||
            !out_range(out, out_offset, static_cast<std::int64_t>(n), fn, "out", o))
            return tl_err_code;
        Detach det;
        det(d, o);
        det(k, o);
        if (big) hmac512(o.p, d.p, d.n, k.p, k.n);
        else hmac256(o.p, d.p, d.n, k.p, k.n);
        ok();
        return static_cast<std::int32_t>(n);
    }

    bool hmac_verify_impl(bool big, GMBuffer mac, std::int32_t mac_offset, GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer key,
                          std::int32_t key_offset, std::int32_t key_size, const char* fn)
    {
        if (!ready(fn)) return false;
        std::size_t n = big ? crypto_auth_hmacsha512_BYTES : crypto_auth_hmacsha256_BYTES;
        Range m, d, k;
        if (!in_range(mac, mac_offset, static_cast<std::int64_t>(n), fn, "mac", m) || !in_range(data, offset, size, fn, "data", d) ||
            !in_range(key, key_offset, key_size, fn, "key", k))
            return false;
        std::uint8_t h[crypto_auth_hmacsha512_BYTES];
        if (big) hmac512(h, d.p, d.n, k.p, k.n);
        else hmac256(h, d.p, d.n, k.p, k.n);
        bool good = ls::sodium_memcmp(h, m.p, n) == 0;
        ls::sodium_memzero(h, sizeof h);
        if (!good) return fail_false(kVerifyFailed, std::string(fn) + ": the MAC does not match");
        ok();
        return true;
    }

    std::int32_t hmac_init_impl(bool big, GMBuffer key, std::int32_t key_offset, std::int32_t key_size, const char* fn)
    {
        if (!ready(fn)) return tl_err_code;
        Range k;
        if (!in_range(key, key_offset, key_size, fn, "key", k)) return tl_err_code;
        std::unique_ptr<State> s;
        if (big)
        {
            if (new_state(Kind::HmacSha512, ls::crypto_auth_hmacsha512_statebytes(), fn, s) != kOk) return tl_err_code;
            ls::crypto_auth_hmacsha512_init(static_cast<ls::crypto_auth_hmacsha512_state*>(s->mem), k.p, k.n);
        }
        else
        {
            if (new_state(Kind::HmacSha256, ls::crypto_auth_hmacsha256_statebytes(), fn, s) != kOk) return tl_err_code;
            ls::crypto_auth_hmacsha256_init(static_cast<ls::crypto_auth_hmacsha256_state*>(s->mem), k.p, k.n);
        }
        ok();
        return add_state(std::move(s));
    }
}  // namespace

std::int32_t sodium_hmac_sha256(GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer key, std::int32_t key_offset, std::int32_t key_size, GMBuffer out,
                                std::int32_t out_offset)
{
    return hmac_impl(false, data, offset, size, key, key_offset, key_size, out, out_offset, "sodium_hmac_sha256");
}

std::int32_t sodium_hmac_sha512(GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer key, std::int32_t key_offset, std::int32_t key_size, GMBuffer out,
                                std::int32_t out_offset)
{
    return hmac_impl(true, data, offset, size, key, key_offset, key_size, out, out_offset, "sodium_hmac_sha512");
}

bool sodium_hmac_sha256_verify(GMBuffer mac, std::int32_t mac_offset, GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer key, std::int32_t key_offset,
                               std::int32_t key_size)
{
    return hmac_verify_impl(false, mac, mac_offset, data, offset, size, key, key_offset, key_size, "sodium_hmac_sha256_verify");
}

bool sodium_hmac_sha512_verify(GMBuffer mac, std::int32_t mac_offset, GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer key, std::int32_t key_offset,
                               std::int32_t key_size)
{
    return hmac_verify_impl(true, mac, mac_offset, data, offset, size, key, key_offset, key_size, "sodium_hmac_sha512_verify");
}

std::int32_t sodium_hmac_sha256_init(GMBuffer key, std::int32_t key_offset, std::int32_t key_size)
{
    return hmac_init_impl(false, key, key_offset, key_size, "sodium_hmac_sha256_init");
}

std::int32_t sodium_hmac_sha512_init(GMBuffer key, std::int32_t key_offset, std::int32_t key_size)
{
    return hmac_init_impl(true, key, key_offset, key_size, "sodium_hmac_sha512_init");
}

std::string sodium_hmac_sha256_string(std::string_view text, std::string_view key)
{
    if (!ready("sodium_hmac_sha256_string")) return std::string();
    std::uint8_t h[crypto_auth_hmacsha256_BYTES];
    hmac256(h, reinterpret_cast<const std::uint8_t*>(text.data()), text.size(), reinterpret_cast<const std::uint8_t*>(key.data()), key.size());
    ok();
    return to_hex(h, sizeof h);
}

std::int32_t sodium_auth(GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer key, std::int32_t key_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_auth";
    if (!ready(fn)) return tl_err_code;
    Range d, k, o;
    if (!in_range(data, offset, size, fn, "data", d) || !in_range(key, key_offset, crypto_auth_KEYBYTES, fn, "key", k) ||
        !out_range(out, out_offset, crypto_auth_BYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(d, o);
    det(k, o);
    ls::crypto_auth(o.p, d.p, d.n, k.p);
    ok();
    return crypto_auth_BYTES;
}

bool sodium_auth_verify(GMBuffer mac, std::int32_t mac_offset, GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer key, std::int32_t key_offset)
{
    static const char* fn = "sodium_auth_verify";
    if (!ready(fn)) return false;
    Range m, d, k;
    if (!in_range(mac, mac_offset, crypto_auth_BYTES, fn, "mac", m) || !in_range(data, offset, size, fn, "data", d) ||
        !in_range(key, key_offset, crypto_auth_KEYBYTES, fn, "key", k))
        return false;
    if (ls::crypto_auth_verify(m.p, d.p, d.n, k.p) != 0) return fail_false(kVerifyFailed, std::string(fn) + ": the MAC does not match");
    ok();
    return true;
}

std::int32_t sodium_auth_keygen(GMBuffer out, std::int32_t offset) { return keygen(out, offset, crypto_auth_KEYBYTES, "sodium_auth_keygen"); }

std::int32_t sodium_shorthash(GMBuffer data, std::int32_t offset, std::int32_t size, GMBuffer key, std::int32_t key_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_shorthash";
    if (!ready(fn)) return tl_err_code;
    Range d, k, o;
    if (!in_range(data, offset, size, fn, "data", d) || !in_range(key, key_offset, crypto_shorthash_KEYBYTES, fn, "key", k) ||
        !out_range(out, out_offset, crypto_shorthash_BYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(d, o);
    det(k, o);
    ls::crypto_shorthash(o.p, d.p, d.n, k.p);
    ok();
    return crypto_shorthash_BYTES;
}

// =====================================================================================================================
// Password hashing
// =====================================================================================================================

std::string sodium_pwhash_str(std::string_view password, double opslimit, double memlimit)
{
    static const char* fn = "sodium_pwhash_str";
    if (!ready(fn)) return std::string();
    unsigned long long o;
    std::size_t m;
    if (!pw_limits(opslimit, memlimit, fn, o, m)) return std::string();
    char out[crypto_pwhash_STRBYTES];
    Secret pw(password);
    if (ls::crypto_pwhash_str(out, pw.data(), pw.size(), o, m) != 0)
        return fail_str(kOutOfMemory, std::string(fn) + ": could not get " + std::to_string(m) + " bytes for Argon2");
    ok();
    return std::string(out);
}

bool sodium_pwhash_str_verify(std::string_view hash, std::string_view password)
{
    static const char* fn = "sodium_pwhash_str_verify";
    if (!ready(fn)) return false;
    if (!looks_like_pwhash(hash)) return fail_false(kInvalidEncoding, std::string(fn) + ": not an Argon2 hash string");
    std::string h(hash);
    Secret pw(password);
    if (ls::crypto_pwhash_str_verify(h.c_str(), pw.data(), pw.size()) != 0)
        return fail_false(kVerifyFailed, std::string(fn) + ": the password does not match");
    ok();
    return true;
}

std::int32_t sodium_pwhash_str_needs_rehash(std::string_view hash, double opslimit, double memlimit)
{
    static const char* fn = "sodium_pwhash_str_needs_rehash";
    if (!ready(fn)) return -1;
    unsigned long long o;
    std::size_t m;
    if (!pw_limits(opslimit, memlimit, fn, o, m)) return -1;
    if (!looks_like_pwhash(hash))
    {
        fail(kInvalidEncoding, std::string(fn) + ": not an Argon2 hash string");
        return -1;
    }
    std::string h(hash);
    int r = ls::crypto_pwhash_str_needs_rehash(h.c_str(), o, m);
    if (r < 0)
    {
        fail(kInvalidEncoding, std::string(fn) + ": not a valid Argon2id hash string");
        return -1;
    }
    ok();
    return r;
}

std::int32_t sodium_pwhash_str_async(std::string_view password, double opslimit, double memlimit, const GMFunction& callback)
{
    static const char* fn = "sodium_pwhash_str_async";
    std::int32_t request = next_request();
    unsigned long long o = 0;
    std::size_t m = 0;
    std::int32_t err = kOk;
    if (!ready(fn) || !pw_limits(opslimit, memlimit, fn, o, m)) err = tl_err_code;
    else if (g_jobs.load() >= kMaxPwhashJobs) err = fail(kBusy, std::string(fn) + ": 16 password hashes are already running");
    if (err != kOk)
    {
        callback.call(pw_result(request, err, tl_err_msg));
        return err;
    }
    g_jobs.fetch_add(1);
    auto pw = std::make_shared<Secret>(password);
    std::uint32_t gen = g_generation.load();
    GMFunction cb = callback;
    try
    {
        std::thread([pw, o, m, gen, cb, request]() {
            char out[crypto_pwhash_STRBYTES];
            SodiumPwhashResult r;
            if (ls::crypto_pwhash_str(out, pw->data(), pw->size(), o, m) == 0)
            {
                r = pw_result(request, kOk, "");
                r.hash = out;
            }
            else
                r = pw_result(request, kOutOfMemory, "sodium_pwhash_str_async: could not get " + std::to_string(m) + " bytes for Argon2");
            if (g_generation.load() == gen) cb.call(r);
            g_jobs.fetch_sub(1);
        }).detach();
    }
    catch (...)
    {
        g_jobs.fetch_sub(1);
        err = fail(kFailed, std::string(fn) + ": could not start a thread");
        callback.call(pw_result(request, err, tl_err_msg));
        return err;
    }
    ok();
    return request;
}

std::int32_t sodium_pwhash_str_verify_async(std::string_view hash, std::string_view password, const GMFunction& callback)
{
    static const char* fn = "sodium_pwhash_str_verify_async";
    std::int32_t request = next_request();
    std::int32_t err = kOk;
    if (!ready(fn)) err = tl_err_code;
    else if (!looks_like_pwhash(hash)) err = fail(kInvalidEncoding, std::string(fn) + ": not an Argon2 hash string");
    else if (g_jobs.load() >= kMaxPwhashJobs) err = fail(kBusy, std::string(fn) + ": 16 password hashes are already running");
    if (err != kOk)
    {
        callback.call(pw_result(request, err, tl_err_msg));
        return err;
    }
    g_jobs.fetch_add(1);
    auto pw = std::make_shared<Secret>(password);
    auto h = std::make_shared<std::string>(hash);
    std::uint32_t gen = g_generation.load();
    GMFunction cb = callback;
    try
    {
        std::thread([pw, h, gen, cb, request]() {
            SodiumPwhashResult r = pw_result(request, kOk, "");
            r.valid = ls::crypto_pwhash_str_verify(h->c_str(), pw->data(), pw->size()) == 0;
            if (!r.valid) r.message = "the password does not match";
            if (g_generation.load() == gen) cb.call(r);
            g_jobs.fetch_sub(1);
        }).detach();
    }
    catch (...)
    {
        g_jobs.fetch_sub(1);
        err = fail(kFailed, std::string(fn) + ": could not start a thread");
        callback.call(pw_result(request, err, tl_err_msg));
        return err;
    }
    ok();
    return request;
}

std::int32_t sodium_pwhash(GMBuffer out, std::int32_t out_offset, std::int32_t key_size, std::string_view password, GMBuffer salt, std::int32_t salt_offset,
                           double opslimit, double memlimit, SodiumPwhashAlg alg)
{
    static const char* fn = "sodium_pwhash";
    if (!ready(fn)) return tl_err_code;
    int a = static_cast<int>(alg);
    if (a != crypto_pwhash_ALG_ARGON2I13 && a != crypto_pwhash_ALG_ARGON2ID13) return fail(kInvalidArgument, std::string(fn) + ": unknown algorithm");
    if (key_size < static_cast<std::int32_t>(crypto_pwhash_BYTES_MIN)) return fail(kInvalidArgument, std::string(fn) + ": key_size must be 16 or more");
    if (a == crypto_pwhash_ALG_ARGON2I13 && opslimit < 3) return fail(kInvalidArgument, std::string(fn) + ": Argon2i needs opslimit 3 or more");
    unsigned long long o;
    std::size_t m;
    if (!pw_limits(opslimit, memlimit, fn, o, m)) return tl_err_code;
    Range s, k;
    if (!in_range(salt, salt_offset, crypto_pwhash_SALTBYTES, fn, "salt", s) || !out_range(out, out_offset, key_size, fn, "out", k)) return tl_err_code;
    Detach det;
    det(s, k);
    Secret pw(password);
    if (ls::crypto_pwhash(k.p, k.n, pw.data(), pw.size(), s.p, o, m, a) != 0)
        return fail(kOutOfMemory, std::string(fn) + ": could not get " + std::to_string(m) + " bytes for Argon2");
    ok();
    return key_size;
}

// =====================================================================================================================
// Secretbox
// =====================================================================================================================

std::int32_t sodium_secretbox_keygen(GMBuffer out, std::int32_t offset) { return keygen(out, offset, crypto_secretbox_KEYBYTES, "sodium_secretbox_keygen"); }

std::int32_t sodium_secretbox_easy(GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, GMBuffer nonce, std::int32_t nonce_offset, GMBuffer key,
                                   std::int32_t key_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_secretbox_easy";
    if (!ready(fn)) return tl_err_code;
    Range m, n, k, o;
    if (!in_range(msg, msg_offset, msg_size, fn, "msg", m) || !in_range(nonce, nonce_offset, crypto_secretbox_NONCEBYTES, fn, "nonce", n) ||
        !in_range(key, key_offset, crypto_secretbox_KEYBYTES, fn, "key", k) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(msg_size) + crypto_secretbox_MACBYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(m, o);
    det(n, o);
    det(k, o);
    ls::crypto_secretbox_easy(o.p, m.p, m.n, n.p, k.p);
    ok();
    return static_cast<std::int32_t>(o.n);
}

std::int32_t sodium_secretbox_open_easy(GMBuffer cipher, std::int32_t cipher_offset, std::int32_t cipher_size, GMBuffer nonce, std::int32_t nonce_offset,
                                        GMBuffer key, std::int32_t key_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_secretbox_open_easy";
    if (!ready(fn)) return tl_err_code;
    if (cipher_size < static_cast<std::int32_t>(crypto_secretbox_MACBYTES)) return fail(kInvalidArgument, std::string(fn) + ": cipher_size is below 16");
    Range c, n, k, o;
    if (!in_range(cipher, cipher_offset, cipher_size, fn, "cipher", c) || !in_range(nonce, nonce_offset, crypto_secretbox_NONCEBYTES, fn, "nonce", n) ||
        !in_range(key, key_offset, crypto_secretbox_KEYBYTES, fn, "key", k) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(cipher_size) - crypto_secretbox_MACBYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(c, o);
    det(n, o);
    det(k, o);
    if (ls::crypto_secretbox_open_easy(o.p, c.p, c.n, n.p, k.p) != 0)
        return fail(kVerifyFailed, std::string(fn) + ": wrong key or nonce, or the data was changed");
    ok();
    return static_cast<std::int32_t>(o.n);
}

std::string sodium_secretbox_encrypt_string(std::string_view text, GMBuffer key, std::int32_t key_offset)
{
    static const char* fn = "sodium_secretbox_encrypt_string";
    if (!ready(fn)) return std::string();
    Range k;
    if (!in_range(key, key_offset, crypto_secretbox_KEYBYTES, fn, "key", k)) return std::string();
    std::vector<std::uint8_t> box(crypto_secretbox_NONCEBYTES + crypto_secretbox_MACBYTES + text.size());
    ls::randombytes_buf(box.data(), crypto_secretbox_NONCEBYTES);
    ls::crypto_secretbox_easy(box.data() + crypto_secretbox_NONCEBYTES, reinterpret_cast<const std::uint8_t*>(text.data()), text.size(), box.data(), k.p);
    ok();
    return to_b64(box.data(), box.size(), sodium_base64_VARIANT_ORIGINAL);
}

std::string sodium_secretbox_decrypt_string(std::string_view base64, GMBuffer key, std::int32_t key_offset)
{
    static const char* fn = "sodium_secretbox_decrypt_string";
    if (!ready(fn)) return std::string();
    Range k;
    if (!in_range(key, key_offset, crypto_secretbox_KEYBYTES, fn, "key", k)) return std::string();
    std::vector<std::uint8_t> box;
    if (!from_b64(base64, sodium_base64_VARIANT_ORIGINAL, box)) return fail_str(kInvalidEncoding, std::string(fn) + ": not base64");
    if (box.size() < crypto_secretbox_NONCEBYTES + crypto_secretbox_MACBYTES) return fail_str(kInvalidEncoding, std::string(fn) + ": too short");
    std::string out(box.size() - crypto_secretbox_NONCEBYTES - crypto_secretbox_MACBYTES, '\0');
    std::uint8_t dummy = 0;
    std::uint8_t* op = out.empty() ? &dummy : reinterpret_cast<std::uint8_t*>(&out[0]);
    if (ls::crypto_secretbox_open_easy(op, box.data() + crypto_secretbox_NONCEBYTES, box.size() - crypto_secretbox_NONCEBYTES, box.data(), k.p) != 0)
        return fail_str(kVerifyFailed, std::string(fn) + ": wrong key, or the data was changed");
    ok();
    return out;
}

// =====================================================================================================================
// AEAD: XChaCha20-Poly1305-IETF
// =====================================================================================================================

std::int32_t sodium_aead_keygen(GMBuffer out, std::int32_t offset)
{
    return keygen(out, offset, crypto_aead_xchacha20poly1305_ietf_KEYBYTES, "sodium_aead_keygen");
}

std::int32_t sodium_aead_encrypt(GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, GMBuffer ad, std::int32_t ad_offset, std::int32_t ad_size,
                                 GMBuffer nonce, std::int32_t nonce_offset, GMBuffer key, std::int32_t key_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_aead_encrypt";
    if (!ready(fn)) return tl_err_code;
    Range m, a, n, k, o;
    if (!in_range(msg, msg_offset, msg_size, fn, "msg", m) || !in_range(ad, ad_offset, ad_size, fn, "ad", a) ||
        !in_range(nonce, nonce_offset, crypto_aead_xchacha20poly1305_ietf_NPUBBYTES, fn, "nonce", n) ||
        !in_range(key, key_offset, crypto_aead_xchacha20poly1305_ietf_KEYBYTES, fn, "key", k) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(msg_size) + crypto_aead_xchacha20poly1305_ietf_ABYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(m, o);
    det(a, o);
    det(n, o);
    det(k, o);
    unsigned long long clen = 0;
    ls::crypto_aead_xchacha20poly1305_ietf_encrypt(o.p, &clen, m.p, m.n, a.n ? a.p : nullptr, a.n, nullptr, n.p, k.p);
    ok();
    return static_cast<std::int32_t>(clen);
}

std::int32_t sodium_aead_decrypt(GMBuffer cipher, std::int32_t cipher_offset, std::int32_t cipher_size, GMBuffer ad, std::int32_t ad_offset, std::int32_t ad_size,
                                 GMBuffer nonce, std::int32_t nonce_offset, GMBuffer key, std::int32_t key_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_aead_decrypt";
    if (!ready(fn)) return tl_err_code;
    if (cipher_size < static_cast<std::int32_t>(crypto_aead_xchacha20poly1305_ietf_ABYTES))
        return fail(kInvalidArgument, std::string(fn) + ": cipher_size is below 16");
    Range c, a, n, k, o;
    if (!in_range(cipher, cipher_offset, cipher_size, fn, "cipher", c) || !in_range(ad, ad_offset, ad_size, fn, "ad", a) ||
        !in_range(nonce, nonce_offset, crypto_aead_xchacha20poly1305_ietf_NPUBBYTES, fn, "nonce", n) ||
        !in_range(key, key_offset, crypto_aead_xchacha20poly1305_ietf_KEYBYTES, fn, "key", k) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(cipher_size) - crypto_aead_xchacha20poly1305_ietf_ABYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(c, o);
    det(a, o);
    det(n, o);
    det(k, o);
    unsigned long long mlen = 0;
    if (ls::crypto_aead_xchacha20poly1305_ietf_decrypt(o.p, &mlen, nullptr, c.p, c.n, a.n ? a.p : nullptr, a.n, n.p, k.p) != 0)
        return fail(kVerifyFailed, std::string(fn) + ": wrong key, nonce or additional data, or the data was changed");
    ok();
    return static_cast<std::int32_t>(mlen);
}

std::string sodium_aead_encrypt_string(std::string_view text, std::string_view ad, GMBuffer key, std::int32_t key_offset)
{
    static const char* fn = "sodium_aead_encrypt_string";
    if (!ready(fn)) return std::string();
    Range k;
    if (!in_range(key, key_offset, crypto_aead_xchacha20poly1305_ietf_KEYBYTES, fn, "key", k)) return std::string();
    const std::size_t nb = crypto_aead_xchacha20poly1305_ietf_NPUBBYTES;
    std::vector<std::uint8_t> box(nb + crypto_aead_xchacha20poly1305_ietf_ABYTES + text.size());
    ls::randombytes_buf(box.data(), nb);
    unsigned long long clen = 0;
    ls::crypto_aead_xchacha20poly1305_ietf_encrypt(box.data() + nb, &clen, reinterpret_cast<const std::uint8_t*>(text.data()), text.size(),
                                                   reinterpret_cast<const std::uint8_t*>(ad.data()), ad.size(), nullptr, box.data(), k.p);
    ok();
    return to_b64(box.data(), box.size(), sodium_base64_VARIANT_ORIGINAL);
}

std::string sodium_aead_decrypt_string(std::string_view base64, std::string_view ad, GMBuffer key, std::int32_t key_offset)
{
    static const char* fn = "sodium_aead_decrypt_string";
    if (!ready(fn)) return std::string();
    Range k;
    if (!in_range(key, key_offset, crypto_aead_xchacha20poly1305_ietf_KEYBYTES, fn, "key", k)) return std::string();
    const std::size_t nb = crypto_aead_xchacha20poly1305_ietf_NPUBBYTES;
    std::vector<std::uint8_t> box;
    if (!from_b64(base64, sodium_base64_VARIANT_ORIGINAL, box)) return fail_str(kInvalidEncoding, std::string(fn) + ": not base64");
    if (box.size() < nb + crypto_aead_xchacha20poly1305_ietf_ABYTES) return fail_str(kInvalidEncoding, std::string(fn) + ": too short");
    std::string out(box.size() - nb - crypto_aead_xchacha20poly1305_ietf_ABYTES, '\0');
    std::uint8_t dummy = 0;
    std::uint8_t* op = out.empty() ? &dummy : reinterpret_cast<std::uint8_t*>(&out[0]);
    unsigned long long mlen = 0;
    if (ls::crypto_aead_xchacha20poly1305_ietf_decrypt(op, &mlen, nullptr, box.data() + nb, box.size() - nb, reinterpret_cast<const std::uint8_t*>(ad.data()),
                                                       ad.size(), box.data(), k.p) != 0)
        return fail_str(kVerifyFailed, std::string(fn) + ": wrong key or additional data, or the data was changed");
    ok();
    return out;
}

// =====================================================================================================================
// Box
// =====================================================================================================================

namespace
{
    std::int32_t keypair_impl(int which, GMBuffer pk, std::int32_t pk_offset, GMBuffer sk, std::int32_t sk_offset, const GMBuffer* seed, std::int32_t seed_offset,
                              const char* fn)
    {
        // which: 0 box, 1 sign, 2 kx
        if (!ready(fn)) return tl_err_code;
        std::size_t pkn = which == 1 ? crypto_sign_PUBLICKEYBYTES : 32;
        std::size_t skn = which == 1 ? crypto_sign_SECRETKEYBYTES : 32;
        Range p, s, sd;
        if (!out_range(pk, pk_offset, static_cast<std::int64_t>(pkn), fn, "public_key", p) ||
            !out_range(sk, sk_offset, static_cast<std::int64_t>(skn), fn, "secret_key", s))
            return tl_err_code;
        if (overlaps(p, s)) return fail(kInvalidArgument, std::string(fn) + ": public_key and secret_key overlap");
        std::uint8_t seedcopy[32];
        if (seed)
        {
            if (!in_range(*seed, seed_offset, 32, fn, "seed", sd)) return tl_err_code;
            std::memcpy(seedcopy, sd.p, 32);
        }
        switch (which)
        {
            case 0:
                if (seed) ls::crypto_box_seed_keypair(p.p, s.p, seedcopy);
                else ls::crypto_box_keypair(p.p, s.p);
                break;
            case 1:
                if (seed) ls::crypto_sign_seed_keypair(p.p, s.p, seedcopy);
                else ls::crypto_sign_keypair(p.p, s.p);
                break;
            default:
                if (seed) ls::crypto_kx_seed_keypair(p.p, s.p, seedcopy);
                else ls::crypto_kx_keypair(p.p, s.p);
                break;
        }
        ls::sodium_memzero(seedcopy, sizeof seedcopy);
        ok();
        return kOk;
    }
}  // namespace

std::int32_t sodium_box_keypair(GMBuffer public_key, std::int32_t public_offset, GMBuffer secret_key, std::int32_t secret_offset)
{
    return keypair_impl(0, public_key, public_offset, secret_key, secret_offset, nullptr, 0, "sodium_box_keypair");
}

std::int32_t sodium_box_seed_keypair(GMBuffer public_key, std::int32_t public_offset, GMBuffer secret_key, std::int32_t secret_offset, GMBuffer seed,
                                     std::int32_t seed_offset)
{
    return keypair_impl(0, public_key, public_offset, secret_key, secret_offset, &seed, seed_offset, "sodium_box_seed_keypair");
}

std::int32_t sodium_box_public_from_secret(GMBuffer secret_key, std::int32_t secret_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_box_public_from_secret";
    if (!ready(fn)) return tl_err_code;
    Range s, o;
    if (!in_range(secret_key, secret_offset, crypto_box_SECRETKEYBYTES, fn, "secret_key", s) ||
        !out_range(out, out_offset, crypto_box_PUBLICKEYBYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(s, o);
    if (ls::crypto_scalarmult_base(o.p, s.p) != 0) return fail(kFailed, std::string(fn) + ": not a usable secret key");
    ok();
    return crypto_box_PUBLICKEYBYTES;
}

std::int32_t sodium_box_easy(GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, GMBuffer nonce, std::int32_t nonce_offset, GMBuffer public_key,
                             std::int32_t public_offset, GMBuffer secret_key, std::int32_t secret_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_box_easy";
    if (!ready(fn)) return tl_err_code;
    Range m, n, p, s, o;
    if (!in_range(msg, msg_offset, msg_size, fn, "msg", m) || !in_range(nonce, nonce_offset, crypto_box_NONCEBYTES, fn, "nonce", n) ||
        !in_range(public_key, public_offset, crypto_box_PUBLICKEYBYTES, fn, "public_key", p) ||
        !in_range(secret_key, secret_offset, crypto_box_SECRETKEYBYTES, fn, "secret_key", s) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(msg_size) + crypto_box_MACBYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(m, o);
    det(n, o);
    det(p, o);
    det(s, o);
    if (ls::crypto_box_easy(o.p, m.p, m.n, n.p, p.p, s.p) != 0) return fail(kFailed, std::string(fn) + ": the public key is not acceptable");
    ok();
    return static_cast<std::int32_t>(o.n);
}

std::int32_t sodium_box_open_easy(GMBuffer cipher, std::int32_t cipher_offset, std::int32_t cipher_size, GMBuffer nonce, std::int32_t nonce_offset,
                                  GMBuffer public_key, std::int32_t public_offset, GMBuffer secret_key, std::int32_t secret_offset, GMBuffer out,
                                  std::int32_t out_offset)
{
    static const char* fn = "sodium_box_open_easy";
    if (!ready(fn)) return tl_err_code;
    if (cipher_size < static_cast<std::int32_t>(crypto_box_MACBYTES)) return fail(kInvalidArgument, std::string(fn) + ": cipher_size is below 16");
    Range c, n, p, s, o;
    if (!in_range(cipher, cipher_offset, cipher_size, fn, "cipher", c) || !in_range(nonce, nonce_offset, crypto_box_NONCEBYTES, fn, "nonce", n) ||
        !in_range(public_key, public_offset, crypto_box_PUBLICKEYBYTES, fn, "public_key", p) ||
        !in_range(secret_key, secret_offset, crypto_box_SECRETKEYBYTES, fn, "secret_key", s) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(cipher_size) - crypto_box_MACBYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(c, o);
    det(n, o);
    det(p, o);
    det(s, o);
    if (ls::crypto_box_open_easy(o.p, c.p, c.n, n.p, p.p, s.p) != 0)
        return fail(kVerifyFailed, std::string(fn) + ": wrong keys or nonce, or the data was changed");
    ok();
    return static_cast<std::int32_t>(o.n);
}

std::int32_t sodium_box_seal(GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, GMBuffer public_key, std::int32_t public_offset, GMBuffer out,
                             std::int32_t out_offset)
{
    static const char* fn = "sodium_box_seal";
    if (!ready(fn)) return tl_err_code;
    Range m, p, o;
    if (!in_range(msg, msg_offset, msg_size, fn, "msg", m) || !in_range(public_key, public_offset, crypto_box_PUBLICKEYBYTES, fn, "public_key", p) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(msg_size) + crypto_box_SEALBYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(m, o);
    det(p, o);
    if (ls::crypto_box_seal(o.p, m.p, m.n, p.p) != 0) return fail(kFailed, std::string(fn) + ": the public key is not acceptable");
    ok();
    return static_cast<std::int32_t>(o.n);
}

std::int32_t sodium_box_seal_open(GMBuffer cipher, std::int32_t cipher_offset, std::int32_t cipher_size, GMBuffer public_key, std::int32_t public_offset,
                                  GMBuffer secret_key, std::int32_t secret_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_box_seal_open";
    if (!ready(fn)) return tl_err_code;
    if (cipher_size < static_cast<std::int32_t>(crypto_box_SEALBYTES)) return fail(kInvalidArgument, std::string(fn) + ": cipher_size is below 48");
    Range c, p, s, o;
    if (!in_range(cipher, cipher_offset, cipher_size, fn, "cipher", c) ||
        !in_range(public_key, public_offset, crypto_box_PUBLICKEYBYTES, fn, "public_key", p) ||
        !in_range(secret_key, secret_offset, crypto_box_SECRETKEYBYTES, fn, "secret_key", s) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(cipher_size) - crypto_box_SEALBYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(c, o);
    det(p, o);
    det(s, o);
    if (ls::crypto_box_seal_open(o.p, c.p, c.n, p.p, s.p) != 0)
        return fail(kVerifyFailed, std::string(fn) + ": wrong key pair, or the data was changed");
    ok();
    return static_cast<std::int32_t>(o.n);
}

std::string sodium_box_seal_string(std::string_view text, GMBuffer public_key, std::int32_t public_offset)
{
    static const char* fn = "sodium_box_seal_string";
    if (!ready(fn)) return std::string();
    Range p;
    if (!in_range(public_key, public_offset, crypto_box_PUBLICKEYBYTES, fn, "public_key", p)) return std::string();
    std::vector<std::uint8_t> box(crypto_box_SEALBYTES + text.size());
    if (ls::crypto_box_seal(box.data(), reinterpret_cast<const std::uint8_t*>(text.data()), text.size(), p.p) != 0)
        return fail_str(kFailed, std::string(fn) + ": the public key is not acceptable");
    ok();
    return to_b64(box.data(), box.size(), sodium_base64_VARIANT_ORIGINAL);
}

std::string sodium_box_seal_open_string(std::string_view base64, GMBuffer public_key, std::int32_t public_offset, GMBuffer secret_key, std::int32_t secret_offset)
{
    static const char* fn = "sodium_box_seal_open_string";
    if (!ready(fn)) return std::string();
    Range p, s;
    if (!in_range(public_key, public_offset, crypto_box_PUBLICKEYBYTES, fn, "public_key", p) ||
        !in_range(secret_key, secret_offset, crypto_box_SECRETKEYBYTES, fn, "secret_key", s))
        return std::string();
    std::vector<std::uint8_t> box;
    if (!from_b64(base64, sodium_base64_VARIANT_ORIGINAL, box)) return fail_str(kInvalidEncoding, std::string(fn) + ": not base64");
    if (box.size() < crypto_box_SEALBYTES) return fail_str(kInvalidEncoding, std::string(fn) + ": too short");
    std::string out(box.size() - crypto_box_SEALBYTES, '\0');
    std::uint8_t dummy = 0;
    std::uint8_t* op = out.empty() ? &dummy : reinterpret_cast<std::uint8_t*>(&out[0]);
    if (ls::crypto_box_seal_open(op, box.data(), box.size(), p.p, s.p) != 0)
        return fail_str(kVerifyFailed, std::string(fn) + ": wrong key pair, or the data was changed");
    ok();
    return out;
}

// =====================================================================================================================
// Signatures
// =====================================================================================================================

std::int32_t sodium_sign_keypair(GMBuffer public_key, std::int32_t public_offset, GMBuffer secret_key, std::int32_t secret_offset)
{
    return keypair_impl(1, public_key, public_offset, secret_key, secret_offset, nullptr, 0, "sodium_sign_keypair");
}

std::int32_t sodium_sign_seed_keypair(GMBuffer public_key, std::int32_t public_offset, GMBuffer secret_key, std::int32_t secret_offset, GMBuffer seed,
                                      std::int32_t seed_offset)
{
    return keypair_impl(1, public_key, public_offset, secret_key, secret_offset, &seed, seed_offset, "sodium_sign_seed_keypair");
}

std::int32_t sodium_sign_public_from_secret(GMBuffer secret_key, std::int32_t secret_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_sign_public_from_secret";
    if (!ready(fn)) return tl_err_code;
    Range s, o;
    if (!in_range(secret_key, secret_offset, crypto_sign_SECRETKEYBYTES, fn, "secret_key", s) ||
        !out_range(out, out_offset, crypto_sign_PUBLICKEYBYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(s, o);
    ls::crypto_sign_ed25519_sk_to_pk(o.p, s.p);
    ok();
    return crypto_sign_PUBLICKEYBYTES;
}

std::int32_t sodium_sign(GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, GMBuffer secret_key, std::int32_t secret_offset, GMBuffer out,
                         std::int32_t out_offset)
{
    static const char* fn = "sodium_sign";
    if (!ready(fn)) return tl_err_code;
    Range m, s, o;
    if (!in_range(msg, msg_offset, msg_size, fn, "msg", m) || !in_range(secret_key, secret_offset, crypto_sign_SECRETKEYBYTES, fn, "secret_key", s) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(msg_size) + crypto_sign_BYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(m, o);
    det(s, o);
    unsigned long long n = 0;
    ls::crypto_sign(o.p, &n, m.p, m.n, s.p);
    ok();
    return static_cast<std::int32_t>(n);
}

std::int32_t sodium_sign_open(GMBuffer signed_msg, std::int32_t signed_offset, std::int32_t signed_size, GMBuffer public_key, std::int32_t public_offset,
                              GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_sign_open";
    if (!ready(fn)) return tl_err_code;
    if (signed_size < static_cast<std::int32_t>(crypto_sign_BYTES)) return fail(kInvalidArgument, std::string(fn) + ": signed_size is below 64");
    Range sm, p, o;
    if (!in_range(signed_msg, signed_offset, signed_size, fn, "signed_msg", sm) ||
        !in_range(public_key, public_offset, crypto_sign_PUBLICKEYBYTES, fn, "public_key", p) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(signed_size) - crypto_sign_BYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(sm, o);
    det(p, o);
    unsigned long long n = 0;
    if (ls::crypto_sign_open(o.p, &n, sm.p, sm.n, p.p) != 0) return fail(kVerifyFailed, std::string(fn) + ": the signature is not valid");
    ok();
    return static_cast<std::int32_t>(n);
}

std::int32_t sodium_sign_detached(GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, GMBuffer secret_key, std::int32_t secret_offset, GMBuffer out,
                                  std::int32_t out_offset)
{
    static const char* fn = "sodium_sign_detached";
    if (!ready(fn)) return tl_err_code;
    Range m, s, o;
    if (!in_range(msg, msg_offset, msg_size, fn, "msg", m) || !in_range(secret_key, secret_offset, crypto_sign_SECRETKEYBYTES, fn, "secret_key", s) ||
        !out_range(out, out_offset, crypto_sign_BYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(m, o);
    det(s, o);
    ls::crypto_sign_detached(o.p, nullptr, m.p, m.n, s.p);
    ok();
    return crypto_sign_BYTES;
}

bool sodium_sign_verify_detached(GMBuffer signature, std::int32_t signature_offset, GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size,
                                 GMBuffer public_key, std::int32_t public_offset)
{
    static const char* fn = "sodium_sign_verify_detached";
    if (!ready(fn)) return false;
    Range sg, m, p;
    if (!in_range(signature, signature_offset, crypto_sign_BYTES, fn, "signature", sg) || !in_range(msg, msg_offset, msg_size, fn, "msg", m) ||
        !in_range(public_key, public_offset, crypto_sign_PUBLICKEYBYTES, fn, "public_key", p))
        return false;
    if (ls::crypto_sign_verify_detached(sg.p, m.p, m.n, p.p) != 0) return fail_false(kVerifyFailed, std::string(fn) + ": the signature is not valid");
    ok();
    return true;
}

std::int32_t sodium_sign_init()
{
    static const char* fn = "sodium_sign_init";
    if (!ready(fn)) return tl_err_code;
    std::unique_ptr<State> s;
    if (new_state(Kind::Sign, ls::crypto_sign_statebytes(), fn, s) != kOk) return tl_err_code;
    ls::crypto_sign_init(static_cast<ls::crypto_sign_state*>(s->mem));
    ok();
    return add_state(std::move(s));
}

std::int32_t sodium_sign_final_create(std::int32_t handle, GMBuffer secret_key, std::int32_t secret_offset, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "sodium_sign_final_create";
    if (!ready(fn)) return tl_err_code;
    State* st = get_state(handle, fn, {Kind::Sign});
    if (!st) return tl_err_code;
    Range s, o;
    if (!in_range(secret_key, secret_offset, crypto_sign_SECRETKEYBYTES, fn, "secret_key", s) ||
        !out_range(out, out_offset, crypto_sign_BYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(s, o);
    ls::crypto_sign_final_create(static_cast<ls::crypto_sign_state*>(st->mem), o.p, nullptr, s.p);
    drop_state(handle);
    ok();
    return crypto_sign_BYTES;
}

bool sodium_sign_final_verify(std::int32_t handle, GMBuffer signature, std::int32_t signature_offset, GMBuffer public_key, std::int32_t public_offset)
{
    static const char* fn = "sodium_sign_final_verify";
    if (!ready(fn)) return false;
    State* st = get_state(handle, fn, {Kind::Sign});
    if (!st) return false;
    Range sg, p;
    if (!in_range(signature, signature_offset, crypto_sign_BYTES, fn, "signature", sg) ||
        !in_range(public_key, public_offset, crypto_sign_PUBLICKEYBYTES, fn, "public_key", p))
        return false;
    std::uint8_t sig[crypto_sign_BYTES];
    std::memcpy(sig, sg.p, sizeof sig);
    bool good = ls::crypto_sign_final_verify(static_cast<ls::crypto_sign_state*>(st->mem), sig, p.p) == 0;
    drop_state(handle);
    if (!good) return fail_false(kVerifyFailed, std::string(fn) + ": the signature is not valid");
    ok();
    return true;
}

std::string sodium_sign_string(std::string_view text, GMBuffer secret_key, std::int32_t secret_offset)
{
    static const char* fn = "sodium_sign_string";
    if (!ready(fn)) return std::string();
    Range s;
    if (!in_range(secret_key, secret_offset, crypto_sign_SECRETKEYBYTES, fn, "secret_key", s)) return std::string();
    std::uint8_t sig[crypto_sign_BYTES];
    ls::crypto_sign_detached(sig, nullptr, reinterpret_cast<const std::uint8_t*>(text.data()), text.size(), s.p);
    ok();
    return to_b64(sig, sizeof sig, sodium_base64_VARIANT_ORIGINAL);
}

bool sodium_sign_verify_string(std::string_view signature_base64, std::string_view text, GMBuffer public_key, std::int32_t public_offset)
{
    static const char* fn = "sodium_sign_verify_string";
    if (!ready(fn)) return false;
    Range p;
    if (!in_range(public_key, public_offset, crypto_sign_PUBLICKEYBYTES, fn, "public_key", p)) return false;
    std::vector<std::uint8_t> sig;
    if (!from_b64(signature_base64, sodium_base64_VARIANT_ORIGINAL, sig) || sig.size() != crypto_sign_BYTES)
        return fail_false(kInvalidEncoding, std::string(fn) + ": not a base64 signature of 64 bytes");
    if (ls::crypto_sign_verify_detached(sig.data(), reinterpret_cast<const std::uint8_t*>(text.data()), text.size(), p.p) != 0)
        return fail_false(kVerifyFailed, std::string(fn) + ": the signature is not valid");
    ok();
    return true;
}

// =====================================================================================================================
// Key exchange
// =====================================================================================================================

std::int32_t sodium_kx_keypair(GMBuffer public_key, std::int32_t public_offset, GMBuffer secret_key, std::int32_t secret_offset)
{
    return keypair_impl(2, public_key, public_offset, secret_key, secret_offset, nullptr, 0, "sodium_kx_keypair");
}

std::int32_t sodium_kx_seed_keypair(GMBuffer public_key, std::int32_t public_offset, GMBuffer secret_key, std::int32_t secret_offset, GMBuffer seed,
                                    std::int32_t seed_offset)
{
    return keypair_impl(2, public_key, public_offset, secret_key, secret_offset, &seed, seed_offset, "sodium_kx_seed_keypair");
}

namespace
{
    std::int32_t kx_impl(bool client, GMBuffer rx, std::int32_t rx_offset, GMBuffer tx, std::int32_t tx_offset, GMBuffer own_pk, std::int32_t own_pk_offset,
                         GMBuffer own_sk, std::int32_t own_sk_offset, GMBuffer other_pk, std::int32_t other_pk_offset, const char* fn)
    {
        if (!ready(fn)) return tl_err_code;
        Range r, t, a, b, c;
        if (!out_range(rx, rx_offset, crypto_kx_SESSIONKEYBYTES, fn, "rx", r) || !out_range(tx, tx_offset, crypto_kx_SESSIONKEYBYTES, fn, "tx", t) ||
            !in_range(own_pk, own_pk_offset, crypto_kx_PUBLICKEYBYTES, fn, client ? "client_public" : "server_public", a) ||
            !in_range(own_sk, own_sk_offset, crypto_kx_SECRETKEYBYTES, fn, client ? "client_secret" : "server_secret", b) ||
            !in_range(other_pk, other_pk_offset, crypto_kx_PUBLICKEYBYTES, fn, client ? "server_public" : "client_public", c))
            return tl_err_code;
        if (overlaps(r, t)) return fail(kInvalidArgument, std::string(fn) + ": rx and tx overlap");
        // copy every input (they may overlap either output)
        std::uint8_t pa[32], pb[32], pc[32];
        std::memcpy(pa, a.p, 32);
        std::memcpy(pb, b.p, 32);
        std::memcpy(pc, c.p, 32);
        int res = client ? ls::crypto_kx_client_session_keys(r.p, t.p, pa, pb, pc) : ls::crypto_kx_server_session_keys(r.p, t.p, pa, pb, pc);
        ls::sodium_memzero(pb, sizeof pb);
        if (res != 0) return fail(kVerifyFailed, std::string(fn) + ": the other side's public key is not acceptable");
        ok();
        return kOk;
    }
}  // namespace

std::int32_t sodium_kx_client_session_keys(GMBuffer rx, std::int32_t rx_offset, GMBuffer tx, std::int32_t tx_offset, GMBuffer client_public,
                                           std::int32_t client_public_offset, GMBuffer client_secret, std::int32_t client_secret_offset, GMBuffer server_public,
                                           std::int32_t server_public_offset)
{
    return kx_impl(true, rx, rx_offset, tx, tx_offset, client_public, client_public_offset, client_secret, client_secret_offset, server_public,
                   server_public_offset, "sodium_kx_client_session_keys");
}

std::int32_t sodium_kx_server_session_keys(GMBuffer rx, std::int32_t rx_offset, GMBuffer tx, std::int32_t tx_offset, GMBuffer server_public,
                                           std::int32_t server_public_offset, GMBuffer server_secret, std::int32_t server_secret_offset, GMBuffer client_public,
                                           std::int32_t client_public_offset)
{
    return kx_impl(false, rx, rx_offset, tx, tx_offset, server_public, server_public_offset, server_secret, server_secret_offset, client_public,
                   client_public_offset, "sodium_kx_server_session_keys");
}

// =====================================================================================================================
// Key derivation
// =====================================================================================================================

std::int32_t sodium_kdf_keygen(GMBuffer out, std::int32_t offset) { return keygen(out, offset, crypto_kdf_KEYBYTES, "sodium_kdf_keygen"); }

std::int32_t sodium_kdf_derive_from_key(GMBuffer out, std::int32_t out_offset, std::int32_t subkey_size, double subkey_id, std::string_view context, GMBuffer key,
                                        std::int32_t key_offset)
{
    static const char* fn = "sodium_kdf_derive_from_key";
    if (!ready(fn)) return tl_err_code;
    if (subkey_size < static_cast<std::int32_t>(crypto_kdf_BYTES_MIN) || subkey_size > static_cast<std::int32_t>(crypto_kdf_BYTES_MAX))
        return fail(kInvalidArgument, std::string(fn) + ": subkey_size must be 16..64");
    if (!(subkey_id >= 0) || subkey_id != std::floor(subkey_id) || subkey_id > 9007199254740992.0)
        return fail(kInvalidArgument, std::string(fn) + ": subkey_id must be a whole number from 0 to 2^53");
    if (context.size() != crypto_kdf_CONTEXTBYTES) return fail(kInvalidArgument, std::string(fn) + ": context must be exactly 8 bytes");
    Range k, o;
    if (!in_range(key, key_offset, crypto_kdf_KEYBYTES, fn, "key", k) || !out_range(out, out_offset, subkey_size, fn, "out", o)) return tl_err_code;
    Detach det;
    det(k, o);
    char ctx[crypto_kdf_CONTEXTBYTES];
    std::memcpy(ctx, context.data(), sizeof ctx);
    ls::crypto_kdf_derive_from_key(o.p, o.n, static_cast<std::uint64_t>(subkey_id), ctx, k.p);
    ok();
    return subkey_size;
}

// =====================================================================================================================
// Secretstream
// =====================================================================================================================

std::int32_t sodium_secretstream_keygen(GMBuffer out, std::int32_t offset)
{
    return keygen(out, offset, crypto_secretstream_xchacha20poly1305_KEYBYTES, "sodium_secretstream_keygen");
}

std::int32_t sodium_secretstream_init_push(GMBuffer key, std::int32_t key_offset, GMBuffer header, std::int32_t header_offset)
{
    static const char* fn = "sodium_secretstream_init_push";
    if (!ready(fn)) return tl_err_code;
    Range k, h;
    if (!in_range(key, key_offset, crypto_secretstream_xchacha20poly1305_KEYBYTES, fn, "key", k) ||
        !out_range(header, header_offset, crypto_secretstream_xchacha20poly1305_HEADERBYTES, fn, "header", h))
        return tl_err_code;
    std::uint8_t kc[crypto_secretstream_xchacha20poly1305_KEYBYTES];
    std::memcpy(kc, k.p, sizeof kc);
    std::unique_ptr<State> s;
    if (new_state(Kind::StreamPush, ls::crypto_secretstream_xchacha20poly1305_statebytes(), fn, s) != kOk) return tl_err_code;
    ls::crypto_secretstream_xchacha20poly1305_init_push(static_cast<ls::crypto_secretstream_xchacha20poly1305_state*>(s->mem), h.p, kc);
    ls::sodium_memzero(kc, sizeof kc);
    ok();
    return add_state(std::move(s));
}

std::int32_t sodium_secretstream_push(std::int32_t handle, GMBuffer msg, std::int32_t msg_offset, std::int32_t msg_size, SodiumStreamTag tag, GMBuffer out,
                                      std::int32_t out_offset)
{
    static const char* fn = "sodium_secretstream_push";
    if (!ready(fn)) return tl_err_code;
    State* st = get_state(handle, fn, {Kind::StreamPush});
    if (!st) return tl_err_code;
    int t = static_cast<int>(tag);
    if (t < 0 || t > 3) return fail(kInvalidArgument, std::string(fn) + ": tag must be a SodiumStreamTag (0..3)");
    Range m, o;
    if (!in_range(msg, msg_offset, msg_size, fn, "msg", m) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(msg_size) + crypto_secretstream_xchacha20poly1305_ABYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(m, o);
    unsigned long long n = 0;
    ls::crypto_secretstream_xchacha20poly1305_push(static_cast<ls::crypto_secretstream_xchacha20poly1305_state*>(st->mem), o.p, &n, m.p, m.n, nullptr, 0,
                                                   static_cast<unsigned char>(t));
    st->last_tag = t;
    ok();
    return static_cast<std::int32_t>(n);
}

std::int32_t sodium_secretstream_init_pull(GMBuffer header, std::int32_t header_offset, GMBuffer key, std::int32_t key_offset)
{
    static const char* fn = "sodium_secretstream_init_pull";
    if (!ready(fn)) return tl_err_code;
    Range h, k;
    if (!in_range(header, header_offset, crypto_secretstream_xchacha20poly1305_HEADERBYTES, fn, "header", h) ||
        !in_range(key, key_offset, crypto_secretstream_xchacha20poly1305_KEYBYTES, fn, "key", k))
        return tl_err_code;
    std::unique_ptr<State> s;
    if (new_state(Kind::StreamPull, ls::crypto_secretstream_xchacha20poly1305_statebytes(), fn, s) != kOk) return tl_err_code;
    if (ls::crypto_secretstream_xchacha20poly1305_init_pull(static_cast<ls::crypto_secretstream_xchacha20poly1305_state*>(s->mem), h.p, k.p) != 0)
        return fail(kInvalidEncoding, std::string(fn) + ": not a valid header");
    s->last_tag = -1;
    ok();
    return add_state(std::move(s));
}

std::int32_t sodium_secretstream_pull(std::int32_t handle, GMBuffer cipher, std::int32_t cipher_offset, std::int32_t cipher_size, GMBuffer out,
                                      std::int32_t out_offset)
{
    static const char* fn = "sodium_secretstream_pull";
    if (!ready(fn)) return tl_err_code;
    State* st = get_state(handle, fn, {Kind::StreamPull});
    if (!st) return tl_err_code;
    if (cipher_size < static_cast<std::int32_t>(crypto_secretstream_xchacha20poly1305_ABYTES))
        return fail(kInvalidArgument, std::string(fn) + ": cipher_size is below 17");
    Range c, o;
    if (!in_range(cipher, cipher_offset, cipher_size, fn, "cipher", c) ||
        !out_range(out, out_offset, static_cast<std::int64_t>(cipher_size) - crypto_secretstream_xchacha20poly1305_ABYTES, fn, "out", o))
        return tl_err_code;
    Detach det;
    det(c, o);
    unsigned long long n = 0;
    unsigned char tag = 0;
    if (ls::crypto_secretstream_xchacha20poly1305_pull(static_cast<ls::crypto_secretstream_xchacha20poly1305_state*>(st->mem), o.p, &n, &tag, c.p, c.n, nullptr,
                                                       0) != 0)
        return fail(kVerifyFailed, std::string(fn) + ": wrong key, or a changed, missing, reordered or repeated chunk");
    st->last_tag = tag;
    ok();
    return static_cast<std::int32_t>(n);
}

std::int32_t sodium_secretstream_last_tag(std::int32_t handle)
{
    State* st = get_state(handle, "sodium_secretstream_last_tag", {Kind::StreamPush, Kind::StreamPull});
    if (!st) return tl_err_code;
    ok();
    return st->last_tag;
}

std::int32_t sodium_secretstream_rekey(std::int32_t handle)
{
    static const char* fn = "sodium_secretstream_rekey";
    if (!ready(fn)) return tl_err_code;
    State* st = get_state(handle, fn, {Kind::StreamPush, Kind::StreamPull});
    if (!st) return tl_err_code;
    ls::crypto_secretstream_xchacha20poly1305_rekey(static_cast<ls::crypto_secretstream_xchacha20poly1305_state*>(st->mem));
    ok();
    return kOk;
}
