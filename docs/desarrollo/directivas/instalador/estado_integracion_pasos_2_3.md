# Seguimiento de integración de los pasos 2 y 3

**Actualizado: 2026-12-23.** Este documento consolida las decisiones y pendientes del instalador conforme a las directivas vigentes. No acredita que el instalador esté implementado ni probado.

## Referencia vigente

- La distribución usa dos ZIP: el usuario extrae el instalador PHP nativo y este extrae el ZIP de la aplicación.
- El paso 1 registra HOME y las rutas mediante `__DIR__/.config/home_dir.php`, junto al `instalador.php` de instalador1. En una ejecución posterior, HOME se obtiene de ese archivo.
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
| Paso previo: Base de datos y cierre de fase 1 | Pantalla informativa con creación manual de base/usuario/permisos y confirmación obligatoria registrada en `<HOME>/.config/db_reviewed.json` (`CRM_DB_REVIEW_V1`, `0600`). Menú de revisión pantalla por pantalla y botón **Cerrar fase 1 y pasar a fase 2** implementados localmente. | Validar en hosting y completar el wizard de instalador2. |
| Entradas públicas y estructura | Las rutas públicas versionadas y los recursos reorganizados en la rama ya están representados en la estructura actual de `main`. | Verificar las ubicaciones y el comportamiento en el servidor; el contenido de GitHub no prueba su despliegue. |
| Pruebas | Se reportó un diagnóstico AES independiente en el servidor. | El diagnóstico no demuestra integración del instalador, persistencia/recuperación de claves ni arranque Laravel. Las pruebas del instalador siguen pendientes. |

## Contenido histórico no trasladado como directiva

La rama describía `WWW/crm/.config/home_dir` sin extensión, selección de versiones y rutas de releases que preceden a las decisiones vigentes. Esos detalles no se usan como configuración actual. La rama también contenía afirmaciones sobre rutas de ejecución que requieren verificación del código y del servidor; no se convierten aquí en hechos comprobados.

La transición desde ubicaciones anteriores, incluida cualquier configuración existente en `shared/.env`, debe planificarse y verificarse. No mover, sobrescribir ni regenerar archivos o claves automáticamente.

