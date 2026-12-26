# crm_development_authorize

**Estado:** implementada en la release 0.0.2; no invocada por la entrada pública actual. Migrada localmente para recibir el mapa `CRM_INSTALL_HOME_V2` validado.
**Archivo:** `WWW/instalador2/releases/0.0.2/security.php`.

## Sintaxis

```php
crm_development_authorize(array $map, string $operation, string $password): bool
```

| Parámetro | Tipo | Descripción |
| --- | --- | --- |
| `$map` | array | Mapa `CRM_INSTALL_HOME_V2` validado por el lector de instalador2. |
| `$operation` | string | Nombre de una operación permitida y habilitada. |
| `$password` | string | Clave proporcionada para verificar; máximo 1024 bytes. |

**Devuelve:** `true` si la configuración es válida, la operación está habilitada y la clave coincide; de lo contrario, `false`.

Usa [crm_development_config](crm_development_config.md) y `password_verify`. Lee la configuración; no la modifica. El código indica que la invocación debe producirse después de comprobar HTTPS, CSRF y límite de intentos. La función sola no implementa esos controles ni acredita un flujo completo de recuperación.
