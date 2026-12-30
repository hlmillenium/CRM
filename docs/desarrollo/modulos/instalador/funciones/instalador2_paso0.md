# Funciones de instalador2 · paso 0 y diagnóstico

**Estado:** implementadas localmente en `WWW/instalador2/releases/0.0.2/installer.php`; adaptadas al mapa `CRM_INSTALL_HOME_V2` y a la entrada versionada `<raíz pública>/releases/<versión>/instalador2/installer.php`, sin validación en hosting/HTTPS real. El bloqueo HTTP de archivos internos, el wizard y la alineación del empaquetado siguen pendientes; las fichas describen el código actual.
**Archivo:** `WWW/instalador2/releases/0.0.2/installer.php`.
**Visibilidad:** funciones globales internas de la release.

## Presentación y utilidades

| Función | Contrato / efecto |
| --- | --- |
| `crm_install2_escape(string $value): string` | Escapa salida HTML con `htmlspecialchars(..., ENT_QUOTES, 'UTF-8')`. |
| `crm_install2_https(): bool` | Comprueba `HTTPS=on` o puerto 443; el acceso exige HTTPS. |
| `crm_install2_css(): string` | Devuelve el CSS embebido de la pantalla. |
| `crm_install2_render_page(int $statusCode, string $heading, string $message, ?string $error, array $warnings, array $statuses, string $contentHtml): void` | Renderiza la página con tabla de estado y avisos escapados; termina la respuesta. |
| `crm_install2_unique_names(array $names): array` | Deduplica nombres de archivos para avisos. |
| `crm_install2_key_warning(string $name): string` | Genera aviso seguro con nombre/ruta lógica de clave no eliminada. |

## Mapa de instalación y resolución de rutas

| Función | Contrato / efecto |
| --- | --- |
| `crm_install2_absolute_path($value): bool` | Acepta solo cadenas no vacías con barra inicial `/` y sin byte nulo. |
| `crm_install2_release_version_valid($value): bool` | Acepta versiones `MAJOR.MINOR.PATCH` numéricas. |
| `crm_install2_public_root(): ?string` | Deriva `<raíz pública>` con desplazamiento fijo de tres niveles desde `__DIR__` (`dirname(__DIR__, 3)`) y `realpath`; devuelve `null` si no existe. No busca ancestros ni usa `REQUEST_URI`/`SCRIPT_NAME`. |
| `crm_install2_home_dir_path(): string` | Construye `<raíz pública>/.config/home_dir.php` a partir de la raíz derivada. |
| `crm_install2_install_path_check(): array` | Valida que `__DIR__` respete `<raíz pública>/releases/<versión>/instalador2` (último directorio `instalador2`, padre con versión `MAJOR.MINOR.PATCH`, abuelo `releases` y bisabuelo existente). Devuelve `ok`, `status` (`OK` o `FUERA DE LUGAR`), `current`, `expected` y `detail`. Si detecta el layout `<raíz pública>/releases/<versión>` sin `instalador2`, sugiere el destino exacto y explica en qué ruta se busca hoy `home_dir.php` y en cuál se buscará tras mover. No emite clave ni permite continuar si falla. |
| `crm_install2_install_path_html(array $check): string` | Genera el detalle HTML escapado con ruta actual, ruta esperada y explicación para mostrar en la pantalla de acceso y en la sesión autorizada cuando la ruta no es válida. |
| `crm_install2_config_path(string $configDir, string $file): string` | Construye `<config_dir>/<file>` usando `config_dir` del mapa. |
| `crm_install2_read_home(): array` | Devuelve `status` (`FALTA`, `NO VÁLIDO`, `OK`), `home`, `map` y `complete`. Para leer define `CRM_INSTALL_MAP` y usa `require` (nunca `require_once`), exige archivo regular legible sin enlace en archivo ni `.config/`, tamaño máximo 8192 y permisos `0600`, formato `CRM_INSTALL_HOME_V2`, `home` absoluto existente, `config_dir = <home>/.config`, `routes` absolutas con `public_url_path` terminada en `/`, `routes.installer_directory = routes.public_root` y `routes.public_root` igual a la raíz derivada. Si existen `storage_dir`, `releases` o `active_release` exige los tres completos y coherentes (`complete = true`); un V1, incompleto o no coincidente devuelve `NO VÁLIDO` sin completarlo ni modificarlo. |
| `crm_install2_completed_fields_valid(array $settings): bool` | Valida estructuralmente `storage_dir` absoluto, `releases` no vacío con claves de versión y rutas `private`/`public` absolutas, y `active_release` presente en `releases`. |
| `crm_install2_complete_map(string $storageDir, array $releases, string $activeRelease): array` | Completa `storage_dir`, `releases` y `active_release` en el mapa existente conservando los campos base (`home`, `config_dir`, `routes`, `remote_ip`, `created_at`). Exige mapa V2 válido aún incompleto (no sobrescribe uno ya completo), `storage_dir` real fuera de la raíz pública y del DocumentRoot, releases privadas dentro de `home`, públicas coincidentes con `<raíz pública>/releases/<versión>` y release activa existente en `releases`. Escribe archivo temporal con guard `CRM_INSTALL_MAP`, permisos `0600`, reemplazo atómico por `rename`, invalida OPcache y relee para verificar; devuelve `ok`, `error` y `map`. No se invoca todavía desde el flujo HTTP. |
| `crm_install2_config_directory_safe(string $configDir): bool` | Rechaza `config_dir` no absoluto o enlace simbólico; si existe debe ser directorio. |
| `crm_install2_app_key_valid(string $key): bool` | Valida `APP_KEY` base64 de 32 bytes o 32 bytes válidos. |
| `crm_install2_parse_env(string $contents): array` | Parsea `.env` preservando ocurrencias para detectar duplicados; no modifica el archivo. |
| `crm_install2_check_env(string $configDir): string` | Devuelve `OK`, `FALTA` o `NO VÁLIDO` leyendo `<config_dir>/.env`; exige `APP_KEY` única y válida. |
| `crm_install2_crypto_key_valid(string $key): bool` | Valida clave `base64:` decodificable de 32 bytes. |
| `crm_install2_crypto_data_valid(array $data): bool` | Valida JSON `CRM_CRYPTO_V1`, `AES-256-GCM`, `active_key_id` de 8 hex y clave activa de 32 bytes. |
| `crm_install2_check_crypto(string $configDir): string` | Devuelve `OK`, `FALTA` o `NO VÁLIDO` leyendo `<config_dir>/.crypto`. |

