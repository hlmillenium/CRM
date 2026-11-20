# Mejoras e ideas de trabajo — CRM Servicio — 2026-11-13

## Objetivo

Registrar mejoras de proceso observadas al validar los flujos de acceso y sesión. Son propuestas; no autorizan cambios de código, dependencias ni esquema.

## Pruebas Livewire y estabilidad

- Mantener helpers de prueba que hagan un GET de la ruta real, extraigan el snapshot Livewire firmado y envíen el update por Kernel. Evitar validar middleware de rutas protegidas solo con `Livewire::test(Component::class)` cuando ese helper no reproduce la ruta original.
- Reiniciar explícitamente el guard de autenticación, la sesión y el contexto de request entre subrequests de Kernel. Ejecutar suites sensibles en orden normal e inverso para detectar estado compartido.
- Conservar aserciones sobre redirección, sesión, auditoría y estado persistido. Ante una falla, guardar solo indicadores seguros y no volcar HTML, credenciales o hashes.
- Unificar el comando y el orden de la suite pertinente en un script documentado para que Creador de Tests y QA ejecuten exactamente la misma secuencia.

## Flujo de QA e informes

- Registrar cada ejecución con comando, orden de archivos, configuración de DB, conteos, omitidos y resultado por caso.
- Mantener las ejecuciones fallidas y la final en informes separados; anotar cuando una causa no quedó establecida en vez de atribuirla a una hipótesis.
- Separar explícitamente la validación de la cola `PENDING` de la entrega efectiva SMTP.
- Añadir a la lista previa a QA una revisión de no persistencia de `BRANCH_ID = 0`, aislamiento por sucursal y ausencia de secretos en diagnósticos.

## Sincronización de documentación

- Después de cada hito, actualizar en una sola pasada `AGENTS.md`, estado del agente de tests/QA, especificación de pruebas, manual de servicio, preguntas y snapshot.
- Marcar datos previos como históricos cuando se agregue un resultado más nuevo; mantener el historial en vez de reemplazar silenciosamente los resultados antiguos.
- Usar una tabla de seguimiento `requisito → pantalla → rol/alcance → test → resultado → pendiente` para distinguir código existente de cobertura faltante.

## Pendientes que necesitan decisiones

- No iniciar la pantalla de recuperación sin sucursales activas hasta definir datos, acciones, controles y confirmaciones.
- Resolver CAPTCHA, historial de contraseñas, desbloqueo privilegiado y matriz de `SYS_DISABLED_BEHAVIOR` antes de convertirlos en código o SQL.
- Mantener la integración restringida a `crm_service_test`; las pruebas de readiness se activan únicamente con `CRM_INTEGRATION_DATABASE=1` explícito.
