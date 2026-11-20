<?php

return [
    'driver' => env('SESSION_DRIVER', 'database'),
    'connection' => env('SESSION_CONNECTION'),
    'table' => env('SESSION_TABLE', 'SYS_SESSIONS'),
    'lifetime' => (int) env('SESSION_LIFETIME', 60),
    'expire_on_close' => true,
    'encrypt' => false,
    'files' => storage_path('framework/sessions'),
    'cookie' => env('SESSION_COOKIE', '__Host-SessionID'),
    'path' => '/',
    'domain' => null,
    'secure' => true,
    'http_only' => true,
    'same_site' => 'strict',
    'partitioned' => false,
];
