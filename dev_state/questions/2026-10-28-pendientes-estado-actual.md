# Preguntas pendientes del estado actual de CRM

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


Fecha de apertura: 2026-10-28
Última actualización: 2026-10-29
Alcance: CRM Servicio

Estas preguntas no autorizan por sí mismas cambios SQL, despliegue ni modificaciones de código. Las respuestas confirmadas en la sesión del 2026-10-29 se registran abajo.

## Respuestas confirmadas el 2026-10-29

### Paletas

- La elección individual se guarda en `SYS_USERS.PALETTE_ACTIVE` cuando `SYS_CONFIG.CONFIG_ID = 'PALETTE_USER_CHANGE'` tiene valor `1`.
- El dump protegido revisado define `SYS_USERS.PALETTE_ACTIVE VARCHAR(30) DEFAULT NULL`.
- `SYS_CONFIG.PALETTE_USER_CHANGE` es el control global que habilita o prohíbe la selección individual; inicialmente permanece en `0`.
- `SYS_USERS.PALETTE_USER_CHANGE CHAR(1)` también existe en el dump, pero su semántica individual no está aprobada y no se utilizará por ahora.
- No existe `SYS_CONFIG.PALETTE_ACTIVE`.
- La paleta global se obtiene buscando `SYS_CONFIG.CONFIG_ID = 'PALETTE_DEFAULT'` y utilizando `SYS_CONFIG.CONTENT` como valor.

### Login, sesiones y auditoría

- `SYS_SESSIONS` es la tabla definitiva de sesiones Laravel y `SYS_SESSIONS.user_id` es compatible con `SYS_USERS.USERS_ID`.
- La primera prueba del login se hará en el entorno de desarrollo actual, conservando todos los datos existentes.
- Los accesos y rechazos del login se registrarán en `SYS_AUDIT_LOGS`; no se utilizará `SERVICE_SYS_LOGS`.
- `SALES_SYS_LOGS` fue eliminada físicamente por el usuario en la base de desarrollo. El dump protegido no se modifica.
- Con una sola sucursal activa autorizada, la selección se realizará automáticamente y se guardará en sesión.

### Contraseñas y recuperación

- Las contraseñas tendrán entre 12 y 128 caracteres, con mayúscula, minúscula, número y carácter especial; no podrán contener datos identificables del usuario ni ser comunes o comprometidas.
- La contraseña tendrá vigencia de 365 días.
- Después de 5 intentos fallidos consecutivos se bloqueará la autenticación durante 15 minutos. Una nueva serie de 5 fallos provocará un bloqueo de 30 minutos y luego bloqueo administrativo sin reinicio automático. No existe una etapa de 60 minutos.
- Las claves de recuperación son exclusivas de los `GLOBAL_ADMIN`.
- Los usuarios comunes serán recuperados por un `GLOBAL_ADMIN` o `BRANCH_ADMIN` autorizado mediante una contraseña temporal guardada con hash en `SYS_USERS`, `REQUIERES_PSW_CHANGE = '1'` y aumento de `SESSION_VERSION`.
- Un `GLOBAL_ADMIN` puede modificar contraseñas comunes, pero no la contraseña de otro `GLOBAL_ADMIN`.
- Deben permanecer siempre dos `GLOBAL_ADMIN` habilitados.
- Los intentos de modificar la contraseña de otro `GLOBAL_ADMIN` y los olvidos de contraseña de un `GLOBAL_ADMIN` notifican al `GERENTE GLOBAL` con el asunto `COMPROBAR SEGURIDAD - ADMINISTRADOR [Nombre del Administrador]` y el cuerpo aprobado en `AGENTS.md`.

## Paletas e imagen corporativa

1. **Resuelta:** cuando `SYS_CONFIG.PALETTE_USER_CHANGE = 1`, la elección individual se almacena en `SYS_USERS.PALETTE_ACTIVE`; no se crea otra tabla ni otro campo.
2. Resuelta: la configuración global es `PALETTE_DEFAULT` en `SYS_CONFIG.CONTENT`.
3. **Resuelta:** el cambio de paleta debe aplicarse inmediatamente después de guardar una configuración válida.
4. ¿Qué validaciones de tipo, tamaño y formato se aplicarán a `COMPANY_________LOGO` y `SERVICE________IMAGE`?

## Login y sesiones Laravel

