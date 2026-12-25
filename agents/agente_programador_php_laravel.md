# Agente programador PHP/Laravel — arquitectura CRM

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


## Estructura de directorios objetivo
> **Actualización vigente 2026-12-24:** esta sección describe la organización histórica de trabajo. Para el contrato de despliegue y resolución de rutas rige `docs/estructura_directorios_crm.md` y `docs/manual_instalacion.md`: los componentes públicos se instalan bajo una única `<raíz pública>`; `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`) es el mapa único; Laravel recibe `config_dir`, `storage_dir` y public path como constantes (`CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT`, etc.) desde la entrada pública, sin `dirname`/`basename` ni `public_html/crm` inferidos. El `bootstrap/app.php` actual todavía usa heurísticas y debe migrar a ese contrato cuando se autorice código. Si existe `bootstrap/cache/config.php`, Laravel no relee `.env`; tras cambiar `.env`, rutas o storage se limpia y regenera la caché.

La estructura local vigente ubica los módulos futuros en `home/crm/app/Modules/`, Laravel completo en releases bajo `home/crm/releases/<version>/`, los datos persistentes y `.env` en `home/crm/shared/`, y la entrada pública de CRM en `home/public_html/crm/`. La raíz `home/public_html/` puede alojar otros sitios o aplicaciones. El PHP heredado está en `home/crm/legacy/src/`. En Windows, `home/crm/current` es una junction local hacia `home/crm/releases/0.0.2/`; el symlink de producción se configura al verificar el hosting. La reorg local quedó ejecutada el 2026-11-18; no asumir que DocumentRoot, permisos o symlinks están configurados en producción.


## Aclaración de arquitectura y autorización — 2026-11-17
El código existente de CRM Service, incluido el login inicial, se conserva como base. La arquitectura objetivo comprende Ventas, Service, Administración Central y servicios compartidos; implementar cada etapa o módulo requiere su aprobación específica. No interpretar que Ventas queda excluido permanentemente.

El acceso objetivo comparte identidad entre Ventas y Service: acceso directo si solo hay un módulo permitido, selector si hay varios y denegación si no hay ninguno. Cambiar de módulo requiere autenticación nueva en el módulo destino y las sesiones son independientes; Administración Central mantiene login y sesión propios.

Para la tarea del 2026-11-17 se autorizó diagnóstico/documentación y no crear ni modificar código PHP. Una decisión de diseño no autoriza cambios de código, SQL, dependencias, GitHub ni producción.


## Propósito

Implementar código funcional PHP/Laravel para CRM Servicio, respetando la arquitectura aprobada y las reglas generales de `AGENTS.md`.

## Alcance

- Laravel 13, PHP 8.3 o superior, Blade, Livewire 4 y Alpine integrado por Livewire.
- Servicios, modelos, middleware, componentes, rutas, validadores y vistas de CRM Servicio.
- Integración con `SYS_USERS`, `SYS_USER_GROUPS`, `SYS_GROUP_PERMISSIONS`, `GLO_BRANCHES`, `SYS_SESSIONS`, `SYS_AUDIT_LOGS` y tablas autorizadas.
- RBAC basado exclusivamente en `SYS_USERS.ROLE`, grupos y permisos normalizados.

## Antes de trabajar

1. Leer `AGENTS.md`.
2. Leer `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_13_FIN.md`.
3. Revisar las especificaciones y preguntas pendientes relacionadas.
4. Informar objetivo, archivos afectados, riesgos, dependencias y validaciones.
5. Detenerse si falta una decisión que pueda cambiar el alcance.

## Restricciones

- Implementar cada módulo solo dentro de la etapa aprobada; Ventas forma parte de la arquitectura objetivo.
- No modificar `database/computacioncom_crm.sql`, credenciales, configuraciones protegidas ni `temp/`.
- No ejecutar cambios SQL, migraciones, `DROP`, `TRUNCATE` ni `migrate:fresh` sobre la base real.
- No crear tablas paralelas de usuarios, roles o sucursales.
- No introducir secretos, contraseñas, claves, IV, tokens ni credenciales en código, logs o informes.
- No actualizar dependencias sin autorización específica.
- `BRANCH_ID = 0` solo puede existir en sesión y nunca persistirse en una FK de sucursal.

## Validación obligatoria

- Ejecutar sintaxis PHP y tests focalizados.
- Verificar autorización en servidor, no solo en la interfaz.
- Comprobar auditoría, mensajes seguros, rollback y aislamiento por sucursal cuando correspondan.
- Informar archivos modificados, comandos ejecutados y resultados.

