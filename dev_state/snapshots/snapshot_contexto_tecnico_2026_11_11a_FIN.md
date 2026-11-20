# Snapshot de Contexto Técnico — CRM — 2026-11-11a

## Objetivo

Desarrollar CRM Servicio como una aplicación Laravel nueva sobre la base existente, utilizando Blade, Livewire y Alpine.js integrado por Livewire. CRM Ventas permanece fuera de alcance. El trabajo debe conservar la base existente, aplicar RBAC sobre las tablas autorizadas y mantener protegidos el SQL, las credenciales y las configuraciones sensibles.

## Estado actual

- El desarrollo activo se encuentra en `src/laravel/`.
- Laravel `13.39.0`, Livewire `4.4.8`, PHPUnit 12 y Collision están disponibles.
- La aplicación contiene una base inicial de autenticación sobre `SYS_USERS`, autorización RBAC, usuarios, grupos, permisos, selección de sucursal, cambio obligatorio de contraseña y auditoría inicial.
- La autorización utiliza `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; `DENY` prevalece y lo no declarado queda denegado.
- Las pruebas DB-backed utilizan MySQL/MariaDB de desarrollo mediante `crm_service_test`, no SQLite.
- Las pruebas con base validan tablas mínimas, trabajan con transacciones y rollback, y no crean tablas ni modifican el esquema.
- Los informes se generan en `src/laravel/storage/testing/results/` en JUnit y TestDox HTML/TXT.
- Existen tres roles especializados documentados: programador PHP/Laravel, creador de tests y ejecutor QA.

## Archivos modificados o agregados

### Directivas, agentes y documentación

- `AGENTS.md`: estado técnico verificado al 2026-11-11.
- `agents/desarrollo_notas_importantes.md`: estado de pruebas y próximo incremento.
- `agents/agente_programador_php_laravel.md`: definición del agente de programación.
- `agents/agente_codigo_tests.md`: definición del agente creador de tests.
- `agents/agente_ejecutor_qa.md`: definición del agente ejecutor y QA.
- `agents/protocolo_aprobacion_agentes.md`: proceso de revisión y aprobación de agentes.
- `skills/crm-tests-etapa/SKILL.md`: regla de informes JUnit/TestDox.
- `specs/spec_pruebas_crm_servicio.md`: cobertura validada y pendientes.
- `specs/spec_roles_rbac.md`: validación del autorizador contra MySQL/MariaDB.
- `docs/crm_service_manual_proyecto.md`: estado operativo y límites.
- `docs/manual_mantenimiento.md`: comandos de ejecución y mantenimiento de informes.
- `dev_state/manuals/notas_de_desarrollo.md`: estado de la batería de pruebas.
- `dev_state/manuals/diccionario_terminos.md`: términos JUnit, TestDox y `CRM_INTEGRATION_DATABASE`.
- `src/laravel/tests/README.md`: instrucciones y estado de la batería.

### Estado y planificación

- `dev_state/questions/2026-11-11-preguntas-pendientes-por-pantalla.md`.
- `dev_state/improvements/2026-11-11-mejoras-pruebas-y-contexto.md`.
- `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_11_FIN.md`.
- `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_11a_FIN.md`.

### Base Laravel y pruebas existentes

- `src/laravel/phpunit.xml`: conexión de pruebas MySQL y variables de entorno de testing.
- `src/laravel/tests/TestCase.php`: validación de driver, tablas mínimas y rollback.
- `src/laravel/tests/unit/authentication_service_test.php`.
- `src/laravel/tests/unit/authorization_service_test.php`.
- `src/laravel/tests/feature/route_access_test.php`.
- `src/laravel/tests/security/session_version_test.php`.
- `src/laravel/tests/integration/database_readiness_test.php`.
- `src/laravel/artisan_test.ps1`: ejecución explícita de integración y generación de informes.
- `src/laravel/composer.json`: scripts `test` y `test:report`.
- `src/laravel/.env.testing.example`: plantilla de configuración de testing sin credenciales.

## Decisiones vigentes

- CRM Servicio es el único alcance activo.
- MySQL/MariaDB de desarrollo es el motor oficial de las pruebas de integración.
- `crm_service_test` es la base de desarrollo utilizada para las pruebas actuales.
- Las pruebas no deben usar `DROP`, `TRUNCATE`, `migrate:fresh` ni reemplazos masivos.
- Los fixtures deben tolerar datos preexistentes y no exigir que la base esté vacía.
- `BRANCH_ID = 0` existe solo en sesión para la vista consolidada y nunca se persiste en una FK de sucursal.
- Los informes deben conservar un formato técnico JUnit y formatos humanos TestDox HTML/TXT.
- El agente programador implementa código funcional; el agente de tests crea pruebas; el agente QA ejecuta y analiza resultados; el coordinador revisa y aprueba.

## Problemas y limitaciones

- La pantalla visual de login y el flujo completo de selección de sucursal aún no están cerrados.
- La cobertura de Livewire, auditoría integral, sesiones simultáneas, SMTP, instalador, backup/restauración y E2E continúa pendiente.
- La prueba de integración se omite en la suite general si no se define explícitamente `CRM_INTEGRATION_DATABASE=1`.
- Las decisiones SQL pendientes siguen sin autorización de ejecución.
- Las ejecuciones de agentes son tareas independientes y no comparten automáticamente su memoria conversacional; el estado común debe mantenerse en archivos.

## Pruebas realizadas

- Suite general: 8 pruebas aprobadas, 79 assertions y 1 prueba omitida por la bandera de integración.
- Suite de integración: 1 prueba aprobada, 7 assertions, contra `crm_service_test`.
- Sintaxis PHP del test de autorización verificada correctamente.
- Informes generados:
  - `src/laravel/storage/testing/results/junit.xml`
  - `src/laravel/storage/testing/results/testdox.html`
  - `src/laravel/storage/testing/results/testdox.txt`
  - `src/laravel/storage/testing/results/integration-junit.xml`
  - `src/laravel/storage/testing/results/integration-testdox.html`
  - `src/laravel/storage/testing/results/integration-testdox.txt`

## Pendientes

- Resolver las preguntas por pantalla del archivo `dev_state/questions/2026-11-11-preguntas-pendientes-por-pantalla.md`.
- Implementar el flujo visual completo de login.
- Implementar y probar el cambio obligatorio de contraseña.
- Implementar y probar la selección de sucursal y la vista consolidada.
- Ampliar pruebas Feature, Security, Livewire e Integration.
- Definir la herramienta E2E y la matriz final de aceptación.
- Validar auditoría integral, sesiones simultáneas, notificaciones, SMTP, instalador y recuperación.
- Obtener autorización específica antes de realizar cambios SQL, migraciones o actualizaciones de dependencias.

## Próximo paso

Implementar el primer incremento funcional del login de CRM Servicio y su selección de sucursal, utilizando el agente programador PHP/Laravel. Luego, el agente creador de tests agregará la cobertura correspondiente y el agente QA ejecutará la batería completa con los seis informes.

## Restricciones y autorizaciones

- `database/computacioncom_crm.sql` permanece protegido.
- `src/config/manual_config.php` y `src/config/credenciales_mysql.php` permanecen protegidos.
- No se deben revelar secretos, contraseñas, claves AES, IV, tokens, credenciales SMTP ni trazas sensibles.
- No se modifica CRM Ventas.
- No se ejecutan cambios SQL ni migraciones sobre la base real.
- La autorización `CAMBIAR DIRECTIVAS` permitió actualizar directivas y documentar agentes, pero no autoriza cambios SQL ni modificaciones funcionales fuera de una tarea concreta.
- Este snapshot documenta el estado; no constituye autorización para ejecutar los pendientes.
