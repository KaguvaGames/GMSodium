sodium_buffer_wipe_delete(server_sk);
sodium_buffer_wipe_delete(client_sk);
sodium_buffer_wipe_delete(client_keys);
sodium_buffer_wipe_delete(server_keys);
buffer_delete(server_pk);
buffer_delete(client_pk);
if (packet >= 0) buffer_delete(packet);