5. Resuelta: `SYS_SESSIONS` es definitiva y `user_id` es compatible con `SYS_USERS.USERS_ID`.
6. Resuelta: la prueba será en desarrollo, conservando los datos existentes.
7. Resuelta: el login se audita en `SYS_AUDIT_LOGS`; no se usa `SERVICE_SYS_LOGS`.
8. Resuelta: con una sola sucursal autorizada se omite la pantalla y se selecciona automáticamente.

## Seguridad y usuarios

10. Resuelta: política de 12–128 caracteres, clases obligatorias, vigencia anual y progresión de bloqueo de 15 minutos, 30 minutos y luego bloqueo administrativo; quedan documentadas las validaciones de datos derivados y contraseña comprometida.
11. Resuelta parcialmente: los códigos de recuperación son solo para `GLOBAL_ADMIN`; los usuarios comunes son recuperados por administradores autorizados mediante contraseña temporal.
12. Resuelta: toda operación debe iniciar una transacción, bloquear las filas candidatas, contar y simular el resultado; se rechaza si deja menos de dos `GLOBAL_ADMIN` habilitados y se auditan los conteos anterior y posterior.
13. Resuelta: usar el umbral `16602069666353396454`; login con compare-and-set a `1`, cambios de seguridad con `CASE` a `2`, consultas preparadas, sin `0` ni overflow.
14. Pregunta reemplazada el 2026-11-03: la autorización vigente utiliza las tablas RBAC normalizadas y no requiere descifrado.
15. Resuelta: se retira el uso de `SERVICE_UACCESS`. No será fuente de autorización ni se creará una tabla equivalente; la fuente vigente son `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`.

## Esquema y sucursales

16. ¿Se autoriza corregir las referencias `BCH_ENTITY` por `BCH_CRM` en código y SQL?
17. ¿La unicidad de HQ se aplicará a todos los valores de `BCH_CRM` o solo a `BCH_CRM = 2`?
18. ¿Qué tipo y nombre tendrá el campo de zona horaria en `GLO_BRANCHES`?
19. ¿Cómo se resolverán las migraciones de movimientos históricos de stock?
20. ¿Qué valores válidos tendrá `REFERENCE_TYPE` y cómo se validará `REFERENCE_ID`?
21. ¿Qué reglas `ON DELETE` y `ON UPDATE` tendrán las relaciones pendientes?
22. ¿Cómo se validarán `CONTENT_TYPE`, `GLO_TABLES`, `GLO_BRANCH_TABLES` y `BCH_ID`?

## Implementación y operación

23. ¿Cuál será el primer módulo funcional: clientes, órdenes, stock, estados, textos o configuración?
24. ¿`BACKUP_OPERATOR` tendrá una ruta/controlador exclusivo antes de la navegación común?
25. ¿La vista consolidada será el destino inicial para usuarios globales o se mostrará siempre una selección explícita?
26. ¿Se autoriza configurar Vite/npm para los assets?
27. ¿Se implementará primero una biblioteca central de autorización y auditoría?
28. ¿Cuál será la lista de proxies confiables y sus IP o rangos?

## Estado de autorización

- `CAMBIAR DIRECTIVAS` fue autorizado para esta actualización documental.
- Las modificaciones de código en `src/` y sus dependencias quedaron expresamente excluidas.
- `database/computacioncom_crm.sql` permanece protegido.
- La ampliación de configuración SQL posterior permanece pendiente de verificación y autorización separada.

## Pendientes que permanecen abiertos

- Definir el campo o estructura persistente para la fecha del último cambio de contraseña; `SYS_USERS` no lo contiene actualmente.
- Resuelto: después de 15 minutos se habilita nuevamente el acceso; después de una segunda serie de 5 fallos se aplican 30 minutos y luego bloqueo administrativo. El desbloqueo administrativo debe ser aprobado, auditado y reiniciar el contador.
- Resuelto: el cambio de paleta se aplica inmediatamente después de guardar una configuración válida.
- Definir validaciones exactas de MIME, tamaño, dimensiones y contenido para logo e imagen.

## Decisión aprobada adicional

- Se aprobó `KEY_BACKUP`, separado de `GLOBAL_BACKUP` y `PURGE_BACKUP`. Un `GLOBAL_ADMIN` reautenticado puede solicitarlo; CRM genera una clave externa de 32 bytes con `random_bytes(32)`, la muestra una sola vez por HTTPS, no la almacena ni envía por email y cifra con ella el paquete de claves. La pérdida de la clave vuelve irrecuperable el paquete.