## Clave privada, sesión y bloqueo

| Función | Contrato / efecto |
| --- | --- |
| `crm_install2_key_directory(array $map): array` | Valida `<config_dir>/install` real y escribible, sin enlace simbólico, fuera de `routes.public_root` y de `routes.document_root` del mapa. |
| `crm_install2_throttle_default(): array` | Datos iniciales `CRM_INSTALL2_THROTTLE_V1` (`failed_attempts`, `failed_at`, `blocked_until`). |
| `crm_install2_throttle_path(string $directory): string` | Devuelve `<directory>/installer2_throttle.json`. |
| `crm_install2_throttle_read(string $directory): array` | Lee y valida el control privado; elimina el bloqueo vencido (30 min). |
| `crm_install2_throttle_write(string $directory, array $data): bool` | Escribe atómicamente con archivo temporal + `rename`, permisos `0600`. |
| `crm_install2_throttle_record_failure(string $directory): array` | Incrementa intentos; al tercero fija `blocked_until` a 30 minutos y bloquea. |
| `crm_install2_throttle_clear(string $directory): void` | Elimina el control o lo reinicia tras validación correcta. |
| `crm_install2_valid_key_name(string $name): bool` | Valida nombre `installer2_YYYYMMDD_HHMMSS_<8hex>.key`. |
| `crm_install2_cleanup_keys(string $directory): array` | Intenta eliminar claves `installer2_*.key` previas; devuelve las que no pudo borrar. |
| `crm_install2_issue_key(string $directory): ?array` | Crea clave hexadecimal de 64 caracteres en archivo exclusivo `0600`; devuelve nombre/ruta o `null`. |
| `crm_install2_challenge_valid(string $directory, $challenge): bool` | Valida desafío en sesión, vigencia de 15 minutos y existencia regular de la clave. |
| `crm_install2_render_auth_page(int $statusCode, array $statuses, string $message, ?string $error, array $warningNames, string $contentHtml): void` | Renderiza pantalla de autorización con avisos de borrado manual. |

## Flujo de autorización

1. Exige HTTPS y sesión propia `__Host-Installer2SessionID` con `Secure`, `HttpOnly`, `SameSite=Strict`, `Path=/`.
2. Valida primero su propia ruta física (`crm_install2_install_path_check`): debe ser `<raíz pública>/releases/<versión>/instalador2`. Si es `FUERA DE LUGAR`, la tabla de estado lo muestra, indica ruta actual, ruta esperada y destino sugerido, y responde 403 sin emitir clave; la misma comprobación bloquea la sesión autorizada con 503.
3. Deriva la raíz pública y lee `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`); valida artefactos de fase 1 usando `config_dir` del mapa; si faltan o son inválidos no emite clave.
4. Lee o crea desafío de 15 minutos; si venció o falta, limpia claves previas y emite una nueva.
5. En POST con CSRF válido compara la clave en tiempo constante; cada fallo registra el bloqueo persistente. Al tercer fallo invalida la clave y bloquea 30 minutos.
6. Al validar correctamente intenta eliminar la clave, regenera la sesión y autoriza 15 minutos de inactividad; los avisos de borrado fallido se muestran sin abortar.
7. La sesión autorizada ejecuta `preflight.php` (`crm_preflight($map)`) con las rutas del mapa, sin búsqueda de `$root` por candidatos.

**Límites:** el paso 0 no conecta a MariaDB ni inicia Laravel. La lectura/validación del mapa `V2`, el completado atómico y la migración de `preflight.php`/`security.php` están implementados localmente; el bloqueo HTTP de archivos internos, el empaquetado alineado, el wizard y la verificación en hosting siguen pendientes. `crm_install2_complete_map` no se invoca aún desde la pantalla HTTP.
