# Funciones de instalador2 · paso 0 y diagnóstico

**Estado:** implementadas localmente en `WWW/instalador2/releases/0.0.2/installer.php`; no validadas en hosting/HTTPS real. La resolución por mapa `CRM_INSTALL_HOME_V2` desde la entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` y el bloqueo HTTP de archivos internos siguen pendientes; las fichas describen el código actual.
**Archivo:** `WWW/instalador2/releases/0.0.2/installer.php`.
**Visibilidad:** funciones globales internas de la release.

## Presentación y utilidades

| Función | Contrato / efecto |
| --- | --- |
| `crm_install2_escape(string $value): string` | Escapa salida HTML con `htmlspecialchars(..., ENT_QUOTES, 'UTF-8')`. |
| `crm_install2_https(): bool` | Comprueba `HTTPS=on` o puerto 443; el acceso exige HTTPS. |
| `crm_install2_css(): string` | Devuelve el CSS embebido de la pantalla. |
| `crm_install2_render_page(int $statusCode, string $heading, string $message, ?string $error, array $warnings, array $statuses, string $contentHtml): void` | Renderiza la página con tabla de estado y avisos escapados; termina la respuesta. |
| `crm_install2_home_base(string $home): string` | Normaliza la raíz privada sin barras finales. |
| `crm_install2_config_path(string $home, string $file): string` | Construye `<home>/.config/<file>`; destino actual de `.env` y `.crypto`. |
| `crm_install2_home_dir_path(): string` | Calcula la ruta de `home_dir.php` como `dirname(__DIR__, 3)/.config/home_dir.php`, coherente con la entrada versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` (desplazamiento fijo de tres niveles). |
| `crm_install2_read_home(): array` | Lee/valida `home_dir.php` sin ejecutarlo; actualmente exige marca `CRM_INSTALL_HOME_V1` y `home` absoluto existente. Debe validar `CRM_INSTALL_HOME_V2`, `routes.public_root` coincidente y los campos del mapa. |
| `crm_install2_unique_names(array $names): array` | Deduplica nombres de archivos para avisos. |
| `crm_install2_key_warning(string $name): string` | Genera aviso seguro con nombre/ruta lógica de clave no eliminada. |

## Artefactos de fase 1

| Función | Contrato / efecto |
| --- | --- |
| `crm_install2_app_key_valid(string $key): bool` | Valida `APP_KEY` base64 de 32 bytes o 32 bytes válidos. |
| `crm_install2_parse_env(string $contents): array` | Parsea `.env` preservando ocurrencias para detectar duplicados; no modifica el archivo. |
| `crm_install2_config_directory_safe(string $home): bool` | Rechaza `.config` si es enlace simbólico o no es directorio. |
| `crm_install2_check_env(string $home): string` | Devuelve `OK`, `FALTA` o `NO VÁLIDO`; exige `APP_KEY` única y válida. |
| `crm_install2_crypto_key_valid(string $key): bool` | Valida clave `base64:` decodificable de 32 bytes. |
| `crm_install2_crypto_data_valid(array $data): bool` | Valida JSON `CRM_CRYPTO_V1`, `aes-256-gcm`, `active_key_id` de 8 hex y clave activa de 32 bytes. |
| `crm_install2_check_crypto(string $home): string` | Devuelve `OK`, `FALTA` o `NO VÁLIDO` para `.crypto`. |

## Clave privada, sesión y bloqueo

| Función | Contrato / efecto |
| --- | --- |
| `crm_install2_key_directory(string $home): array` | Valida `<home>/.config/install` real, escribible, sin enlace simbólico y fuera de DocumentRoot. |
| `crm_install2_throttle_default(): array` | Datos iniciales `CRM_INSTALL2_THROTTLE_V1` (`failed_attempts`, `failed_at`, `blocked_until`). |
| `crm_install2_throttle_path(string $directory): string` | Devuelve `<directory>/installer2_throttle.json`. |
| `crm_install2_throttle_read(string $directory): array` | Lee y valida el control privado; elimina el bloqueo vencido (30 min). |
| `crm_install2_throttle_write(string $directory, array $data): bool` | Escribe atómicamente con archivo temporal + `rename`, permisos `0600`. |
| `crm_install2_throttle_record_failure(string $directory): array` | Incrementa intentos; al tercero fija `blocked_until` a 30 minutos. |
| `crm_install2_throttle_clear(string $directory): void` | Elimina el control o lo reinicia tras validación correcta. |
| `crm_install2_valid_key_name(string $name): bool` | Valida nombre `installer2_YYYYMMDD_HHMMSS_<8hex>.key`. |
| `crm_install2_cleanup_keys(string $directory): array` | Intenta eliminar claves `installer2_*.key` previas; devuelve las que no pudo borrar. |
| `crm_install2_issue_key(string $directory): ?array` | Crea clave hexadecimal de 64 caracteres en archivo exclusivo `0600`; devuelve nombre/ruta o `null`. |
| `crm_install2_challenge_valid(string $directory, $challenge): bool` | Valida desafío en sesión, vigencia de 15 minutos y existencia regular de la clave. |
| `crm_install2_render_auth_page(int $statusCode, array $statuses, string $message, ?string $error, array $warningNames, string $contentHtml): void` | Renderiza pantalla de autorización con avisos de borrado manual. |

## Flujo de autorización

1. Exige HTTPS y sesión propia `__Host-Installer2SessionID` con `Secure`, `HttpOnly`, `SameSite=Strict`, `Path=/`.
2. Valida artefactos de fase 1; si faltan o son inválidos no emite clave.
3. Lee o crea desafío de 15 minutos; si venció o falta, limpia claves previas y emite una nueva.
4. En POST con CSRF válido compara la clave en tiempo constante; cada fallo registra el bloqueo persistente. Al tercer fallo invalida la clave y bloquea 30 minutos.
5. Al validar correctamente intenta eliminar la clave, regenera la sesión y autoriza 15 minutos de inactividad; los avisos de borrado fallido se muestran sin abortar.

**Límites:** el paso 0 no conecta a MariaDB ni inicia Laravel. La adaptación al mapa `V2`, la validación de `routes.public_root` y el bloqueo HTTP de archivos internos están pendientes; la sesión autorizada aún ejecuta el diagnóstico preliminar con búsqueda de `$root` por candidatos.
