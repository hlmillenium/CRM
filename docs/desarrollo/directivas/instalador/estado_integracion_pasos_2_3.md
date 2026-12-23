# Seguimiento de integración de los pasos 2 y 3

**Actualizado: 2026-12-22.** Este documento consolida las decisiones y pendientes del instalador conforme a las directivas vigentes. No acredita que el instalador esté implementado ni probado.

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
| Pantalla de estado y pasos de verificación | Tabla completa `Requisito / Resultado` con `OK`, `FALTA` y `PENDIENTE`, sin controles interactivos, implementada localmente. Paso 1 (clave de confirmación) y Paso 2 (archivo de verificación mostrado por pantalla) definidos. | Exigir la clave del Paso 1 también con `handoff` vigente e implementar el Paso 2; véase [estado_configuracion_instalador1.md](estado_configuracion_instalador1.md). |
| Inventario de archivos de configuración | Incluye todos los archivos creados por el instalador; excluye claves de acceso (`confirm_*.key` y archivo del Paso 2). | Incorporar `.env`, `.crypto` y descargas cuando se implementen; resolver sus ubicaciones (véase `dev_state/questions/2026-12-22-instalador-configuracion.md`). |
| Paso 2: `.env` y `APP_KEY` | Se debe conservar una clave válida ya existente; ante lectura fallida o ambigüedad, detenerse sin reemplazarla. | Definir la ubicación definitiva y actualizar documentación y comprobaciones; integrar la ruta dinámica con la carga efectiva de Laravel, preservar configuraciones existentes y verificarla sin revelar secretos. |
| Paso 3: `.crypto` | AES-256-GCM acordado para datos propios nuevos: clave de 32 bytes, nonce único de 12 bytes por clave y etiqueta de 16 bytes. | Definir formato, límites, rotación, inventario de datos, custodia y recuperación; después integrar y probar. |
| Entradas públicas y estructura | Las rutas públicas versionadas y los recursos reorganizados en la rama ya están representados en la estructura actual de `main`. | Verificar las ubicaciones y el comportamiento en el servidor; el contenido de GitHub no prueba su despliegue. |
| Pruebas | Se reportó un diagnóstico AES independiente en el servidor. | El diagnóstico no demuestra integración del instalador, persistencia/recuperación de claves ni arranque Laravel. Las pruebas del instalador siguen pendientes. |

## Contenido histórico no trasladado como directiva

La rama describía `WWW/crm/.config/home_dir` sin extensión, selección de versiones y rutas de releases que preceden a las decisiones vigentes. Esos detalles no se usan como configuración actual. La rama también contenía afirmaciones sobre rutas de ejecución que requieren verificación del código y del servidor; no se convierten aquí en hechos comprobados.

La transición desde ubicaciones anteriores, incluida cualquier configuración existente en `shared/.env`, debe planificarse y verificarse. No mover, sobrescribir ni regenerar archivos o claves automáticamente.

