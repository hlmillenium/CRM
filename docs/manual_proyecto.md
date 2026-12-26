# Índice de manuales de CRM

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


## Directiva vigente — 2026-11-17

Las descripciones anteriores con fechas se conservan como historial. La arquitectura objetivo incluye CRM Ventas, CRM Servicio y Administración Central. Ventas no está excluido permanentemente; cada etapa de implementación requiere alcance y autorización expresos. El login común de Ventas y Service decide el acceso por roles: entra directamente si hay permiso para un solo módulo, ofrece selector si hay varios, y deniega si no hay ninguno. Cambiar de módulo requiere autenticarse otra vez; las sesiones de módulos son independientes. Administración Central conserva autenticación y sesión propias.

## Estado del instalador y rutas — 2026-12-25

- El instalador1 es un único `instalador.php` que reside en `<raíz pública>/instalador.php`; la entrada pública versionada de instalador2 es `<raíz pública>/releases/<versión>/instalador2/installer.php`. Todos los componentes públicos se instalan bajo la misma `<raíz pública>` sin moverlos, con versiones en `releases/<versión>/`.
- `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`) es el mapa único: `home` privado, `config_dir`, `storage_dir`, `routes.public_root`, `routes.public_url_path`, `releases` y `active_release`. Instalador1 confirma raíz pública y URL en Rutas y permisos; instalador2 y Laravel leen el mapa y Laravel recibe las rutas como constantes (`CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT`, etc.).
- Instalador1 ya no tiene paso de base de datos ni `db_reviewed.json` y no emite `installer1_handoff` al cerrar fase 1; se compila con `scripts/compilar_instalador1.php` (versión de `version.json` en `CRM_INSTALL1_VERSION`) y enlaza a la URL versionada de instalador2. Instalador2 implementa localmente el paso 0 con clave privada, sesión propia y bloqueo persistente.
- `WWW/instalador1/instalador.php` implementa localmente el mapa `V2`, la confirmación de rutas y el enlace versionado. `WWW/instalador2/releases/0.0.2/` implementa localmente la lectura/validación de `CRM_INSTALL_HOME_V2`, el completado atómico de `storage_dir`/`releases`/`active_release` y el diagnóstico/seguridad por mapa; las entradas públicas/Laravel, la alineación del empaquetado, el bloqueo HTTP de archivos internos, el wizard y las pruebas en hosting están pendientes. El contrato completo está en el [Manual de instalación](manual_instalacion.md) y en [estructura de directorios](estructura_directorios_crm.md).
- El estado documental histórico siguiente se conserva como antecedente y no prevalece sobre esta actualización.

## Organización documental

CRM mantiene manuales separados para cada producto:

- [Manual de proyecto de CRM Servicio](crm_service_manual_proyecto.md).
- [Manual de proyecto de CRM Ventas](crm_ventas_manual_proyecto.md).
- [Manual de configuración común](manual_configuracion_comun.md).

Los manuales específicos describen reglas, procesos, menús y responsabilidades propias de cada CRM. El manual común describe únicamente capacidades compartidas y no reemplaza las reglas particulares de cada producto.

## Alcance vigente

La arquitectura objetivo comprende CRM Ventas, CRM Servicio y Administración Central, con identidad compartida entre Ventas y Service y sesiones independientes por módulo. El alcance de implementación se aprueba por etapa; esta directiva no autoriza por sí sola cambios de código, SQL o despliegue.

Las áreas técnicas compartidas se documentan en:

- [Manual de instalación](manual_instalacion.md).
- [Manual de mantenimiento](manual_mantenimiento.md).
- [Manual del operador de backup](manual_operador_backup.md).
- [Requisitos para proxy inverso](requisitos_proxy.md).

## Regla de mantenimiento

Cuando una función sea común a ambos CRM, debe documentarse una sola vez en el manual común. Cuando una función tenga diferencias de negocio, permisos, tablas o menús, cada manual de producto debe describir su propia variante y enlazar la parte común correspondiente.

