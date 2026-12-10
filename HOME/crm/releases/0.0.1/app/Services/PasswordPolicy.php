<?php

namespace App\Services;

final class PasswordPolicy
{
    private const COMMON_PASSWORDS = [
        '123456789012',
        'admin123456',
        'password123',
        'qwerty123456',
        'welcome1234',
    ];

    public function accepts(string $password, string ...$identifiers): bool
    {
        $length = mb_strlen($password);
        if ($length < 12 || $length > 128
            || trim($password) !== $password
            || !preg_match('/[A-Z]/', $password)
            || !preg_match('/[a-z]/', $password)
            || !preg_match('/[0-9]/', $password)
            || !preg_match('/[^A-Za-z0-9]/', $password)
            || $this->isCommon($password)) {
            return false;
        }

        foreach ($identifiers as $identifier) {
            $identifier = trim($identifier);
            if ($identifier !== '' && stripos($password, $identifier) !== false) {
                return false;
            }
        }

        return true;
    }

    private function isCommon(string $password): bool
    {
        $normalized = mb_strtolower($password);
        foreach (self::COMMON_PASSWORDS as $commonPassword) {
            if ($normalized === $commonPassword || str_contains($normalized, $commonPassword)) {
                return true;
            }
        }

        return false;
    }
}
