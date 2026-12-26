# Seguimiento de integración de los pasos 2 y 3

**Actualizado: 2026-12-25.** Este documento consolida las decisiones y pendientes del instalador conforme a las directivas vigentes. No acredita que el instalador esté implementado ni probado en hosting.

## Referencia vigente

- La distribución usa dos ZIP: el usuario extrae el instalador PHP nativo y este extrae el ZIP de la aplicación.
- El paso 1 registra HOME y las rutas mediante `<raíz pública>/.config/home_dir.php` (`__DIR__/.config/home_dir.php` junto al `instalador.php` de instalador1). Formato `CRM_INSTALL_HOME_V2` (implementado localmente en instalador1) con `home`, `config_dir`, `routes.public_root`, `routes.document_root`, `routes.public_url_path` y `routes.installer_directory` confirmados. En una ejecución posterior, HOME se obtiene de ese mapa; instalador2 y Laravel usan las rutas del mapa sin calcularlas por su cuenta. La entrada pública versionada de instalador2 es `<raíz pública>/releases/<versión>/instalador2/installer.php` (deriva la raíz con `dirname(__DIR__, 3)` y valida `routes.public_root`); el despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`. Véase el [contrato de rutas](../../../manual_instalacion.md).
- El paso 2 prepara `.env` conservando la `APP_KEY` existente.
- El paso 3 prepara `.crypto` para claves propias del CRM.
- El paso 4 corresponde a la base de datos. Se preservan esquema y datos; no se autorizan cambios SQL por esta documentación.
- Consultar el [índice vigente del instalador](README.md), [estado de configuración de instalador1](estado_configuracion_instalador1.md), [paso 2](02_env.md), [paso 3](03_crypto.md) y la [estructura de directorios](../../../estructura_directorios_crm.md).

## Estado y pendientes

| Área | Estado documental | Pendiente |
| --- | --- | --- |
| Pantalla de estado y pasos de verificación | Tabla completa `Requisito / Resultado` con `OK`, `FALTA` y `PENDIENTE`, sin controles interactivos, implementada localmente. Exigencia unificada de la clave del Paso 1 con `handoff` vigente implementada localmente. Paso 2 (archivo de verificación mostrado por pantalla) definido. | Implementar el Paso 2 de verificación; véase [estado_configuracion_instalador1.md](estado_configuracion_instalador1.md). |
| Inventario de archivos de configuración | Incluye todos los archivos creados por el instalador; excluye claves de acceso (`confirm_*.key` y archivo del Paso 2). `.env`, `.crypto` y `<HOME>/descargas/` incorporados en la comprobación de estado. | Validar en hosting. |
| Paso 2: `.env` y `APP_KEY` | Ubicación definitiva `<HOME físico del CRM>/.config/.env`. Implementación local en instalador1: pantalla dividida, diseño Fondo C Minimalista, conservación de `APP_KEY`/`DB_PASSWORD`, generación de `APP_KEY` cuando falta, desplegables `APP_ENV`/`APP_DEBUG`/`DB_CONNECTION`/`SESSION_DRIVER`, botón Generar de `APP_KEY`, `APP_KEY` existente mostrada no editable, `APP_URL` dinámica hacia `.../index.php`, `DB_PASSWORD` con repetición, `SESSION_TABLE` fijo no editable y permisos `0600`. | Crear/ajustar la entrada general `WWW/crm/index.php` como redirección al ingreso versionado y ejecutar pruebas funcionales en hosting. |
| Paso 3: `.crypto` | Formato JSON `CRM_CRYPTO_V1` en `<HOME>/.config/.crypto` implementado localmente en instalador1: AES-256-GCM, clave 32 bytes, `key_id` aleatorio de 8 hex, botón **Crear Crypto y Guardar** con guardado directo, estado Ok en verde, preservación de archivo existente y requisitos OpenSSL/AES-256-GCM. | Definir límites, rotación, inventario de datos, custodia, recuperación y respaldo; validar en hosting. |
| Base de datos y cierre de fase 1 | Paso de base de datos y `db_reviewed.json` retirados de instalador1 el 2026-12-24; la ayuda y el flujo se trasladan a instalador2. Menú de revisión y botón **Cerrar fase 1 y pasar a fase 2** (sin `installer1_handoff`), que redirige a la URL versionada `releases/<versión>/instalador2/installer.php` con la versión compilada desde `version.json`. El mapa `CRM_INSTALL_HOME_V2` y la confirmación de raíz pública/URL están implementados localmente en instalador1; instalador2 (`installer.php`, `preflight.php`, `security.php`) está adaptado localmente al mapa `V2` y a la entrada versionada. | Validar en hosting; completar el wizard de instalador2, el bloqueo HTTP y el empaquetado alineado. |
| Entradas públicas y estructura | Las rutas públicas versionadas y los recursos reorganizados en la rama ya están representados en la estructura actual de `main`. El contrato de despliegue exige todos los componentes públicos bajo la misma `<raíz pública>`; la entrada versionada de instalador2 y las entradas públicas de Laravel leen `<raíz pública>/.config/home_dir.php` (Laravel recibe las rutas por constantes). El servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar los archivos internos; las entradas y recursos públicos de CRM bajo `releases/<versión>/` se rigen por su contrato público. | Verificar las ubicaciones y el comportamiento en el servidor; alinear el empaquetado; el contenido de GitHub no prueba su despliegue ni la implementación de las constantes/bloqueo HTTP. |
| Pruebas | Se reportó un diagnóstico AES independiente en el servidor. | El diagnóstico no demuestra integración del instalador, persistencia/recuperación de claves ni arranque Laravel. Las pruebas del instalador siguen pendientes. |

## Contenido histórico no trasladado como directiva

La rama describía `WWW/crm/.config/home_dir` sin extensión, selección de versiones y rutas de releases que preceden a las decisiones vigentes. Esos detalles no se usan como configuración actual. La rama también contenía afirmaciones sobre rutas de ejecución que requieren verificación del código y del servidor; no se convierten aquí en hechos comprobados.

La transición desde ubicaciones anteriores, incluida cualquier configuración existente en `shared/.env`, debe planificarse y verificarse. No mover, sobrescribir ni regenerar archivos o claves automáticamente.

