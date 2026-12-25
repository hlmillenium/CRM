# Configuración privada · referencia anterior

La ubicación vigente es `<HOME físico del CRM>/.config/`, registrada como `config_dir` en el mapa `<raíz pública>/.config/home_dir.php`. Allí se preparan `.env` y `.crypto`. `home` del mapa es la raíz privada; `config_dir` es `<home>/.config`. No asumir que `HOME` o `WWW` son nombres literales de directorios en hosting.

## Mapa de instalación y resolución de rutas — 2026-12-24

- `<raíz pública>/.config/home_dir.php` es el mapa único de la instalación. Formato objetivo `CRM_INSTALL_HOME_V2`; archivo regular, sin enlace simbólico, `0600`, respuesta 404 a acceso directo y `.config/` denegado por el servidor web. No contiene secretos.
- Campos base: `format`, `home` (raíz privada), `config_dir` (`<home>/.config`), `storage_dir`, `routes.document_root`, `routes.public_root`, `routes.public_url_path`, `routes.installer_directory`, `remote_ip`, `created_at`. Instalador2 completa `releases` y `active_release` de forma atómica. Véase el [contrato completo en el manual](../../../manual_instalacion.md).
- **Instalador2:** lee el mapa desde `<raíz pública>/instalador2/index.php` con `dirname(__DIR__)`, valida que `routes.public_root` coincida con su raíz y pasa el mapa a la release; no busca `home_dir.php` en ancestros.
- **Laravel:** la entrada pública lee el mapa desde una ruta relativa fija a su ubicación, valida `routes.public_root`, resuelve la release y define constantes antes de cargar `vendor/autoload.php` y `bootstrap/app.php`:
  - `CRM_PRIVATE_ROOT` = `home`
  - `CRM_CONFIG_DIR` = `config_dir`
  - `CRM_STORAGE_DIR` = `storage_dir`
  - `CRM_PUBLIC_ROOT` = directorio público efectivo de la release
  - `CRM_PUBLIC_URL_PATH` = `routes.public_url_path`
- `bootstrap/app.php` aplica `useEnvironmentPath(CRM_CONFIG_DIR)`, `loadEnvironmentFrom('.env')`, `useStoragePath(CRM_STORAGE_DIR)` y `usePublicPath(CRM_PUBLIC_ROOT)`. No usa `dirname`/`basename` para adivinar el layout ni constantes como `public_html/crm` o `shared/storage`. Los archivos `config/*.php` de Laravel permanecen en la release.
- `artisan` y demás puntos de entrada cargan el mismo mapa mediante el layout privado fijo o una ruta privada generada; si falta o no coincide, fallan de forma controlada.
- Si existe `bootstrap/cache/config.php`, Laravel no relee `.env`; después de cambiar `.env`, rutas o storage hay que limpiar y regenerar la caché. `storage_dir` debe contener `framework/views`, `framework/sessions`, `framework/cache` y `logs` escribibles. El public path debe corresponder al directorio de la release con los assets compilados.
- Un `home_dir.php` de formato anterior o con campos obligatorios ausentes se considera incompleto: no se completa por inferencia ni se sobrescribe automáticamente.

Consultar el [paso 2: .env](02_env.md) y el [paso 3: .crypto](03_crypto.md). Esta página no representa un paso adicional.

[Volver al índice](README.md)