Las decisiones SQL pendientes se conservan en `dev_state/questions/`. No se modifica `database/computacioncom_crm.sql` sin la autorización exacta `ACTUALIZAR SQL`.

## Estado técnico 2026-10-27

Estado histórico del 2026-10-27: la base Laravel existía en src/laravel/ y los módulos de negocio aún no estaban terminados. Para el estado vigente, consultar el snapshot del 2026-11-17; las secciones históricas no definen el alcance actual.

## Estado histórico de acceso y sesión 2026-11-12

La etapa de Acceso y sesión tiene implementación parcial. Las pruebas registradas aprobaron 20 pruebas/167 aserciones en la suite focalizada y, por separado, 1 prueba/12 aserciones para logout autenticado. La prueba Livewire de redirección tras el cambio obligatorio de contraseña sigue pendiente de resolución; por ello, el login y la sesión no se consideran terminados. Ver el estado detallado en `specs/spec_pruebas_crm_servicio.md` y `docs/crm_service_manual_proyecto.md`.
## Estado documental 2026-10-28

## Estado consolidado 2026-10-30

Se aprobaron las reglas referenciales `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`, el cuestionario de proxy del instalador, la configuración posterior del proxy exclusiva de `GLOBAL_ADMIN`, la propuesta `SYS_USERS.PASSWORD_CHANGED_AT` y el uso de Vite/npm para generar assets preempaquetados. Las decisiones SQL siguen sin ejecutarse; `database/cambios7.sql` contiene las verificaciones preparatorias.

La imagen corporativa y la configuración de paletas quedan definidas para CRM Servicio. Esta actualización no autoriza ejecución SQL, cambios de base ni modificación de código; las propuestas SQL permanecen separadas para revisión.

## Estado de sesión 2026-11-04

Este registro describe el estado de aquel día. El alcance y el estado más recientes se consolidan en el snapshot del 2026-11-17.

## Actualización de contexto general — 2026-11-12

- Registro histórico del 2026-11-12: el alcance activo entonces se limitaba a Servicio; la arquitectura objetivo vigente incluye Ventas y Administración Central.
- Las decisiones de esta sesión se encuentran en el snapshot `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_12a.md`.
- Las preguntas vigentes por pantalla se encuentran en `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md`.

## Estado histórico de Acceso y sesión — 2026-11-13

El cambio obligatorio de contraseña quedó cubierto por una prueba Livewire de ruta real. La suite de siete archivos aprobó 35 tests y 417 assertions; readiness de integración se omitió al requerir `CRM_INTEGRATION_DATABASE=1`. La cobertura nueva incluye login, RBAC, sucursales, vista consolidada, cambio de IP, pausa privilegiada y tareas/emails pendientes. Las pruebas no acreditan entrega SMTP ni aceptación para producción.

La recuperación interactiva cuando no hay sucursales activas sigue pendiente de decisiones sobre datos, acciones y confirmaciones. Las preguntas vigentes por pantalla están en `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md`; el snapshot actual está en `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_13_FIN.md`.


## Estado actual de Acceso y sesión — 2026-11-24

El login inicial de CRM Servicio está en el release activo `0.0.2`, accesible mediante `home/crm/current`. La pantalla permite mostrar/ocultar contraseña y desactiva el botón durante la autenticación. La suite focalizada de autenticación y flujos Livewire pasó con 14 tests y 214 assertions. Falta la aceptación manual del navegador y la validación integral antes de considerar cerrada esta etapa. Ver `specs/spec_pruebas_crm_servicio.md` y `snapshots/snapshot_contexto_tecnico_2026_11_24_FIN.md`.

## Índice de continuidad — 2026-11-27

Para acceso y estado general consultar `snapshots/snapshot_contexto_tecnico_2026_11_24_FIN.md`; para SQL consultar `dev_state/snapshots/snapshot_crm_sql_2026_11_25FIN.md` como referencia parcial; para roles, tareas y seguimiento consultar `specs/spec_roles_responsabilidad_tareas_2026-11-27.md`. Los snapshots anteriores se conservan como historia. El estado del servidor no fue verificado por esta actualización.
