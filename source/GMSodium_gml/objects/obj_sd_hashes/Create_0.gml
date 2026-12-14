/// Hashes, MACs and encodings of any text
text = "The quick brown fox jumps over the lazy dog";
key = "secret key";
rnd = sodium_buffer_create(16);
sodium_randombytes_buf(rnd, 0, 16);
