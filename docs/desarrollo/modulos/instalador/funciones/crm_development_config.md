# crm_development_config

**Estado:** implementada en la release 0.0.2; no invocada por la entrada pública actual.  
**Archivo:** `home/crm/releases/0.0.2/installer/security.php`.

## Sintaxis

```php
crm_development_config(string $root): ?array
```

**Parámetro:** `$root`, ruta privada principal del CRM.  
**Devuelve:** array de configuración o `null` si no pasa las validaciones.

Lee `current/version.json` y `desarrollo.json` privado mediante [crm_development_read](crm_development_read.md). Exige `desarrollo` verdadero, habilitación explícita, hash Argon2id y una lista de operaciones admitidas con valores booleanos. No modifica archivos. No verificar la contraseña ni implementar por sí sola una sesión de recuperación.
