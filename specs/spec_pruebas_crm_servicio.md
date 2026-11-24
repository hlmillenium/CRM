# Especificación de pruebas de CRM Servicio

## Estado

Actualizada el 2026-11-17. Esta especificación documenta pruebas de CRM Servicio en la arquitectura objetivo de Ventas, Service y Administración Central. No autoriza cambios de código, dependencias, migraciones ni modificaciones del dump SQL.

## Alcance

Esta especificación cubre las pruebas propias de CRM Servicio y sus componentes comunes autorizados. La estrategia futura incluirá Ventas y Administración Central cuando sus etapas sean aprobadas; el PHP heredado se tratará como línea base de migración, no como objetivo automático de modificación.

## Login común objetivo

La cobertura futura de acceso debe verificar identidad común de Ventas y Service, enrutamiento directo cuando solo un módulo está permitido, selector cuando hay varios, denegación cuando no hay permisos, reautenticación al cambiar de módulo y sesiones independientes. Administración Central conserva autenticación separada. Estos casos no implican implementación autorizada en esta actualización documental.

## Estructura propuesta

```text
home/crm/releases/<versión>/tests/unit/
home/crm/releases/<versión>/tests/feature/
home/crm/releases/<versión>/tests/integration/
home/crm/releases/<versión>/tests/livewire/
home/crm/releases/<versión>/tests/security/
home/crm/releases/<versión>/tests/fixtures/
home/crm/releases/<versión>/tests/support/
```

Los reportes temporales se generarán en `home/crm/shared/storage/testing/`. No deben contener contraseñas, claves, IV, tokens, credenciales SMTP ni trazas sensibles.

## Capas

- Unitarias: servicios, reglas de autorización y validaciones aisladas.
- Feature: rutas, middleware y flujos Laravel completos.
- Integración: copia de desarrollo MySQL/MariaDB, relaciones, transacciones y auditoría.
- Livewire: acciones, validaciones, estado, eventos y redirecciones.
- Seguridad: sesiones, `SESSION_VERSION`, cambio de IP, CSRF, RBAC y mensajes seguros.
- E2E: solo cuando se seleccione y configure una herramienta de navegador.

## Reglas

- Usar exclusivamente `SYS_USERS.ROLE`, grupos y permisos normalizados.
- `DENY` prevalece sobre `ALLOW` y lo no declarado queda denegado.
- `BRANCH_ID = 0` solo existe en sesión.
- Ejecutar integración únicamente sobre una copia de desarrollo autorizada.
- No usar `DROP`, `TRUNCATE`, `migrate:fresh` ni reemplazos masivos sobre la base real.
- Documentar en `dev_state/questions/` cualquier decisión SQL necesaria.

## Estado validado 2026-11-11

- PHPUnit 12 y `php artisan test` están disponibles desde `home/crm/releases/<versión>/`.
- La conexión de pruebas es MySQL/MariaDB y apunta a una copia de desarrollo denominada `crm_service_test`.
- Las pruebas actuales cubren autenticación básica, autorización `ALLOW`/`DENY`, alcance global de sucursales, ruta protegida y `SESSION_VERSION`.
- La prueba de readiness de integración confirma explícitamente la base de desarrollo y no modifica su esquema.
- Los informes se generan en `home/crm/shared/storage/testing/results/` en formato JUnit y TestDox HTML/TXT.
- La cobertura de login visual, cambio obligatorio completo, selección interactiva de sucursal, Livewire, auditoría integral, sesiones simultáneas, SMTP, instalador y E2E continúa pendiente.

## Actualización de cobertura pendiente — 2026-11-12

- Login, logout y errores deben probarse con la interfaz moderna independiente; la plantilla corporativa debe probarse únicamente con sesión válida.
- Deben cubrirse códigos numéricos, incluido `0002`, sin revelar causas internas.
- Deben agregarse casos para fallos de reautenticación tras cambio de IP y pausa de roles privilegiados.
- Debe agregarse una matriz de pruebas por módulo y tabla para vista consolidada y `SYS_DISABLED_BEHAVIOR`.

