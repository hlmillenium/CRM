# Snapshot de Contexto Técnico CRM — 2026-11-17 FIN

## Objetivo

Actualizar las directivas y documentación pendiente con base en los documentos vigentes entregados por el usuario; registrar las preguntas e ideas abiertas; inspeccionar src/ y sus dependencias en modo de solo lectura; y dejar un snapshot verificable sin modificar código protegido ni mover archivos.

## Estado actual

- La arquitectura objetivo comprende CRM Ventas, CRM Servicio y Administración Central.
- Ventas y Service comparten identidad y login inicial. El acceso se determina por permisos: entrada directa a un único módulo autorizado, selector cuando hay varios y denegación si no hay ninguno. Cambiar de módulo exige autenticación nueva; las sesiones son independientes. Administración Central mantiene autenticación y sesión propias.
- La línea base técnica contiene PHP heredado bajo src/ y una aplicación Laravel de CRM Servicio bajo src/laravel/. El login inicial de Service ya existe; la evolución del login común queda como implementación futura.
- El inventario de solo lectura observó directorios legacy en src/ y la estructura Laravel app, bootstrap, config, database, public, resources, routes, storage, tests y vendor. composer.json declara PHP >= 8.3, Laravel ^13.0, Livewire ^4.0 y PHPUnit ^12.0. No se instalaron ni actualizaron dependencias.
- La estructura objetivo separa aplicación privada y releases de home/public_html. El plan físico sigue pendiente de aprobación; no se movió ningún archivo y no se inspeccionó ni modificó un hosting real.
- La topología de hosting/proxy no está verificada. El desarrollo local puede operar sin proxy.
- La inspección previa del repositorio indicó que .env y .env_prod están versionados. No se leyeron ni divulgaron sus valores; su tratamiento quedó anotado como pendiente.
- El estado histórico más reciente de pruebas registrado en documentos anteriores indica 35 tests y 417 assertions aprobados en una suite focalizada el 2026-11-13. No se repitieron en esta tarea y no se consideran prueba del estado actual.

## Archivos modificados o creados

Documentación y directivas actualizadas durante esta continuidad:

- AGENTS.md
- src/laravel/readme.md
- agents/agente_codigo_tests.md
- agents/agente_ejecutor_qa.md
- agents/agente_programador_php_laravel.md
- agents/desarrollo_notas_importantes.md
- agents/protocolo_aprobacion_agentes.md
- docs/crm_service_manual_proyecto.md
- docs/crm_ventas_manual_proyecto.md
- docs/manual_configuracion_comun.md
- docs/manual_instalacion.md
- docs/manual_proyecto.md
- docs/requisitos_proxy.md
- docs/plan_reorganizacion_directorios.md
- dev_state/manuals/notas_de_desarrollo.md
- dev_state/manuals/roles.md
- specs/spec_pruebas_crm_servicio.md
- specs/spec_rutina_instalacion.md
- skills/crm-identificadores/SKILL.md
- skills/crm-installer/SKILL.md
- skills/crm-tests-etapa/SKILL.md

Archivos nuevos de estado:

- dev_state/questions/2026-11-17-preguntas-pendientes.md
- dev_state/improvements/2026-11-17-mejoras-continuidad-y-reorganizacion.md
- snapshots/snapshot_contexto_tecnico_2026_11_17_FIN.md

No se modificó dev_state/manuals/diccionario_terminos.md. Las preguntas, mejoras y snapshots históricos no se reescribieron.

## Decisiones vigentes

- Se distingue arquitectura objetivo de implementación existente.
- CRM Ventas forma parte del objetivo; no queda excluido permanentemente, aunque cada etapa necesita aprobación.
- El proxy y HTTPS directo son opciones de diseño; la topología de producción debe verificarse antes de elegir.
- En despliegue, solo archivos que requieran HTTP irán bajo public_html; Laravel, vendor, configuración, secretos y almacenamiento quedan privados.
- Los documentos con fechas anteriores se conservan como historial y no prevalecen sobre las directivas vigentes del 2026-11-17.

## Problemas y riesgos pendientes

- El plan de reorganización todavía no tiene aprobación. No se movieron archivos.
- La relación definitiva entre home/crm/app/Modules, releases, current y public_html debe confirmarse en el mapeo previo al movimiento.
- Faltan datos del hosting: home real, DocumentRoot, soporte de symlinks, permisos, runtime y proxy.
- El proyecto define MariaDB como objetivo; el entorno local previo registró MySQL 8.0.46. La compatibilidad de integración requiere decisión y validación autorizada.
- La existencia de archivos de entorno versionados requiere revisión de credenciales y posible rotación coordinada. No se muestran secretos.
- La implementación de CRM Ventas, login unificado y módulos compartidos está pendiente de etapas con autorización específica.
- Varias preguntas históricas de acceso/recuperación requieren revalidación contra la documentación vigente antes de usarse.

## Pruebas y verificaciones realizadas

- No se ejecutaron pruebas PHPUnit, pruebas Laravel, pruebas E2E, PHP lint, migraciones ni verificaciones de base en esta tarea.
- Se realizó inspección de solo lectura de archivos de directivas, manuales, especificaciones, la estructura de src/ y composer.json.
- Se ejecutó git diff --check al final de los cambios documentales y pasó sin errores de whitespace.
- No hubo conexiones a producción, hosting, GitHub remoto ni servicios externos.

## Pendientes

1. Recibir aprobación del plan docs/plan_reorganizacion_directorios.md o una versión corregida.
2. Si se aprueba, completar un inventario archivo por archivo y mapeo origen/destino antes de cualquier movimiento.
3. Obtener datos verificables del hosting antes de diseñar despliegue.
4. Preparar una lista concreta de cambios src/dependencias y solicitar autorización específica antes de modificar código.
5. Resolver el tratamiento de credenciales versionadas mediante procedimiento revisable y autorizado.
6. Definir el motor/base de integración objetivo y revalidar preguntas históricas.
7. Programar pruebas solo cuando exista autorización expresa.

## Próximo paso

Esperar respuesta del usuario sobre el plan concreto de reorganización. Si responde OK, iniciar por el inventario y mapeo detallado; no mover hasta resolver destinos ambiguos y colisiones. Si propone cambios, actualizar el plan primero.

## Restricciones y autorizaciones

Autorizado en esta tarea: lectura de documentación e inventario técnico, actualizaciones Markdown, registro de preguntas/mejoras y creación de este snapshot.

No autorizado o expresamente restringido: modificar PHP u otro código de src/, dependencias/lockfiles, SQL/dumps, .env, vendor, public_html existente, bases de datos, GitHub remoto, hosting o producción; mover, borrar o sobrescribir archivos; ejecutar pruebas no solicitadas. Los cambios de código y dependencias requieren autorización específica previa. La aprobación del plan es necesaria antes de la reorganización física.
