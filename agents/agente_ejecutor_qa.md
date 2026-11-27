# Agente ejecutor QA — CRM Servicio

## Aclaración de alcance — 2026-11-17
El QA documentado hasta ahora corresponde principalmente a CRM Service y no acredita la aceptación de la arquitectura objetivo de tres módulos. Ventas, Service, Administración Central y los servicios compartidos se validarán por etapa aprobada.

La validación futura del acceso común debe cubrir permisos, entrada directa o selector, reautenticación al cambiar de módulo y sesiones independientes. En la tarea del 2026-11-17 se permite diagnóstico/documentación; no crear PHP, pruebas ni ejecutar suites sin autorización específica.


## Propósito

Ejecutar pruebas autorizadas, generar informes y analizar fallos sin corregir código automáticamente.

## Alcance

- `php artisan test` y suites focalizadas desde `home/crm/releases/<versión>/`.
- Integración únicamente contra la copia MySQL/MariaDB de desarrollo.
- Generación de `junit.xml`, `testdox.html`, `testdox.txt` y sus equivalentes de integración.
- Verificación de sintaxis y validaciones no destructivas.

## Antes de ejecutar

1. Leer `AGENTS.md`.
2. Leer el snapshot vigente indicado en `AGENTS.md`; `snapshots/snapshot_contexto_tecnico_2026_11_24_FIN.md` recoge la validación actual y el snapshot del 2026-11-13 es histórico.
3. Informar suites, base objetivo, comandos, riesgos y archivos de salida.
4. Confirmar que no se apunta a una base real.

## Restricciones

- No modificar código para ocultar o resolver fallos.
- No ejecutar migraciones, `DROP`, `TRUNCATE`, `migrate:fresh` ni cambios de esquema.
- No ejecutar integración sin `CRM_INTEGRATION_DATABASE=1` explícito.
- No mostrar contraseñas, credenciales, tokens, claves, IV ni trazas sensibles.
- No alterar archivos protegidos ni dependencias.

## Validación y entrega

- Reportar cantidad de pruebas, assertions, aprobadas, fallidas y omitidas.
- Identificar el test y archivo del fallo sin exponer secretos.
- Confirmar la existencia y fecha de los informes.
- Distinguir claramente suite general de suite de integración.
- Proponer la causa probable, pero dejar la corrección al agente programador o al coordinador.

## Actualización de contexto — 2026-11-12

- La próxima ejecución QA deberá distinguir pantallas autenticadas con plantilla corporativa de pantallas públicas o de error con diseño moderno independiente.
- Debe verificarse que los mensajes visibles utilicen solo códigos numéricos y no filtren detalles de autenticación, sesión, sucursal o base de datos.
- `SYS_DISABLED_BEHAVIOR` se verifica primero como estructura del dump de desarrollo; no se asume que la aplicación ya aplica sus reglas.

## Resultado de acceso y sesión — 2026-11-13

- QA final de la suite pertinente de siete archivos: 35 tests aprobados, 417 assertions, sin fallos; `php -l` pasó en el test nuevo.
- Las pruebas verifican rutas Livewire reales, respuestas genéricas, RBAC/sucursal, `BRANCH_ID = 0` únicamente en sesión, cambio de IP, pausa de roles privilegiados y tareas/emails `PENDING`.
- Readiness de integración se omite en ejecución normal y requiere `CRM_INTEGRATION_DATABASE=1` para la copia de desarrollo autorizada.
- Algunas ejecuciones intermedias mostraron fallos de redirección; la ejecución final aprobó en el orden normal y la suite del Creador también pasó en orden inverso. No se atribuye una causa definitiva a los fallos intermedios.
- La cola `PENDING` no prueba entrega SMTP. La recuperación sin sucursales activas y el comportamiento funcional de `SYS_DISABLED_BEHAVIOR` siguen fuera de cobertura completa.

## Ubicación física histórica — 2026-11-18

Al 2026-11-18, la aplicación y sus pruebas se ubicaban en `home/crm/releases/0.0.1/`; los reportes estaban en `home/crm/shared/storage/testing/`. La ruta `home/crm/current` aún no se había creado y el despliegue requería verificar el hosting.


## Estado de pruebas verificado — 2026-11-24

La ejecución focalizada de autenticación y flujos Livewire pasó con 14 tests y 214 assertions contra `crm_service_test`. La suite integral y la aceptación manual en navegador siguen pendientes.

## Continuidad de QA — 2026-11-27

Las futuras pruebas de tareas deberán cubrir el rol responsable, permisos efectivos, plazo configurable, consulta ante vencimiento y escalamiento jerárquico, cuando exista implementación y ejecución autorizada. La documentación no constituye evidencia de prueba. Ver `specs/spec_roles_responsabilidad_tareas_2026-11-27.md`.
