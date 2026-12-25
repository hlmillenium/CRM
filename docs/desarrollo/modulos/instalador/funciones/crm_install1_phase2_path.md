# crm_install1_phase2_path

**Estado:** retirada. Código eliminado de `WWW/instalador1/instalador.php` el 2026-12-23 por no ser invocada. Sustituida por `crm_install1_phase2_url()`, que construye la URL versionada desde `routes.public_url_path` y `CRM_INSTALL1_VERSION`.
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_phase2_path(string $scriptPath): ?string
```

Deriva la ruta pública de instalador2 desde la ruta efectiva de instalador1 y conserva el subdirectorio público activo. Por ejemplo, `/crm/instalador.php` da `/crm/instalador2/`; una entrada servida bajo `/sitio/instalador1/instalador.php` da `/sitio/instalador2/`. No compara contra una ruta pública fija ni cambia `__DIR__`. Devuelve `null` si el dato no contiene una ruta absoluta utilizable. No usa el host ni parámetros de query.
