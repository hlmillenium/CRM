# crm_development_authorize

**Estado:** implementada en la release 0.0.2; no invocada por la entrada pública actual.  
**Archivo:** `home/crm/releases/0.0.2/installer/security.php`.

## Sintaxis

```php
crm_development_authorize(string $root, string $operation, string $password): bool
```

| Parámetro | Tipo | Descripción |
| --- | --- | --- |
| `$root` | string | Ruta privada principal del CRM. |
| `$operation` | string | Nombre de una operación permitida y habilitada. |
| `$password` | string | Clave proporcionada para verificar; máximo 1024 bytes. |

**Devuelve:** `true` si la configuración es válida, la operación está habilitada y la clave coincide; de lo contrario, `false`.

Usa [crm_development_config](crm_development_config.md) y `password_verify`. Lee la configuración; no la modifica. El código indica que la invocación debe producirse después de comprobar HTTPS, CSRF y límite de intentos. La función sola no implementa esos controles ni acredita un flujo completo de recuperación.
