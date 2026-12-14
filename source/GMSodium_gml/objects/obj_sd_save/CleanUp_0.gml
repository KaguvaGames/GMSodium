// keys: overwrite before freeing
sodium_buffer_wipe_delete(publisher_sk);
sodium_buffer_wipe_delete(save_key);
sodium_buffer_wipe_delete(device_key);
buffer_delete(publisher_pk);
