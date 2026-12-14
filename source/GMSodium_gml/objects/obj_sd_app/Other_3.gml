// Game End: sodium_shutdown() also runs by itself (the extension's final function); it frees every handle.
if (global.sd_ok) sodium_shutdown();
