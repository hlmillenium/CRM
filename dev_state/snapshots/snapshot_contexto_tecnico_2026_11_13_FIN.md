# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-13

## Objetivo

Conservar el estado de CRM Servicio al cierre del 13 de noviembre de 2026, actualizar la documentación de acceso y sesión, enumerar las preguntas abiertas y registrar mejoras de proceso. Este snapshot incluye el trabajo de código y pruebas realizado antes de esta actualización documental, así como los límites vigentes.

## Estado actual

- El alcance activo es CRM Servicio. CRM Ventas permanece fuera de alcance.
- La nueva aplicación vive en `src/laravel/` con Laravel 13, PHP 8.3+, Blade, Livewire 4, Alpine integrado y assets preparados por Vite.
- La autorización usa `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; `DENY` prevalece y lo no declarado se deniega.
- Login, selección de sucursal, vista consolidada, cambio de contraseña obligatorio y reautenticación por cambio de IP tienen implementación parcial y cobertura focalizada.
- La ruta Livewire de cambio de contraseña quedó protegida y validada. `EnsureCrmContext` permite solo el componente `PasswordChange` en su ruta original y cero o una llamada `save` durante el cambio obligatorio; los demás componentes, métodos y llamadas múltiples se rechazan.
- Se agregó un archivo E2E con siete casos que cubren login válido e inválido, usuario sin permisos, sucursal autorizada, vista consolidada, sucursal no autorizada, cambio de IP y pausa/notificaciones para `GLOBAL_ADMIN` y `BRANCH_ADMIN`.
- `BRANCH_ID = 0` permanece en sesión para la vista consolidada; las pruebas confirman que no se persiste como sucursal real.
- El envío de email no se ejecuta en estos flujos. `PENDING` representa cola y no entrega SMTP.
- La suite pertinente de siete archivos aprobó 35 tests y 417 assertions; el archivo nuevo aprobó 7 tests y 127 assertions. `php -l` pasó. El Creador también ejecutó la suite en orden inverso y aprobó.
- Readiness de integración se omitió porque requiere `CRM_INTEGRATION_DATABASE=1` explícito. La base de pruebas autorizada es `crm_service_test` en MySQL/MariaDB.
- La recuperación administrativa interactiva cuando no hay sucursales activas sigue incompleta. El modo permite el rol `GLOBAL_ADMIN` global según la regla existente, pero falta definir la pantalla, datos, acciones y confirmaciones para crear o rehabilitar sucursales.
- Los estados 0/1/2 de `SYS_DISABLED_BEHAVIOR` están definidos documentalmente, pero el comportamiento de aplicación sigue pendiente.
- La aplicación no se considera lista para producción.

## Archivos modificados o creados

### Código y pruebas previos a esta actualización documental

- `src/laravel/app/Http/Middleware/EnsureCrmContext.php` — limita los updates Livewire del cambio obligatorio al componente, ruta y llamadas autorizadas.
- `src/laravel/tests/livewire/password_change_test.php` — prueba el flujo de cambio obligatorio por la ruta Livewire real y los rechazos del middleware.
- `src/laravel/tests/livewire/access_session_flows_test.php` — nuevo conjunto de siete casos E2E para login, RBAC, sucursal, consolidado, cambio de IP y notificaciones pendientes.
- `src/laravel/storage/testing/phpunit-cache/test-results` — artefacto actualizado por PHPUnit.

### Documentación actualizada en esta tarea

- `AGENTS.md` — agrega el estado verificado del 13-11 y referencia este snapshot.
- `agents/agente_codigo_tests.md`, `agents/agente_programador_php_laravel.md`, `agents/agente_ejecutor_qa.md`, `agents/desarrollo_notas_importantes.md` y `agents/protocolo_aprobacion_agentes.md` — incorporan cobertura, límites, validación reciente y la referencia vigente.
- `skills/crm-tests-etapa/SKILL.md` — documenta pruebas cubiertas, resultados y pendientes.
- `specs/spec_pruebas_crm_servicio.md` y `specs/spec_roles_rbac.md` — registran los casos y el resultado de verificación.
- `docs/crm_service_manual_proyecto.md`, `docs/manual_proyecto.md` y `docs/manual_mantenimiento.md` — actualizan el estado de acceso, sesión y mantenimiento.
- `dev_state/manuals/notas_de_desarrollo.md` y `dev_state/manuals/roles.md` — agregan el estado técnico de cierre y el alcance de validación RBAC.
- `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md` — nuevo listado vigente de preguntas.
- `dev_state/improvements/2026-11-13-mejoras-y-ideas.md` — nuevas propuestas de prueba, QA y sincronización documental.
- `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_13_FIN.md` — este snapshot.

### Archivos protegidos o ajenos a esta actualización

- No se modificaron archivos de `src/` durante la actualización documental de hoy; las diferencias de código indicadas arriba pertenecen al trabajo autorizado anterior y se conservan.
- No se modificaron `vendor/`, dependencias, `composer.json`, `composer.lock`, configuraciones protegidas, credenciales, `version.json`, `database/computacioncom_crm.sql` ni otros dumps.
- El archivo `dev_state/manuals/diccionario_terminos.md` ya tenía cambios previos en el árbol de trabajo. No se tocó porque la regla de CRM requiere la instrucción exacta `ACTUALIZAR TERMINOS` y no se incorporaron términos nuevos.
- No se leyeron ni modificaron archivos de `temp/` durante esta actualización documental.

## Decisiones

- CRM Servicio se desarrolla como aplicación Laravel nueva, conservando el PHP legado y la base existente.
- Las contraseñas nuevas de Laravel usan Argon2id; `password_verify()` conserva compatibilidad con hashes existentes.
- Los mensajes aprobados son `00001` para credenciales inválidas y `0002` para ausencia de sucursales activas.
- Un cambio de IP invalida la sesión y vincula la reautenticación a la identidad original del servidor. Si falla, solo se pausa `GLOBAL_ADMIN` o `BRANCH_ADMIN`; se crea tarea de seguridad y email `PENDING` para cada `GLOBAL_ADMIN` habilitado con email válido.
- La vista consolidada usa `BRANCH_ID = 0` exclusivamente en sesión; no se persiste en una FK.
- La tabla protegida `database/computacioncom_crm.sql` y los cambios SQL continúan pausados. Las reglas documentales no autorizan DDL.
- No se enviaron emails en la validación; solo se verificaron registros en cola.

## Problemas detectados

- En ejecuciones QA intermedias hubo fallas intermitentes en efectos de redirección del login. Una ejecución final en el mismo orden de archivos aprobó 35/417; el Creador también obtuvo aprobación en orden inverso. No se conservó evidencia suficiente para atribuir causa definitiva a las ejecuciones intermedias.
- El flujo de recuperación sin sucursales activas carece de decisiones sobre información visible, controles, acciones y confirmaciones. No debe programarse por suposición.
- La lista de códigos de error sigue incompleta y el procedimiento para desbloquear cuentas privilegiadas pausadas sigue sin especificar.
- CAPTCHA e historial de las últimas cinco contraseñas requieren decisión y validación del esquema antes de cualquier implementación.
- La matriz de visibilidad y acciones de la vista consolidada y el comportamiento de `SYS_DISABLED_BEHAVIOR` no están completos.
- La suite no equivale a pruebas de producción; readiness de integración, sesiones simultáneas, SMTP, instalador, backups y restauración siguen pendientes.

## Pruebas realizadas

- `tests/livewire/password_change_test.php`: 4 tests/76 assertions aprobados en la validación previa.
- `tests/livewire/access_session_flows_test.php`: 7 tests/127 assertions aprobados.
- Suite pertinente de siete archivos: 35 tests/417 assertions aprobados, sin readiness de integración.
- Suite pertinente repetida en orden normal y, por el Creador de Tests, en orden inverso; ambas aprobadas.
- `php -l` pasó en el middleware y los tests modificados.
- No se ejecutaron pruebas ni comandos SQL durante la actualización documental que produjo este snapshot.

## Pendientes

- Resolver las preguntas de `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md`.
- Definir la pantalla de recuperación para cero sucursales activas antes de implementar altas o rehabilitaciones.
- Especificar el proceso de desbloqueo privilegiado, los códigos restantes, CAPTCHA e historial de contraseñas.
- Completar la matriz de acceso por módulo/tabla para vista consolidada y `SYS_DISABLED_BEHAVIOR`.
- Completar sesiones simultáneas, cobertura integral de auditoría, instalador, SMTP, backups, restauración, responsive y reversión sobre una copia autorizada.
- Ejecutar readiness de integración solo con autorización y `CRM_INTEGRATION_DATABASE=1` apuntando a la copia de desarrollo.
- Cualquier trabajo de código/dependencias requiere autorización específica. Esta actualización se limitó a documentación y no alteró archivos protegidos.

## Próximo paso

1. Resolver primero las preguntas sobre la recuperación sin sucursales activas y el desbloqueo administrativo.
2. Preparar una matriz de aceptación por pantalla/tabla/rol/alcance/test.
3. Solicitar autorización específica antes de cualquier cambio de código, dependencia o SQL.
4. Con las decisiones y autorización resueltas, implementar el flujo restante y ampliar las pruebas en CRM Servicio.

## Restricciones y autorizaciones

- La actualización documental de este snapshot y los documentos relacionados fue solicitada expresamente por el usuario.
- El usuario indicó no modificar código ni archivos protegidos. No se hicieron cambios a código o dependencias durante esta tarea.
- CRM Ventas sigue fuera de alcance.
- No se ejecutaron cambios SQL, migraciones, `DROP`, `TRUNCATE`, `migrate:fresh` ni operaciones sobre una base real.
- El dump `database/computacioncom_crm.sql`, credenciales y configuraciones protegidas permanecen intactos.
- La implementación y aceptación para producción todavía requieren validación completa contra una copia de desarrollo y autorización posterior para cualquier código pendiente.
