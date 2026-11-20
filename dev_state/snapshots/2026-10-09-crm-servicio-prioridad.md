# Snapshot de Contexto Técnico: prioridad CRM Servicio

**Fecha:** 2026-10-09
**Proyecto:** CRM Servicio
**Versión oficial:** 0.0.1

## Estado actual

- El proyecto contempla dos módulos: `CRM Servicio` y `CRM Ventas`.
- Ambos módulos compartirán funciones comunes del núcleo.
- Las reglas de negocio y la lógica específica permanecerán separadas por módulo.
- El desarrollo activo queda limitado a `CRM Servicio`.
- No se debe avanzar con la lógica de `CRM Ventas` hasta nueva autorización.

## Prioridad de trabajo

- Se pausa la implementación de cambios directamente en la base de datos SQL.
- No se debe modificar ni ejecutar `database/c8220_crm.sql` por esta prioridad.
- Las preguntas pendientes se registran en `dev_state/questions/`.
- Las sugerencias y mejoras se registran en `dev_state/improvements/`.
- Los snapshots y decisiones de contexto se registran en `dev_state/snapshots/`.

## Estado SQL pendiente

Las posibles relaciones adicionales detectadas en `database/c8220_crm.sql` quedan como asuntos pendientes de análisis, sin aplicar cambios:

- Relaciones entre artículos y árboles de stock.
- Relaciones entre detalles y cabeceras de facturas.
- Clave primaria de `SERVICE_INVS_RECORDS`.
- Reglas `ON DELETE` y `ON UPDATE` para las relaciones pendientes.

## Próximo alcance autorizado

Continuar el análisis, diseño y desarrollo del módulo `CRM Servicio`, usando elementos comunes solo cuando no introduzcan lógica de `CRM Ventas`. Las decisiones nuevas deben registrarse en los archivos de estado correspondientes.

## Cambios de código realizados

- El ABM de usuarios fue alineado con `SYS_USERS`.
- `LOGIN_ID`, `USR_EMAIL`, `BRANCH_ID` y `PRIVILEGES` se gestionan desde el código.
- Los privilegios se validan como JSON y se cifran con AES-256-CBC.
- Se eliminó del código el uso funcional de nombres y campos administrativos legados.
- Se corrigieron las rutas públicas del módulo de usuarios.
- El login global dejó de intentar persistir `BRANCH_ID = 0` en `SERVICE_SYS_LOGS`.
- Todos los PHP fueron comprobados con `php -l` sin errores de sintaxis.

## Pendientes no aplicados

- Adaptar `sys_save_debug()` al séptimo parámetro obligatorio `BRANCH_ID` y revisar sus llamadas cuando se implemente la auditoría común.
- Implementar los módulos funcionales propios de `CRM Servicio` todavía no definidos en una especificación ejecutable.
- No se modificó ni ejecutó SQL.

## Actualización documental y de dependencias

- Se actualizaron `AGENTS.md`, `agents/`, `skills/`, `specs/` y `docs/` para reflejar el foco en `CRM Servicio` y la pausa SQL.
- `sys_save_debug()` ahora exige y persiste `BRANCH_ID`; la biblioteca ya no inicia sesiones ni redirige por su cuenta.
- El dashboard y el menú consultan `SYS_USERS.PRIVILEGES` para identificar administración; ya no dependen de `es_administrador` en sesión.
- La vista consolidada (`BRANCH_ID = 0`) no intenta ejecutar la verificación de backup por sucursal mientras no exista el flujo global.
- Se registraron preguntas de implementación y propuestas de mejora en `dev_state/questions/` y `dev_state/improvements/`.

## Validación

- Todos los archivos PHP pasan `php -l`.
- `git diff --check` no informa errores de formato.
- No se ejecutaron consultas contra MySQL.
