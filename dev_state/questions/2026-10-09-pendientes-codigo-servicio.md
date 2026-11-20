# Preguntas pendientes de implementación: CRM Servicio

Estas preguntas quedaron abiertas después de actualizar la documentación y el código. No autorizan cambios SQL ni cambios de alcance.

1. `src/config/session.php` contiene `crm_touch_access()`, que actualiza `SERVICE_UACCESS`, pero esa tabla no forma parte del esquema vigente revisado. ¿Debe crearse mediante una migración futura, reemplazarse por otra tabla común o retirarse?

2. Pregunta reemplazada el 2026-11-03: la autorización se resuelve mediante las tablas RBAC normalizadas y no depende de claves de cifrado por sucursal.

3. Para `GLOBAL_ADMIN`, `GLOBAL_USER` y otros roles globales, ¿la vista consolidada debe ser el destino inicial del login o debe mostrarse siempre una pantalla explícita de selección con la opción consolidada?

4. `BACKUP_OPERATOR` debe acceder directamente al backup global y no ver otros menús. ¿Se implementará como una ruta/controlador exclusivo antes de completar la navegación común?

5. ¿Cuál es el primer flujo funcional de `CRM Servicio` que debe implementarse: clientes, órdenes, stock, estados, textos o configuración?

6. Las relaciones SQL pendientes de árboles y facturas continúan pausadas. ¿Qué reglas `ON DELETE` y `ON UPDATE` deben aplicarse antes de preparar una migración?

7. `sys_save_debug()` ya exige `BRANCH_ID`, pero no existen llamadas activas actualizadas en todos los módulos. ¿Debe incorporarse una biblioteca central de autorización/auditoría antes de crear los primeros módulos de Servicio?