## Estado focalizado de acceso y sesión — 2026-11-12

- La última ejecución registrada en `dev_state/snapshots/snapshot_contexto_tecnico_2026-11-12_15-54.md` aprobó 20 pruebas y 167 aserciones en la suite focalizada previa al ajuste del flujo Livewire; la prueba de logout autenticado aprobó 1 prueba y 12 aserciones por separado.
- La prueba Livewire del cambio obligatorio de contraseña aún no demuestra la redirección esperada, aunque no reporta errores de validación. El flujo no se considera terminado hasta corregir o explicar el resultado y repetir la suite.
- La próxima validación debe incluir login inválido `00001`, ausencia de sucursales `0002`, Argon2id con verificación de hashes antiguos, cambio de IP/reautenticación, permisos de pausa y encolado de notificaciones pendientes.
- Los registros en estado PENDING representan trabajo en cola; no prueban entrega SMTP.

## Estado de acceso y sesión — 2026-11-13

- `home/crm/releases/<versión>/tests/livewire/password_change_test.php` verifica por la ruta Livewire real el cambio obligatorio, redirección, hash Argon2id, actualización de `REQUIERES_PSW_CHANGE` y aumento de `SESSION_VERSION`. También comprueba el bloqueo de otros componentes, métodos distintos de `save` y llamadas `save` múltiples.
- `home/crm/releases/<versión>/tests/livewire/access_session_flows_test.php` contiene siete pruebas de ruta real: código genérico `00001` y auditoría para login inválido; rechazo de usuario sin permisos; login `BRANCH_USER` con una sucursal autorizada; selección consolidada por usuario global; rechazo de sucursal no autorizada; cambio de IP y reautenticación fallida con pausa y tarea/email PENDING para `GLOBAL_ADMIN`; y la misma política para `BRANCH_ADMIN`.
- La vista consolidada se valida como `BRANCH_ID = 0` en sesión, sin fila persistida con ese valor. Las pruebas verifican acciones en el servidor, no solo la interfaz.
- La suite pertinente de siete archivos pasó con **35 tests y 417 assertions**; la prueba nueva pasó con **7 tests y 127 assertions**. `php -l` pasó. La suite pasó en orden normal y, según la ejecución del Creador, en orden inverso.
- Readiness de integración se omitió porque requiere `CRM_INTEGRATION_DATABASE=1` explícito. Los emails se verifican como `PENDING`; no se ejecutó ni se afirma entrega SMTP.
- La recuperación interactiva cuando no hay sucursales activas sigue fuera de implementación y cobertura E2E porque faltan decisiones de pantalla y confirmaciones. El unit test existente solo cubre el permiso de rol para entrar al modo de recuperación.
- Permanecen pendientes la matriz completa por tabla/módulo, `SYS_DISABLED_BEHAVIOR`, sesiones simultáneas, CAPTCHA, historial de contraseñas, instalador, SMTP y backups.

## Ubicación física histórica — 2026-11-18

Al 2026-11-18, las pruebas estaban en `home/crm/releases/0.0.1/tests/`; los reportes y caché permanecían en `home/crm/shared/storage/testing/`. `home/crm/current` aún no se había creado. Las rutas históricas `src/laravel/tests/` y `src/laravel/storage/testing/` describen la ubicación anterior.


## Ejecución focalizada de acceso — 2026-11-24

`php artisan test tests/unit/authentication_service_test.php tests/livewire/access_session_flows_test.php` pasó con 14 tests y 214 assertions contra `crm_service_test`. Los casos cubren credenciales, usuario deshabilitado, bloqueo, reautenticación privilegiada, permisos, sucursal autorizada/no autorizada, vista global, auditoría y tareas de notificación. La suite integral y la prueba manual en navegador siguen pendientes.