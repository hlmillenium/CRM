# Funciones de instalador2 · paso 2 (verificación)

**Estado:** implementadas localmente en `WWW/instalador2/releases/0.0.2/installer.php`; **no** validadas en hosting/HTTPS real.
**Archivo:** `WWW/instalador2/releases/0.0.2/installer.php`.
**Visibilidad:** funciones globales internas de la release.
**Alcance:** paso 2 — una vez **leído y validado `home_dir.php`**, instalador2 muestra una **pantalla dividida** (mismo esquema de colores/formato que instalador1) con un selector **Fase 1 / Fase 2** y la **lista de verificación** de la fase elegida.

## Presentación y selector

| Función | Contrato / efecto |
| --- | --- |
| `crm_install2_status_class(string $value): string` | Clase CSS semántica: `OK` y `Leído ok` → verde (`result-ok`); `PENDIENTE` → ámbar (`result-pending`); otro → rojo (`result-error`). |
| `crm_install2_status_table(array $statuses, string $columnLabel): string` | Genera la tabla de estado (encabezado `columnLabel` / `Resultado`) con valores escapados. La usa `crm_install2_render_page`. |
| `crm_install2_phase_tabs(string $selected): string` | Selector de dos botones **`Fase 1`** y **`Fase 2`** como enlaces `?fase=1` / `?fase=2` (sin JS, por la CSP). El seleccionado usa `phase-tab-active` (estado "presionado" invertido). Por defecto `Fase 2`. |

## Verificación de Fase 1 (artefactos de instalador1)

| Función | Contrato / efecto |
| --- | --- |
| `crm_install2_php_requirements(): array` | Requisitos PHP (ver lista abajo), igual criterio que instalador1. |
| `crm_install2_directory_status(string $directory): string` | `OK` si el directorio existe, no es enlace simbólico y es escribible; si no, `FALTA`. |
| `crm_install2_fase1_statuses(?array $map, array $homeCheck): array` | Construye la lista de verificación de instalador1 usando `home`/`config_dir` del mapa: requisitos PHP, directorios y archivos. |

**Ítems de Fase 1 (los mismos que la tabla de instalador1):**

- **Requisitos PHP:** PHP ≥ 8.0 · `ZipArchive` · transporte HTTP (cURL o `allow_url_fopen`) · sesiones · `random_bytes()` · JSON · Base64 · `hash_equals()` · HTTPS.
- **Directorios:** `<raíz pública>/.config/` (instalador) · HOME privado · HOME/.config · HOME/.config/install · HOME/descargas.
- **Archivos:** `home_dir.php` · `.env` · `.crypto`.

## Verificación de Fase 2

| Función | Contrato / efecto |
| --- | --- |
| `crm_install2_fase2_statuses(): array` | Lista de Fase 2. **Primer renglón `home_dir` = «Leído ok»** (verde); el resto de módulos (`Base de datos`, `División y sucursal`, `Configuración general`, `Usuarios y permisos`, `Notificaciones y respaldo`, `Verificación final y cierre`) en `PENDIENTE`. |

## Flujo

1. Con la sesión autorizada (paso 1), se lee/valida `home_dir.php`. Si falta o es inválido, no se muestra ninguna lista.
2. Se lee `?fase` (`1` o `2`; por defecto `2`).
3. Se renderiza la **pantalla dividida** con las columnas **invertidas** respecto de instalador1 (`layout-invert`): a la **izquierda** el estado general (acceso, sesión, diagnóstico) y a la **derecha** el selector **Fase 1 / Fase 2** con la **lista de verificación** de la fase elegida. La pantalla de acceso **no** se invierte.

**Acceso a base de datos:** cuando el mapa es válido, la pantalla del paso 2 muestra el botón **«Probar ingreso a MariaDB»** hacia `?paso=base-datos` (ver [funciones de base de datos](instalador2_base_datos.md)). La pestaña activa (`Fase 1`/`Fase 2`) usa fondo celeste `#7dd3fc`; la inactiva conserva el estilo oscuro.

**Límites:** no se ejecutan pruebas funcionales en hosting; el resto del wizard de instalador2 (módulos de Fase 2) sigue pendiente. La versión (`0.0.2`) y `version.json` no se modifican.