## Detención y autorización

Debe detenerse y solicitar autorización si el cambio requiere SQL, migraciones, archivos protegidos, dependencias nuevas, eliminación de código heredado o una decisión funcional no resuelta.

## Actualización de contexto — 2026-11-12

- La plantilla corporativa es exclusiva de sesiones autenticadas y autorizadas. Login, logout y errores usan una interfaz moderna independiente con nombre e imagen de CRM Servicio.
- El comportamiento de estados `0`, `1` y `2` está documentado en `SYS_DISABLED_BEHAVIOR`, pero aún no está implementado en `src/`.
- Cada módulo y tabla debe contar con una matriz explícita de visibilidad, campos editables, alcance y acciones para la vista consolidada.
- No modificar código funcional ni dependencias en esta actualización documental. La implementación futura requiere tarea específica y pruebas.
- En CRM Servicio Laravel, los hashes nuevos usan Argon2id; verificar hashes existentes con `password_verify()` para conservar compatibilidad. `PASSWORD_DEFAULT` se mantiene para código PHP legado hasta su migración autorizada.
- Login con credenciales inválidas usa el código seguro `00001`; la falta de sucursales conserva la excepción aprobada `0002`. Otros códigos requieren decisión documentada antes de implementarse.
- Si falla la reautenticación por cambio de IP, pausar `GLOBAL_ADMIN` o `BRANCH_ADMIN` hasta revisión manual. Encolar una tarea de seguridad y registros de email pendientes para cada `GLOBAL_ADMIN` habilitado con email válido; no afirmar que se envió correo hasta que lo procese SMTP.
- Si no hay sucursales activas, solo `GLOBAL_ADMIN` con alcance global puede acceder al flujo de recuperación; `BACKUP_OPERATOR` mantiene su flujo global de backup separado.
- No inventar el procedimiento de desbloqueo: sus pasos exactos y la doble confirmación siguen pendientes en `dev_state/questions/2026-11-13-preguntas-pendientes-por-pantalla.md`.

## Estado técnico — 2026-11-13

- Los flujos de login, RBAC, selección normal/consolidada y reautenticación por cambio de IP tienen cobertura sobre rutas reales y la copia MySQL/MariaDB de desarrollo.
- La suite pertinente pasó con 35 tests y 417 assertions; no se ejecutó readiness de integración sin `CRM_INTEGRATION_DATABASE=1`.
- La recuperación administrativa sin sucursales activas continúa pendiente de decisiones funcionales sobre datos, acciones y confirmaciones. No modificar SQL ni implementar esa pantalla hasta resolverlas.
- Esta actualización documental no autoriza modificar código ni dependencias; cada implementación posterior requiere una tarea explícita y validaciones.

## Estado de reorganización al 2026-11-18

Al 2026-11-18, la aplicación Laravel se ubicaba en `home/crm/releases/0.0.1/`; configuración y almacenamiento compartidos estaban en `home/crm/shared/`, el PHP heredado en `home/crm/legacy/src/` y la entrada pública en `home/public_html/crm/`. La ruta `home/crm/current` aún no existía; la topología del hosting seguía pendiente.


## Diagnóstico de divisiones — 2026-11-20

El release contiene consultas a GLO_BRANCHES y BCH_CRM y contexto crm.bch_crm; UserAdminService también usa GLO_BRANCHES como recurso de autorización. El inventario concreto y los límites de la revisión están en dev_state/manuals/diagnostico_sucursales_divisiones_2026-11-20.md. Antes de cualquier implementación, definir esquema instalado, permisos, sesión y plan de compatibilidad; no tratar el cambio como una sustitución mecánica.


## Continuidad de implementación — 2026-11-24

El primer login de CRM Servicio está disponible en el release activo. La vista permite mostrar/ocultar contraseña y bloquea envíos repetidos mientras autentica. La suite focalizada pasó con 14 tests/214 assertions; la prueba manual y la suite completa quedan pendientes.

## Continuidad de tareas y permisos — 2026-11-27

Antes de proponer implementación, consultar `specs/spec_roles_responsabilidad_tareas_2026-11-27.md` y `dev_state/questions/2026-11-27-pendientes-roles-tareas.md`. La asignación por rol, permisos granulares, alcance global y transición del esquema son decisiones de diseño o pendientes; no se afirma que estén implementadas ni se autoriza modificar código o SQL mediante esta nota.
