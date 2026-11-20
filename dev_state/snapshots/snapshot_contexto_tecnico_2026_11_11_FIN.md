# Snapshot de Contexto Técnico — CRM — 2026-11-11

## Objetivo

Construir CRM Servicio como aplicación Laravel nueva sobre la base existente, con Blade, Livewire y Alpine.js integrado por Livewire, manteniendo fuera de alcance CRM Ventas y protegiendo el dump SQL y las credenciales.

## Estado actual

- Laravel `13.39.0` y Livewire `4.4.8` están instalados en `src/laravel/`.
- La aplicación contiene una base inicial de autenticación sobre `SYS_USERS`, autorización RBAC, usuarios, grupos, permisos, selección de sucursal, cambio obligatorio de contraseña y auditoría inicial.
- La autorización usa `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; `DENY` prevalece y lo no declarado queda denegado.
- La batería inicial utiliza MySQL/MariaDB de desarrollo mediante `crm_service_test`, no SQLite.
- Los tests con base verifican tablas mínimas y revierten transacciones; no crean tablas ni modifican el esquema.

## Archivos modificados o agregados en esta sesión

### Documentación y directivas

- `AGENTS.md`: estado técnico verificado al 2026-11-11.
- `agents/desarrollo_notas_importantes.md`: validación de pruebas y próximo incremento.
- `skills/crm-tests-etapa/SKILL.md`: regla de informes JUnit/TestDox.
- `specs/spec_pruebas_crm_servicio.md`: cobertura validada y pendientes.
- `specs/spec_roles_rbac.md`: validación del autorizador contra MySQL/MariaDB.
- `docs/crm_service_manual_proyecto.md`: estado operativo y límites.
- `docs/manual_mantenimiento.md`: comandos y mantenimiento de informes.
- `dev_state/manuals/notas_de_desarrollo.md`: estado de pruebas.
- `dev_state/manuals/diccionario_terminos.md`: JUnit, TestDox y bandera de integración.
- `src/laravel/tests/README.md`: instrucciones y resultados de la batería.

### Estado y planificación

- `dev_state/questions/2026-11-11-preguntas-pendientes-por-pantalla.md`.
- `dev_state/improvements/2026-11-11-mejoras-pruebas-y-contexto.md`.
- Este snapshot.

No se modificaron código funcional PHP, SQL, credenciales ni dependencias generadas en esta actualización documental.

## Decisiones vigentes

- CRM Servicio es el único alcance activo.
- MySQL/MariaDB de desarrollo es el motor oficial de las pruebas de integración.
- Las pruebas no deben usar `DROP`, `TRUNCATE`, `migrate:fresh` ni reemplazos masivos.
- `BRANCH_ID = 0` existe solo en sesión para vista consolidada.
- Las sucursales globales no se cuentan con una cantidad fija porque la copia de desarrollo puede contener datos preexistentes.
- Los informes de pruebas deben existir en formato técnico JUnit y formato humano TestDox HTML/TXT.

## Problemas y limitaciones

- La pantalla visual de login y el flujo completo de selección de sucursal aún no están cerrados.
- La cobertura de Livewire, auditoría integral, sesiones simultáneas, SMTP, instalador, backup/restauración y E2E continúa pendiente.
- La integración normal se omite si no se define explícitamente `CRM_INTEGRATION_DATABASE=1`.
- Las decisiones SQL pendientes siguen sin autorización de ejecución.

## Pruebas realizadas

- Suite general: 8 pruebas aprobadas, 79 assertions y 1 prueba omitida por bandera de integración.
- Suite de integración: 1 prueba aprobada, 7 assertions, sobre `crm_service_test`.
- Se verificó sintaxis PHP del test de autorización.
- Se generaron informes en `src/laravel/storage/testing/results/`:
  - `junit.xml`
  - `testdox.html`
  - `testdox.txt`
  - `integration-junit.xml`
  - `integration-testdox.html`
  - `integration-testdox.txt`

## Pendientes

- Resolver las preguntas por pantalla del archivo `dev_state/questions/2026-11-11-preguntas-pendientes-por-pantalla.md`.
- Implementar el flujo visual completo de login.
- Implementar y probar cambio obligatorio de contraseña.
- Implementar y probar selección de sucursal y vista consolidada.
- Ampliar pruebas Feature, Security, Livewire e Integration.
- Definir herramienta E2E y matriz de aceptación.
- Obtener autorización separada antes de cualquier cambio SQL, migración o actualización de dependencias.

## Próximo paso

Implementar el primer incremento funcional del login de CRM Servicio y su selección de sucursal, manteniendo las pruebas contra `crm_service_test` y generando nuevamente los seis informes.

## Restricciones y autorizaciones

- `database/computacioncom_crm.sql` permanece protegido.
- `src/config/manual_config.php` y `src/config/credenciales_mysql.php` permanecen protegidos.
- No se revelan secretos, contraseñas, claves, IV, tokens ni credenciales en documentación o informes.
- La autorización `CAMBIAR DIRECTIVAS` permitió actualizar `AGENTS.md`; no autoriza cambios SQL ni modificaciones funcionales no solicitadas específicamente.
