# Pruebas de CRM Servicio

Las pruebas con acceso a base usan MySQL/MariaDB local sobre crm_service_test.
La base debe existir y contener el esquema vigente antes de ejecutar PHPUnit.

- unit/: autenticacion y autorizacion contra crm_service_test.
- feature/: rutas y flujos HTTP.
- security/: invalidacion de sesion y controles de seguridad.
- integration/: disponibilidad de la copia aislada MySQL/MariaDB.
- support/: utilidades exclusivas de prueba. No crea tablas.

Cada prueba DB-backed usa una transaccion y rollback. No se ejecutan DROP,
TRUNCATE ni migrate:fresh.

Los informes se guardan en storage/testing/results/:

- junit.xml: formato tecnico para herramientas.
- testdox.html y testdox.txt: formato humano con nombre y resultado de cada test.
- Los archivos con prefijo integration- corresponden exclusivamente a MySQL/MariaDB.

## Estado validado 2026-11-11

- Suite general: 8 pruebas aprobadas y 1 omitida sin `CRM_INTEGRATION_DATABASE=1`.
- Suite de integración: 1 prueba aprobada y 7 assertions con `crm_service_test`.
- Próximo alcance: login completo, cambio obligatorio de contraseña, selección de sucursal, auditoría y pruebas Livewire/HTTP.


## Estado validado — 2026-11-24

Las pruebas focalizadas `authentication_service_test.php` y `access_session_flows_test.php` pasaron con 14 tests y 214 assertions contra `crm_service_test`. La suite integral y la prueba manual de la interfaz siguen pendientes.

## Continuidad de cobertura — 2026-11-27

Los escenarios de roles de responsabilidad, permisos granulares, vencimiento y escalamiento se prepararán y ejecutarán solo en etapas autorizadas. Esta nota no acredita nuevas pruebas ni modifica los resultados históricos.
