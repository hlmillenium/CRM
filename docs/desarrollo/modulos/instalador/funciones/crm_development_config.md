# crm_development_config

**Estado:** implementada en la release 0.0.2; no invocada por la entrada pública actual. Migrada localmente para recibir el mapa `CRM_INSTALL_HOME_V2` validado en lugar de inferir `current/version.json`.
**Archivo:** `WWW/instalador2/releases/0.0.2/security.php`.

## Sintaxis

```php
crm_development_config(array $map): ?array
```

**Parámetro:** `$map`, mapa `CRM_INSTALL_HOME_V2` con `home`, `active_release` y `releases`.  
**Devuelve:** array de configuración o `null` si no pasa las validaciones.

Resuelve mediante `crm_development_map_paths(array $map): ?array` solo dos rutas: `<home>/desarrollo.json` y `<releases[active_release].private>/version.json`; exige `home` absoluto, `active_release` con formato de versión y ruta privada absoluta en `releases`. Lee el `version.json` de la release activa y exige que su campo `version` coincida con `active_release` y que `desarrollo` sea `true`. Luego lee `<home>/desarrollo.json` privado mediante [crm_development_read](crm_development_read.md) y exige habilitación explícita, hash Argon2id y una lista de operaciones admitidas con valores booleanos. No modifica archivos. No verifica la contraseña ni implementa por sí sola una sesión de recuperación.
