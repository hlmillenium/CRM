# crm_preflight

**Estado:** implementada; diagnóstico parcial de la release 0.0.2. Aún usa rutas inferidas (`current`, `.config/.env` y `shared/storage` bajo `$root`); debe migrar al mapa `CRM_INSTALL_HOME_V2` (`config_dir`, `storage_dir`, `releases`) y a la entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` cuando se implemente el contrato de rutas.
**Archivo:** `WWW/instalador2/releases/0.0.2/preflight.php`.

## Sintaxis

```php
crm_preflight(string $root): array
```

| Parámetro | Tipo | Descripción |
| --- | --- | --- |
| `$root` | string | Raíz privada de trabajo (la búsqueda actual asume `home/crm`; el contrato objetivo la obtiene del mapa). |

**Devuelve:** array asociativo con el nombre de cada comprobación y un booleano.

Comprueba PHP 8.4 para CRM; PDO MySQL, OpenSSL, mbstring y JSON; release activa, autoload de Composer, bootstrap de Laravel, lectura de `<HOME físico del CRM>/.config/.env`, almacenamiento y caché escribibles, y estructura de `version.json`. Lee como máximo 8192 bytes de los metadatos. No lee ni muestra el contenido de `.env`. Es una comprobación de lectura de estado: no crea archivos, no conecta a MariaDB ni inicia Laravel. El resultado no acredita una instalación completa.

**Uso:** llamada por la entrada pública, que muestra solo un resultado general. Véase el [proceso](../procesos/diagnostico_preliminar.md).
