# Snapshot de Contexto Técnico — 2026-10-29 FIN

## Objetivo

Continuar CRM Servicio sobre Laravel 13, Blade, Livewire 4 y Alpine.js, conservando la base y sus datos, con RBAC desde `SYS_USERS.PRIVILEGES`, control por sucursal, auditoría en `SYS_AUDIT_LOGS` y plantilla corporativa configurable.

## Decisiones confirmadas en la sesión

### Paletas

- La preferencia individual se guarda en `SYS_USERS.PALETTE_ACTIVE` cuando `PALETTE_USER_CHANGE = 1`.
- La configuración global se obtiene mediante `SYS_CONFIG.CONFIG_ID = 'PALETTE_DEFAULT'` y `SYS_CONFIG.CONTENT`.
- No existe una variable ni clave `SYS_CONFIG.PALETTE_ACTIVE`.

### Base, sesiones y auditoría

- El desarrollo utiliza la base actual y conserva sus datos; no se reinicializa.
- `SYS_SESSIONS` es la tabla definitiva para sesiones Laravel y `user_id` es compatible con `SYS_USERS.USERS_ID`.
- Los accesos y rechazos de login se registran en `SYS_AUDIT_LOGS`.
- `SERVICE_SYS_LOGS` no se utiliza. `SALES_SYS_LOGS` fue eliminada físicamente por el usuario de la base de desarrollo.
- Con una sola sucursal activa autorizada, se selecciona automáticamente y se guarda en sesión.

### Contraseñas y recuperación

- Las contraseñas tienen entre 12 y 128 caracteres, con mayúscula, minúscula, número y carácter especial; no pueden contener datos identificables del usuario ni ser comunes o comprometidas.
- La vigencia es de 365 días y se debe forzar el cambio al vencer.
- Después de 5 intentos fallidos consecutivos se bloquea la autenticación durante 15 minutos. Una nueva serie de 5 fallos genera 30 minutos de bloqueo y luego bloqueo administrativo sin reinicio automático. No existe una etapa de 60 minutos. El contador se reinicia únicamente con login exitoso o desbloqueo administrativo aprobado y auditado.
- Las claves de recuperación son exclusivas de los `GLOBAL_ADMIN`.
- Los usuarios comunes son recuperados por `GLOBAL_ADMIN` o `BRANCH_ADMIN` autorizado mediante contraseña temporal almacenada con hash en `SYS_USERS`, `REQUIERES_PSW_CHANGE = '1'` y aumento de `SESSION_VERSION`.
- Un `GLOBAL_ADMIN` puede modificar contraseñas comunes, pero no la contraseña de otro `GLOBAL_ADMIN`.
- Deben existir siempre dos `GLOBAL_ADMIN` habilitados.
- La invariante se verifica dentro de una transacción con bloqueo pesimista de las filas candidatas, conteo anterior y simulación posterior. Se rechaza cualquier operación que deje menos de dos administradores globales habilitados y se auditan los conteos y el motivo.
- `SESSION_VERSION` utiliza el umbral `16602069666353396454`. El login ejecuta un compare-and-set a `1`; los cambios de seguridad usan `CASE` para continuar en `2`. Las consultas son preparadas y nunca escriben `0` ni permiten overflow.
- Los eventos relacionados con olvido o intento de cambio entre administradores globales notifican al `GERENTE GLOBAL` con el asunto y cuerpo definidos en `AGENTS.md`.
- Se aprobó `KEY_BACKUP`, independiente de `GLOBAL_BACKUP` y `PURGE_BACKUP`: un `GLOBAL_ADMIN` reautenticado recibe una clave externa aleatoria de 32 bytes, mostrada una sola vez por HTTPS, no almacenada ni enviada por email. La pérdida de esa clave hace irrecuperable el paquete cifrado.
- Se retira el uso de `SERVICE_UACCESS`; no será fuente de autorización ni se creará una tabla equivalente. `SYS_USERS.PRIVILEGES` es la única fuente válida.

## Pendientes de diseño

- Definir un campo o estructura persistente para `PASSWORD_CHANGED_AT` o equivalente; `SYS_USERS` no contiene actualmente la fecha del último cambio.
- Implementar la progresión de bloqueo aprobada y el desbloqueo administrativo auditado.
- Decisión incorporada: la nueva paleta se aplica inmediatamente después de guardar una configuración válida.
- Definir validaciones exactas de MIME, tamaño, dimensiones y contenido para logo e imagen.

## Restricciones vigentes

- `database/computacioncom_crm.sql`, `src/config/manual_config.php` y `src/config/credenciales_mysql.php` permanecen protegidos.
- No se ejecutan migraciones ni SQL sin autorización específica.
- CRM Ventas continúa fuera del alcance de implementación.
- No se realizaron cambios de código en `src/`.
