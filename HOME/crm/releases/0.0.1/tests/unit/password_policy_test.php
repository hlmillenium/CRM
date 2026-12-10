<?php

namespace Tests\Unit;

use App\Services\PasswordPolicy;
use PHPUnit\Framework\TestCase;

final class password_policy_test extends TestCase
{
    public function test_accepts_strong_password_with_128_multibyte_characters(): void
    {
        $password = 'Aá1!' . str_repeat('b', 124);

        self::assertTrue((new PasswordPolicy())->accepts($password, 'operador1', 'Usuario de prueba'));
        self::assertSame(PASSWORD_ARGON2ID, password_get_info(password_hash($password, PASSWORD_ARGON2ID))['algoName']);
    }

    public function test_rejects_common_passwords_and_identifying_details(): void
    {
        $policy = new PasswordPolicy();

        self::assertFalse($policy->accepts('Welcome1234!X'));
        self::assertFalse($policy->accepts('Operador1!ABC9', 'operador1'));
        self::assertFalse($policy->accepts(' SecurePass123! '));
    }

    public function test_enforces_password_length_and_all_required_character_classes(): void
    {
        $policy = new PasswordPolicy();

        self::assertFalse($policy->accepts('Short1!'));
        self::assertFalse($policy->accepts(str_repeat('A', 129) . 'a1!'));
        self::assertFalse($policy->accepts('lowercase123!'));
        self::assertFalse($policy->accepts('UPPERCASE123!'));
        self::assertTrue($policy->accepts('Valid-Password-123'));
    }

    public function test_accepts_legacy_password_hashes_through_password_verify(): void
    {
        $legacyHash = password_hash('Valid-Password-123', PASSWORD_DEFAULT);

        self::assertTrue(password_verify('Valid-Password-123', $legacyHash));
    }
}
