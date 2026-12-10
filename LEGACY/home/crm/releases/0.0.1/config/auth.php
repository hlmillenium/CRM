<?php

return [
    'defaults' => [
        'guard' => 'web',
        'passwords' => 'users',
    ],
    'guards' => [
        'web' => [
            'driver' => 'session',
            'provider' => 'sys_users',
        ],
    ],
    'providers' => [
        'sys_users' => [
            'driver' => 'sys_users',
        ],
    ],
    'passwords' => [
        'users' => [
            'provider' => 'sys_users',
            'table' => 'SYS_PASSWORD_RESET_TOKENS',
            'expire' => 60,
            'throttle' => 60,
        ],
    ],
    'password_timeout' => 10800,
];
