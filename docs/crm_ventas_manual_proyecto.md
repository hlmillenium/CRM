# Manual de proyecto de CRM Ventas

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> **Estado documental vigente — 2026-11-17:** CRM Ventas forma parte de la arquitectura objetivo junto con CRM Servicio y Administración Central. Su implementación se organiza por etapas aprobadas; este manual no autoriza cambios de código, SQL o despliegue por sí solo.

## Propósito

`CRM Ventas` tendrá reglas de negocio, menús, permisos, tablas y procesos propios. No debe asumirse que una función de `CRM Servicio` puede copiarse sin revisión.

## Acceso entre CRM Ventas y CRM Servicio

Ventas y Service comparten identidad y punto inicial de autenticación. Tras validar credenciales, el sistema habilita directamente el único módulo autorizado o solicita elegir si hay más de uno; sin permisos no concede acceso. Cada módulo conserva su sesión independiente y el cambio de uno a otro exige autenticación en el módulo destino. Administración Central tiene login y sesión separados.

## Componentes compartidos

Las capacidades comunes se documentan en [manual_configuracion_comun.md](manual_configuracion_comun.md). Esto incluye, cuando corresponda:

- usuarios, roles y autorización;
- sucursales y selección de entidad;
- configuración general;
- seguridad, sesiones y CSRF;
- SMTP y notificaciones;
- backups globales y mantenimiento;
- instalación y proxy inverso.

El manual común no concede permisos ni define tablas específicas de Ventas.

## Separación por entidad

Las sucursales se separan mediante `GLO_BRANCHES.BCH_CRM`:

- `1`: `CRM Ventas`.
- `2`: `CRM Servicio`.

Una vista global debe seleccionar la entidad antes de consultar y nunca debe mezclar datos de ambos productos.

## Reglas para futuras especificaciones

Antes de implementar `CRM Ventas` se deberá documentar, como mínimo:

1. Menús y operaciones propios.
2. Tablas `SALES_` y relaciones referenciales.
3. Roles y permisos específicos.
4. Flujos de instalación, mantenimiento y backup que difieran de Servicio.
5. Diferencias de informes, zona horaria, auditoría y retención.

Hasta recibir autorización explícita para desarrollar Ventas, las decisiones nuevas deben permanecer en documentación o en `dev_state/questions/`, sin cambios de código ni SQL.

