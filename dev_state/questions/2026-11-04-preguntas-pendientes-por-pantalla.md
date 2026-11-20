# Preguntas pendientes por pantalla — CRM Servicio — 2026-11-04

Este documento consolida preguntas que deben resolverse antes de considerar operativo el flujo Laravel. No autoriza cambios SQL ni modificaciones de archivos protegidos.

## 1. Login

- ¿Se debe registrar cada intento fallido de autenticación en `SYS_AUDIT_LOGS` y además crear una tarea para administradores, o solo auditar el bloqueo?
- ¿Cuál es la política final para usuarios existentes con `PASSWORD_CHANGED_AT = NULL`: cambio obligatorio inmediato o ventana de gracia?
- ¿Se habilitará verificación de contraseñas comprometidas mediante una lista local antes del primer uso real?
- ¿Qué mensaje y proceso administrativo se utilizará para desbloquear `AUTH_ADMIN_LOCKED = '1'`?

## 2. Cambio de contraseña

- ¿La reautenticación debe exigir también la contraseña actual para usuarios forzados por vencimiento?
- ¿Se requiere historial de contraseñas para impedir reutilización?
- ¿La actualización debe notificar por email al usuario y a los administradores?

## 3. Selección de sucursal

- Cuando no existan sucursales activas, ¿qué pantalla administrativa mínima podrá usar `GLOBAL_ADMIN` para habilitar una sucursal?
- ¿La vista consolidada debe incluir sucursales deshabilitadas en listados históricos?
- ¿Debe mostrarse siempre la zona horaria de la sucursal en el selector y en el encabezado?

## 4. Usuarios

- ¿La modificación de rol debe requerir reautenticación del `GLOBAL_ADMIN`?
- ¿Debe exigirse doble confirmación antes de cerrar sesiones activas al deshabilitar un usuario?
- ¿Cómo se notificará al usuario cuando se le asigne una contraseña temporal?
- ¿Qué campos administrativos podrán visualizarse después de la reautenticación de un administrador?

## 5. Grupos

- ¿La rehabilitación de un grupo con conflicto de `GROUP_CODE` debe ofrecer edición inmediata o mantenerlo deshabilitado?
- ¿Se deben conservar versiones históricas de cada cambio de permisos?
- ¿Qué recursos iniciales y permisos mínimos tendrá el grupo de los dos `GLOBAL_ADMIN` sembrados?

## 6. Permisos

- ¿Se permitirá `RESOURCE = '*'` y `ACTION = '*'` en grupos distintos de `GLOBAL_ADMIN`?
- ¿Cómo se resolverá un `DENY` global frente a un `ALLOW` específico por sucursal?
- ¿Se aceptarán condiciones JSON en `CONDITIONS_JSON` en la primera versión o quedarán deshabilitadas?

## 7. Sesiones simultáneas

- ¿Se mantiene la política aprobada de una hora de actividad para considerar una sesión activa?
- ¿Qué destinatarios concretos recibirán las notificaciones de reemplazo de sesión?
- ¿La confirmación doble se implementará como dos requests separados o como confirmación y reautenticación?

## 8. Auditoría y errores

- ¿La auditoría debe usar un único `AUDIT_REQUEST_ID` compartido por toda la operación y sus emails?
- ¿Qué conexión independiente se utilizará para registrar un `ROLLBACK` si la conexión principal falló?
- ¿Se requiere una pantalla de consulta de `SYS_AUDIT_LOGS` y `SYS_ERRORLOG` en este sprint?

## 9. Instalador

- ¿Se autoriza implementar el wizard Laravel ahora que existe la base de autenticación?
- ¿Cuál será el criterio final para bloquear el instalador después de la verificación?
- ¿Se ejecutará la prueba de restauración automática en cada instalación de desarrollo?

## 10. Verificación de entrega

- ¿Qué copia de desarrollo de MariaDB se utilizará para las pruebas funcionales?
- ¿Se autoriza crear una base temporal de restauración y con qué nombre?
- ¿Quién aprobará la prueba final de login, RBAC, sucursales, sesiones, auditoría y reversión?
