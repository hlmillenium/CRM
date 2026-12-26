# Preguntas pendientes por pantalla — CRM Servicio — 2026-11-13

## Estado y alcance

Este listado consolida las preguntas que siguen abiertas tras la validación de acceso y sesión del 2026-11-13. Reemplaza a los listados anteriores (2026-11-04, 2026-11-10, 2026-11-11 y 2026-11-12), retirados el 2026-12-26, y pasa a ser la referencia actual. CRM Ventas permanece fuera de alcance.

No se modifica código funcional, dependencias, SQL ni archivos protegidos mediante este documento. La recuperación administrativa sin sucursales activas requiere respuestas antes de implementar la pantalla.

## 1. Login

- ¿Qué claves de configuración controlarán CAPTCHA y cuál será el umbral por intentos?
- ¿Qué códigos numéricos adicionales se aprobarán, además de `00001` para credenciales inválidas y `0002` para ausencia de sucursales?
- ¿Qué código y mensaje visible corresponderán a contraseña vencida, cambio obligatorio y bloqueo administrativo?
- ¿Qué canal entregará contraseñas temporales a los usuarios?

## 2. Cambio y recuperación de contraseña

- ¿Qué estructura existente o propuesta conservará el historial de las últimas cinco contraseñas? Requiere validar esquema y autorización antes de cualquier SQL.
- ¿Qué procedimiento y doble confirmación se exigirán para desbloquear una cuenta privilegiada pausada después de fallar la reautenticación?
- ¿Quién podrá iniciar y confirmar el desbloqueo, y qué evento se auditará?

## 3. Selección de sucursal y recuperación

- Cuando no haya sucursales activas, ¿qué información mínima mostrará el modo de recuperación a `GLOBAL_ADMIN` global?
- ¿Qué campos y controles se exigirán para crear o rehabilitar una sucursal en ese modo?
- ¿Qué confirmaciones se requieren antes de rehabilitarla y cómo se comprobará que no exista otra HQ para `BCH_CRM = 2`?
- ¿Qué acciones podrá hacer `GLOBAL_ADMIN` en recuperación antes de seleccionar una sucursal activa?
- Se mantiene `BACKUP_OPERATOR` en su flujo global de backup, sin acceso implícito a administración de sucursales.

## 4. Dashboard, vista consolidada y plantilla

- ¿Cuál es la matriz final `módulo → tabla → columnas → acción → permiso → alcance`?
- ¿Qué tablas y columnas pueden listarse o actualizarse desde la vista consolidada y qué validaciones de escritura se aplicarán por cada tabla?
- ¿Qué valores dinámicos ocupan las zonas de la plantilla corporativa en Laravel?

## 5. Usuarios, grupos y sesiones

- ¿Cuál será la matriz de campos editables por rol y estado `DISABLED`?
- ¿Qué flujo exacto se utilizará para administrar un usuario o recurso con `DISABLED = 2`?
- ¿Qué recursos y acciones iniciales tendrán los grupos de CRM Servicio?
- ¿Cómo se configurarán y probarán sesiones simultáneas, notificaciones y cierre de sesiones anteriores?

## 6. Auditoría, errores y seguridad

- ¿Qué eventos se registrarán simultáneamente en `SYS_AUDIT_LOGS` y `SYS_ERRORLOG`?
- ¿Qué campos se podrán consultar/exportar por rol y cuál será el límite de filas y formato final?
- ¿Qué política de retención y resolución se aplicará a auditoría y errores?
- ¿Qué política se usará para detectar IP cuando se habilite una topología proxy futura? El modo actual es HTTPS directo sin proxy.

## 7. `SYS_DISABLED_BEHAVIOR`

- ¿Qué tablas adicionales se incorporarán después de validar semántica y columnas?
- ¿Qué operación exacta podrá realizar `GLOBAL_ADMIN` sobre cada recurso en estado `2`?
- ¿Cómo se registrarán la confirmación y la auditoría para cada cambio de estado?

## 8. Instalador, SMTP, backups y restauración

- ¿Qué datos de `SYS_DISABLED_BEHAVIOR` debe verificar el instalador, sin DDL automático?
- ¿Qué códigos y pantallas de error tendrá el instalador?
- ¿Qué base temporal se usará para restauración y cómo se limpiará sin afectar datos reales?
- ¿Qué pruebas de backup, restauración, SMTP y reversión serán criterio de aceptación?

## Decisiones y validaciones ya cerradas

- Login inválido usa mensaje genérico `00001`; ausencia de sucursales activas usa `Error 0002, indique este error al administrador del sistema`.
- La contraseña nueva usa Argon2id en Laravel y `password_verify()` conserva compatibilidad con hashes existentes.
- Un cambio de IP invalida la sesión y vincula la reautenticación a la identidad original del servidor. El fallo pausa únicamente `GLOBAL_ADMIN` o `BRANCH_ADMIN` y encola tarea/email `PENDING` para cada `GLOBAL_ADMIN` habilitado con correo válido.
- El envío efectivo SMTP no forma parte de esa comprobación; `PENDING` no significa enviado.
- La prueba E2E validó login, RBAC/sucursal, selección consolidada en sesión, rechazo de sucursal no autorizada y flujo de cambio de IP.

## Próximos pasos

1. Resolver las preguntas de recuperación de sucursal antes de crear esa pantalla.
2. Aprobar el procedimiento de desbloqueo privilegiado y los códigos restantes.
3. Definir la matriz por tabla para vista consolidada y `SYS_DISABLED_BEHAVIOR`.
4. Resolver CAPTCHA e historial de contraseñas, incluyendo validación de esquema si aplica.
5. Completar las pruebas de integración, sesiones simultáneas, instalador, SMTP, backups y restauración en una copia autorizada.
