# crm_preflight

**Estado:** implementada; diagnóstico parcial de la release 0.0.2 migrado localmente al mapa `CRM_INSTALL_HOME_V2`. No valida una instalación completa ni se probó en hosting. Las rutas se obtienen del mapa (`config_dir`, `storage_dir`, `releases`, `active_release`); no se infiere `current/`, `shared/storage` ni `.config/.env` bajo `$root`.
**Archivo:** `WWW/instalador2/releases/0.0.2/preflight.php`.

## Sintaxis

```php
crm_preflight(array $map): array
```

| Parámetro | Tipo | Descripción |
| --- | --- | --- |
| `$map` | array | Mapa `CRM_INSTALL_HOME_V2` validado por el lector de instalador2. |

**Devuelve:** array asociativo con el nombre de cada comprobación y un booleano.

Comprueba PHP 8.4 para CRM; PDO MySQL, OpenSSL, mbstring y JSON; mapa completo (`config_dir`, `storage_dir`, `active_release` y ruta privada de esa release en `releases`); release activa existente; autoload de Composer; `bootstrap/app.php`; lectura de `<config_dir>/.env`; `storage_dir` con `framework/views`, `framework/sessions`, `framework/cache` y `logs` existentes y escribibles; `bootstrap/cache` escribible; y metadatos de versión de la release activa (`version.json` con versión igual a `active_release` y booleano `desarrollo`). Lee como máximo 8192 bytes de los metadatos y no modifica archivos, conexiones ni configuraciones. Un acceso HTTP directo al archivo responde 404.
