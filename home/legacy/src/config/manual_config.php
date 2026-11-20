<?php

define('PUBLIC_IP_TXT', '190, 104, 215, 36');

/**
 * retorna muy hablador.
 * 
 */
if (!function_exists('sys_debug')) {
    function sys_debug(): int
    {
        return 10;
    }
}
?>