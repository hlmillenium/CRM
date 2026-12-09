---
name: crm-tests-etapa
description: Crear y ejecutar la batería de pruebas PHP/Laravel para una etapa aprobada de CRM, excluyendo pruebas de rendimiento, carga, consultas excesivas y consumo de memoria.
---

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


# Tests de etapa de CRM

> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


Usar esta skill cuando el usuario solicite la batería de pruebas de una etapa o fase aprobada de CRM.

## Alcance

Generar una batería proporcional a la etapa indicada, cubriendo solo los módulos aprobados y sin modificar archivos protegidos.

Incluir estas categorías cuando sean aplicables:

- pruebas unitarias de clases, servicios, validadores y reglas de negocio;
- pruebas de integración entre servicios, modelos, repositorios y base MySQL/MariaDB;
- autenticación: login, logout, cambio obligatorio de contraseña, `SESSION_VERSION`, cambio de IP y bloqueo;
- CRM Servicio: comprobar Argon2id para hashes nuevos y `password_verify()` para hashes existentes; códigos aprobados `00001` (credenciales inválidas) y `0002` (sin sucursales);
- Reautenticación por cambio de IP: verificar pausa solo para `GLOBAL_ADMIN` y `BRANCH_ADMIN`, tarea de seguridad encolada y email PENDING para cada `GLOBAL_ADMIN` habilitado con email válido; no equiparar cola pendiente con entrega SMTP;
- Recuperación sin sucursales: permitirla solo a `GLOBAL_ADMIN` con alcance global, manteniendo el flujo de `BACKUP_OPERATOR` independiente;
- autorización/RBAC: `SYS_USERS.ROLE`, grupos, permisos `ALLOW`/`DENY`, alcance global y por sucursal;
- sesiones: cookies seguras, expiración, sesión simultánea, sucursal seleccionada y vista consolidada;
- componentes Livewire: acciones, validaciones, eventos, estado y redirecciones;
- HTTP/funcionales: rutas, middleware, formularios, CSRF, respuestas y acceso no autorizado;
- base de datos: integridad referencial, huérfanos, transacciones, rollback y restricciones;
- concurrencia: bloqueos pesimistas, `SYS__LOCK`, movimientos de stock y request IDs duplicados;
- seguridad: XSS, SQL injection, CSRF, control de acceso, exposición de secretos y carga de archivos;
- auditoría y errores: `SYS_AUDIT_LOGS`, `SYS_ERRORLOG`, códigos seguros y rollback con conexión independiente;
- instalación: dependencias, configuración, sucursal principal, cifrado, SMTP, backups y bloqueo del instalador;
- regresión de funcionalidades existentes;
- sintaxis y calidad estática mediante `php -l`, PHPStan/Psalm, PHP-CS-Fixer u otra herramienta disponible;
- pruebas de navegador/E2E con Laravel Dusk, Playwright u otra herramienta disponible.

No incluir pruebas de rendimiento, tiempos de respuesta, carga, consultas excesivas, profiling ni consumo de memoria, salvo que el usuario las solicite expresamente en una petición posterior.

## Reglas CRM obligatorias

- Limitar cada batería a los módulos aprobados para la tarea; la arquitectura objetivo abarca Ventas, Service, Administración Central y servicios compartidos.
- Usar las tablas existentes `SYS_*`, `GLO_*` y `SERVICE_*`; no crear tablas paralelas de usuarios, roles o sucursales.
- Resolver permisos exclusivamente mediante `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`. Lo no declarado queda denegado y `DENY` prevalece sobre `ALLOW`.
- Validar sucursales contra `GLO_BRANCHES`; `BRANCH_ID = 0` solo puede existir en sesión para la vista consolidada y nunca persistirse en una FK de sucursal.
- Usar una copia de desarrollo de MySQL/MariaDB para integración. No ejecutar pruebas destructivas sobre la base real.
- No modificar `database/computacioncom_crm.sql`, `home/crm/legacy/src/config/manual_config.php` ni `home/crm/legacy/src/config/credenciales_mysql.php`.
- No ejecutar migraciones, `DROP`, `TRUNCATE`, `migrate:fresh` ni reemplazos masivos sobre una base real.
- Excluir `temp/` y cualquier archivo `*.md.bak` del contexto ordinario.
- No incluir contraseñas, claves AES, IV, tokens, credenciales SMTP, trazas SQL ni secretos en assertions, fixtures, logs o salida de pruebas.
- Los tests deben verificar que las operaciones sensibles registren auditoría y que los errores expongan solo códigos o mensajes seguros.

## Flujo de trabajo

