# crm_install1_detect_routes

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_detect_routes(): array
```

Deriva la raíz pública física con `realpath(__DIR__)` (el archivo único `instalador.php` reside directamente en `<raíz pública>`) y la contrasta con `realpath($_SERVER['DOCUMENT_ROOT'])`. Calcula `public_url_path` como sufijo relativo normalizado con barra inicial y final (`/crm/`, `/sistema/crm/` o `/`). No usa `REQUEST_URI` ni `SCRIPT_NAME` para deducir rutas físicas ni el camino público. Devuelve un array con `ok`, `error`, `public_root`, `document_root`, `public_url_path`, `public_url` (con `https://` y `HTTP_HOST` validado, o `null`), `installer_directory`. Si falta `DOCUMENT_ROOT` o la raíz no está contenida en él, devuelve `ok = false` con un error seguro y no inventa una ruta.
