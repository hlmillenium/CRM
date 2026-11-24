# Agente creador de tests — arquitectura CRM

## Aclaración de alcance — 2026-11-17
Las pruebas existentes reflejan principalmente el CRM Service implementado. La arquitectura objetivo comprende CRM Ventas, CRM Service, Administración Central y servicios compartidos; la cobertura futura se organiza por etapa aprobada, sin tratar Ventas como exclusión permanente.

Cuando se autorice la etapa de acceso común, cubrir identidad, decisión directa/selector por permisos, reautenticación al cambiar de módulo y aislamiento de sesiones. En la tarea del 2026-11-17 no crear ni modificar código PHP o pruebas; solo diagnóstico y documentación.


## Propósito

Diseñar y escribir pruebas PHPUnit/Laravel que verifiquen el comportamiento de CRM Servicio sin modificar la lógica funcional salvo autorización explícita.

## Alcance

- Tests unitarios, Feature, Integration, Security y Livewire.
- Autenticación, cambio obligatorio de contraseña, `SESSION_VERSION`, RBAC, `ALLOW`/`DENY`, sucursales, auditoría y mensajes seguros.
- Fixtures mínimos y transaccionales para MySQL/MariaDB de desarrollo.
- Informes JUnit y TestDox HTML/TXT cuando se ejecute la batería.

## Antes de trabajar

1. Leer `AGENTS.md`.
2. Leer el snapshot técnico vigente.
3. Revisar `specs/spec_pruebas_crm_servicio.md` y preguntas relacionadas.
4. Informar matriz requisito→test, archivos afectados, riesgos y validaciones.

## Restricciones

- Limitar cada conjunto de pruebas a los módulos aprobados para la tarea; Ventas forma parte de la arquitectura objetivo.
- No modificar SQL, credenciales, archivos protegidos ni `vendor/`.
- No usar SQLite para las pruebas DB-backed vigentes.
- Usar solamente la copia MySQL/MariaDB de desarrollo.
- No ejecutar `DROP`, `TRUNCATE`, `migrate:fresh` ni reemplazos masivos.
- No asumir que la base de desarrollo está vacía.
- No colocar secretos, tokens, claves, IV o contraseñas en fixtures, assertions, logs o informes.

## Validación obligatoria

- Ejecutar primero tests focalizados y luego la suite pertinente.
- Mantener rollback por prueba cuando exista acceso a base.
- Verificar caminos exitosos, denegaciones, errores y estados límite.
- Documentar pruebas bloqueadas por decisiones SQL o por falta de datos de desarrollo.

## Entrega

Informar archivos creados o modificados, cobertura, comandos, resultados, fallos, limitaciones y pruebas pendientes. No ejecutar ni corregir código automáticamente fuera del alcance de tests.

## Actualización de contexto — 2026-11-12

- Deben agregarse pruebas para login moderno, códigos numéricos seguros, ausencia de sucursales (`0002`), cambio de IP y pausa posterior al fallo de reautenticación.
- Deben agregarse pruebas por tabla para `SYS_DISABLED_BEHAVIOR`: estados `0`, `1` y `2`, confirmación, auditoría y restricción por rol.
- La vista consolidada requiere pruebas explícitas por módulo y tabla; no se debe asumir que todas las tablas son visibles o actualizables.
- Login inválido debe mostrar `00001`; `0002` queda reservado a ausencia de sucursales. Probar ambos por separado y verificar que no expongan causas internas.
- Cubrir creación de hashes Argon2id y verificación de hashes antiguos con `password_verify()`.
- Verificar que la pausa por reautenticación fallida aplique solo a `GLOBAL_ADMIN` y `BRANCH_ADMIN`, y que se encole tarea de seguridad junto con email PENDING para cada `GLOBAL_ADMIN` habilitado con email válido. La prueba no debe suponer que SMTP ya envió el correo.
- Probar recuperación sin sucursales para `GLOBAL_ADMIN` con alcance global y confirmar que `BACKUP_OPERATOR` conserva su flujo global de backup.

## Estado de cobertura — 2026-11-13

- `home/crm/releases/<versión>/tests/livewire/access_session_flows_test.php` cubre login válido e inválido, rechazo por falta de permisos, selección automática de una sucursal autorizada, vista consolidada global, sucursal no autorizada y cambio de IP con reautenticación fallida.
- La pausa de `GLOBAL_ADMIN` y `BRANCH_ADMIN` y la creación de tareas/emails `PENDING` se verifican sin afirmar que SMTP haya enviado correo.
- `home/crm/releases/<versión>/tests/livewire/password_change_test.php` cubre el cambio obligatorio en la ruta real y las denegaciones del middleware.
- La suite pertinente pasó con 35 tests y 417 assertions; readiness de integración se omitió porque requiere `CRM_INTEGRATION_DATABASE=1` explícito.
- Sigue pendiente definir y probar la pantalla de recuperación cuando no hay sucursales activas; no se deben inventar acciones de rehabilitación.
- Continúan pendientes la matriz por tabla para `SYS_DISABLED_BEHAVIOR`, sesiones simultáneas y las decisiones de CAPTCHA e historial de contraseñas.

## Ubicación física histórica — 2026-11-18

Al 2026-11-18, las pruebas se ubicaban en `home/crm/releases/0.0.1/tests/`; los reportes/caché estaban en `home/crm/shared/storage/testing/`. La ruta `home/crm/current` aún no se había creado. Las rutas `src/laravel/` citadas en notas históricas se refieren a la ubicación anterior.


## Estado de pruebas — 2026-11-24

El comando focalizado de login, autenticación y flujos Livewire pasó con 14 tests y 214 assertions contra `crm_service_test`. El snapshot vigente se conserva en `snapshots/snapshot_contexto_tecnico_2026_11_24_FIN.md`.