1. Identificar la etapa, módulos, rutas, servicios, tablas y criterios de aceptación involucrados.
2. Inspeccionar las pruebas existentes para evitar duplicados y conservar convenciones del proyecto.
3. Diseñar una matriz breve que relacione cada requisito con su prueba y categoría.
4. Crear los tests en la estructura vigente, normalmente bajo `home/crm/releases/<versión>/tests/unit/`, `feature/`, `integration/`, `livewire/` o `security/`; la ubicación E2E se documentará cuando se seleccione la herramienta.
5. Preparar factories, datos mínimos o mocks sin usar secretos ni tocar la base protegida.
6. Ejecutar primero validaciones de sintaxis y pruebas focalizadas; después ejecutar la suite pertinente.
7. Informar archivos creados, comandos ejecutados, resultados, fallos y dependencias bloqueantes.

## Criterios de implementación

- Preferir tests deterministas, aislados y repetibles.
- Probar tanto el camino exitoso como validaciones, denegaciones, rollback y estados límite.
- Para transacciones, comprobar que ninguna escritura parcial sobreviva a un fallo.
- Para concurrencia, comprobar bloqueo, idempotencia y correlación mediante request ID.
- Para Livewire y HTTP, comprobar autorización en servidor; no confiar únicamente en visibilidad de botones.
- Para seguridad, usar assertions sobre ausencia de secretos y mensajes seguros, sin imprimir valores sensibles.
- Para E2E, cubrir solo flujos funcionales relevantes y mantener las credenciales de prueba fuera del código.
- Si una prueba requiere una decisión SQL pendiente, documentarla en `dev_state/questions/` en lugar de modificar el dump o aplicar SQL no autorizado.

## Entrega esperada

La respuesta debe incluir:

- resumen de la cobertura creada;
- matriz o listado de categorías cubiertas;
- archivos de tests y fixtures agregados;
- comandos de validación ejecutados;
- resultado de cada grupo de pruebas;
- fallos, limitaciones y pruebas que requieren una base de desarrollo o navegador;
- confirmación explícita de que no se incluyeron pruebas de rendimiento.

## Informes obligatorios de la batería Laravel

Cuando la aplicación disponga de PHPUnit 12 y `artisan test`, generar además:

- `storage/testing/results/junit.xml` para integración con herramientas;
- `storage/testing/results/testdox.html` para lectura humana en navegador;
- `storage/testing/results/testdox.txt` para revisión rápida en consola.

Para la integración de CRM Servicio, usar `artisan_test.ps1` o definir explícitamente `CRM_INTEGRATION_DATABASE=1`. La ejecución normal puede omitir la prueba de readiness para evitar activar accidentalmente una base de desarrollo.

## Actualización de contexto — 2026-11-12

- Agregar cobertura para pantallas públicas modernas, plantilla corporativa autenticada, errores numéricos y selección de sucursal.
- Agregar pruebas de matriz por tabla/módulo para `SYS_DISABLED_BEHAVIOR` cuando exista implementación funcional.
- Mantener separadas las pruebas de estructura del dump y las pruebas de comportamiento de la aplicación.

## Estado validado — 2026-11-13

- `home/crm/releases/<versión>/tests/livewire/password_change_test.php` ejercita el cambio obligatorio y el middleware con snapshots Livewire firmados obtenidos desde la ruta real; comprueba el rechazo de otros componentes, métodos y llamadas `save` duplicadas.
- `home/crm/releases/<versión>/tests/livewire/access_session_flows_test.php` cubre siete recorridos de login, RBAC, sucursales, vista consolidada, cambio de IP, pausa de `GLOBAL_ADMIN`/`BRANCH_ADMIN` y tareas/emails pendientes.
- La suite pertinente pasó con 35 tests y 417 assertions en orden normal; la suite del Creador también pasó en orden inverso. `php -l` pasó.
- Readiness de integración se omitió porque requiere `CRM_INTEGRATION_DATABASE=1` explícito. `PENDING` no demuestra entrega SMTP.
- La recuperación sin sucursales activas sigue pendiente de definición funcional. `SYS_DISABLED_BEHAVIOR`, sesiones simultáneas, CAPTCHA e historial de contraseñas requieren cobertura o decisiones posteriores.

## Ubicaciones históricas — 2026-11-18

Al 2026-11-18, la aplicación y las pruebas estaban en `home/crm/releases/0.0.1/`; los reportes se guardaban en `home/crm/shared/storage/testing/`. Las rutas `src/laravel/` anteriores son históricas.


## Validación más reciente — 2026-11-24

El release activo es `home/crm/releases/0.0.2/`, accesible mediante `home/crm/current/`. Las pruebas focalizadas de autenticación y acceso Livewire pasaron con 14 tests y 214 assertions contra `crm_service_test`. Esta validación no cubre la suite integral, aceptación manual ni envío SMTP.

## Continuidad de tareas — 2026-11-27

Para etapas futuras autorizadas, revisar `specs/spec_roles_responsabilidad_tareas_2026-11-27.md` y cubrir responsabilidades, permisos granulares, plazos y escalamiento si corresponde. Las referencias históricas a el nombre anterior de la tabla de sucursales deben cotejarse con el esquema real antes de usarlas; no asumir que el objetivo `GLO_BRANCHES` está instalado. Esta nota no habilita ejecución de pruebas ni cambios SQL.
