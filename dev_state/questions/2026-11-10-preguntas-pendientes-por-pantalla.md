# Preguntas pendientes por pantalla — CRM Servicio — 2026-11-10

Este listado complementa las preguntas anteriores y no autoriza cambios SQL ni modificaciones de archivos protegidos.

## Acceso

- ¿Qué diseño final tendrá la pantalla de acceso y qué recursos corporativos utilizará?
- ¿Qué mensaje seguro se mostrará para usuario inexistente, contraseña incorrecta, usuario deshabilitado y usuario bloqueado?
- ¿Se mostrará el estado de bloqueo o se mantendrá siempre un mensaje genérico?
- ¿La pantalla tendrá recuperación de contraseña en esta etapa?
- ¿Qué prueba manual aprobará el acceso antes de conectar la aplicación a una copia de desarrollo?

## Cambio de contraseña

- ¿Se exigirá la contraseña actual cuando el cambio sea obligatorio?
- ¿Se implementará historial para impedir reutilización?
- ¿Se enviará notificación por email después del cambio?
- ¿Qué política se aplicará si el email del usuario está vacío o es inválido?

## Selección de sucursal

- ¿Qué pantalla mínima utilizará `GLOBAL_ADMIN` si no existen sucursales activas?
- ¿La vista consolidada incluirá sucursales deshabilitadas para datos históricos?
- ¿Dónde se mostrará la zona horaria activa?
- ¿Se permitirá cambiar de sucursal sin cerrar sesión?

## Dashboard y navegación

- ¿Qué módulos iniciales aparecerán para cada combinación de rol, grupo y permiso?
- ¿Qué menú se mostrará cuando el usuario no tenga permisos efectivos?
- ¿Qué contenido visualizará `GLOBAL_ADMIN` en vista consolidada?
- ¿Cómo se informará una sucursal deshabilitada durante una sesión?

## Usuarios y grupos

- ¿La modificación de rol, alcance o permisos requiere reautenticación?
- ¿Cómo se notificará una contraseña temporal?
- ¿Se conservará historial de cambios de grupos y permisos?
- ¿Qué acción estará disponible al detectar que se intenta deshabilitar al último `GLOBAL_ADMIN`?

## Auditoría y errores

- ¿Qué eventos deben registrar simultáneamente `SYS_AUDIT_LOGS` y `SYS_ERRORLOG`?
- ¿Cuál será la conexión independiente para registrar un rollback?
- ¿Se implementará una pantalla de consulta de auditoría en esta etapa?
- ¿Qué roles podrán consultar errores y auditoría?

## Pruebas y entrega

- ¿Qué copia de desarrollo de MySQL/MariaDB será la base oficial de pruebas?
- ¿Se autoriza una base temporal para restauración y con qué nombre?
- ¿Qué herramienta se utilizará para E2E: Laravel Dusk, Playwright u otra?
- ¿Quién aprobará la matriz final de autenticación, RBAC, sucursales, sesiones, auditoría y reversión?
