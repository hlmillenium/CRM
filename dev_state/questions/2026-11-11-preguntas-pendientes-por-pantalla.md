# Preguntas pendientes por pantalla — CRM Servicio — 2026-11-11

Este documento consolida las preguntas que deben resolverse antes de cerrar el primer flujo visual. No autoriza cambios SQL, migraciones ni modificaciones de archivos protegidos.

## Acceso/login

- ¿Cuál será el diseño visual definitivo y qué logo/imagen se mostrarán?
- ¿Se mantendrán mensajes completamente genéricos para usuario inexistente, contraseña incorrecta, bloqueo y usuario deshabilitado?
- ¿Se incluirá recuperación de contraseña en el MVP o quedará para una etapa posterior?
- ¿Qué texto y acción verá el usuario cuando no existan sucursales activas?

## Cambio obligatorio de contraseña

- ¿Se solicitará la contraseña actual cuando `REQUIERES_PSW_CHANGE = '1'`?
- ¿Se implementará historial para impedir reutilización?
- ¿Se enviará una notificación luego del cambio?
- ¿Qué política se aplicará a usuarios con email inválido?

## Selección de sucursal

- ¿La vista consolidada se ofrecerá como primera opción o después de las sucursales reales?
- ¿Se mostrará la zona horaria activa en la pantalla y en el encabezado?
- ¿Se permitirá cambiar de sucursal sin cerrar sesión?
- ¿Qué operaciones quedarán visibles pero bloqueadas para `BRANCH_ID = 0`?

## Dashboard y navegación

- ¿Qué módulos iniciales se mostrarán por rol, grupo y permiso efectivo?
- ¿Qué pantalla se mostrará sin permisos efectivos?
- ¿Qué información aparecerá en el dashboard global y en el de una sucursal?

## Usuarios, grupos y sesiones

- ¿Qué acciones requerirán reautenticación?
- ¿Cómo se mostrarán las sesiones activas antes de deshabilitar una cuenta?
- ¿Qué texto tendrá la doble confirmación para cerrar sesiones anteriores?
- ¿Cómo se notificará una contraseña temporal sin incluirla en logs?

## Auditoría, errores e informes

- ¿Qué eventos se verán en la pantalla de auditoría?
- ¿Qué roles podrán consultar `SYS_AUDIT_LOGS` y `SYS_ERRORLOG`?
- ¿Cuál será la conexión independiente para registrar rollbacks?
- ¿Se requiere exportación CSV/PDF en el MVP?

## Pruebas y entrega

- ¿Quién aprobará la matriz final de autenticación, RBAC, sucursales, sesiones y auditoría?
- ¿Qué herramienta E2E se adoptará: Laravel Dusk, Playwright u otra?
- ¿Cuál será la copia oficial de desarrollo para pruebas de restauración?
