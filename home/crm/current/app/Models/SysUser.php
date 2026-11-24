<?php

namespace App\Models;

use Illuminate\Contracts\Auth\Authenticatable as AuthenticatableContract;
use Illuminate\Auth\Authenticatable;

final class SysUser implements AuthenticatableContract
{
    use Authenticatable;

    public function __construct(private array $attributes = [])
    {
    }

    public function getAttribute(string $key): mixed
    {
        return $this->attributes[$key] ?? null;
    }

    public function getKey(): mixed
    {
        return $this->getAttribute('USERS_ID');
    }

    public function getAuthIdentifierName(): string
    {
        return 'USERS_ID';
    }

    public function getAuthIdentifier(): mixed
    {
        return $this->getKey();
    }

    public function getAuthPassword(): string
    {
        return (string) $this->getAttribute('USER_PASS');
    }

    public function getRememberToken(): ?string
    {
        return null;
    }

    public function setRememberToken($value): void
    {
        // CRM no utiliza autenticación persistente mediante cookie.
    }

    public function getRememberTokenName(): string
    {
        return '';
    }

    public function toArray(): array
    {
        return $this->attributes;
    }
}
