# Preguntas pendientes por pantalla de CRM Servicio

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


Fecha: 2026-10-29  
Alcance: CRM Servicio sobre Laravel 13, Blade, Livewire 4 y Alpine.js

Este listado organiza las decisiones abiertas por pantalla o fase funcional. No autoriza por sí mismo cambios de código, migraciones, ejecución de SQL ni modificación del dump protegido.

## 1. Pantalla de prevuelo y entorno

1. ¿Cuál es la lista concreta de proxies inversos confiables y sus direcciones IP o rangos?
2. ¿Qué validaciones finales de entorno deben bloquear el avance además de HTTPS, PHP, extensiones, zona horaria y variables de conexión?

## 2. Pantalla de dependencias y assets

3. ¿Se autoriza configurar Vite/npm para generar los assets propios preempaquetados?
4. ¿Qué conjunto exacto de dependencias y versiones debe quedar validado antes del empaquetado final, incluyendo PHPMailer?

## 3. Pantalla de conexión y esquema de base de datos

5. ¿Qué campo o estructura persistente aprobada se utilizará para `PASSWORD_CHANGED_AT` y el vencimiento de contraseñas?
6. ¿Qué reglas `ON DELETE` y `ON UPDATE` tendrán las claves foráneas aún no resueltas?
7. ¿Cómo se validarán `CONTENT_TYPE`, `GLO_TABLES`, `GLO_BRANCH_TABLES` y `BCH_ID`? **Resuelta parcialmente:** la propuesta está documentada en `specs/spec_configuration_tables_validation.md`; queda pendiente definir la precisión y escala de cada clave `DECIMAL`.
8. ¿Cómo se migrarán o compatibilizarán los movimientos históricos con `MOV_REQUEST_ID`, `USERS_ID`, `QUANTITY`, `IN_OUT` y `MOV_TYPE`?
9. ¿Qué valores válidos tendrá `REFERENCE_TYPE` y qué tablas o documentos podrán utilizarse como `REFERENCE_ID`?
10. ¿Debe realizarse una comparación formal entre el esquema instalado y el dump protegido, incluyendo columnas, índices, claves foráneas, checks, triggers y registros huérfanos?
11. ¿Cuál es el estado y la autorización separada de `cambios5.sql` antes de considerar cualquier ejecución?

## 4. Pantalla de sucursal principal y catálogo de sucursales

12. ¿La unicidad de `BCH_HQ = 1` se aplicará a todos los valores de `BCH_CRM` o únicamente a `BCH_CRM = 2`?
13. ¿Qué tipo y nombre tendrá el campo de zona horaria en `GLO_BRANCHES`?
14. ¿Se mantienen referencias históricas a `BCH_ENTITY` que deban corregirse a `BCH_CRM` en código o documentación?
15. ¿Cómo se resolverán las migraciones de datos históricos de stock al cambiar o verificar la sucursal de servicio?

## 5. Pantalla de criptografía y configuración protegida

16. Pregunta reemplazada el 2026-11-03: la autorización vigente no requiere descifrar datos de permisos.
17. ¿Qué comportamiento tendrá la rotación de claves sobre contraseñas SMTP, privilegios y demás valores cifrados ya almacenados?

## 6. Pantalla de configuración visual

18. **Resuelta:** el cambio de paleta se aplicará inmediatamente después de guardar una configuración válida.
19. **Resuelta parcialmente:** se aprobaron los formatos PNG/JPEG/WebP, límites de tamaño, dimensiones, relaciones de aspecto, validación MIME/contenido, reprocesamiento y conservación del recurso anterior ante error. Quedan pendientes el nombre del archivo y la ubicación de almacenamiento.

## 7. Pantalla de administradores globales y usuarios

20. ¿Cuál será el procedimiento aprobado si ambos `GLOBAL_ADMIN` olvidan sus contraseñas: CLI, pantalla temporal protegida u otro mecanismo?
21. ¿Qué roles podrán desbloquear un usuario después del bloqueo administrativo?
22. ¿Qué reautenticación adicional y qué auditoría se exigirán para el desbloqueo administrativo?
23. ¿Qué estructura concreta se utilizará para registrar intentos fallidos, bloqueos de 15 y 30 minutos y el bloqueo administrativo?

## 8. Pantalla de selección de sucursal y sesión

24. ¿Los usuarios globales ingresarán inicialmente a la vista consolidada o deberán elegirla explícitamente?
25. ¿Se confirma que el cambio de sucursal queda fuera de la sesión activa y exige cerrar sesión e iniciar sesión nuevamente?
26. ¿Qué pruebas específicas validarán pestañas o ventanas del mismo perfil, perfiles separados, cambio de IP y revalidación por inactividad?

## 9. Pantalla de SMTP y notificaciones

27. ¿Qué destinatario o grupo recibirá los emails de prueba durante la instalación?
28. ¿Qué URL pública exacta se utilizará para el enlace de `Resolución de problemas` en los mensajes enviados?

## 10. Pantalla de backup global y restauración

29. ¿Cuál será el comportamiento exacto de la restauración de prueba en la base temporal cuando el administrador la autorice?
30. ¿Qué comprobaciones mínimas marcarán como válida cada parte de un backup global antes de permitir su descarga o restauración?
31. ¿Qué procedimiento se utilizará para restaurar por separado el `Conjunto 1 - Datos`, el `Conjunto 2 - Código` o ambos?
32. ¿Qué mecanismo externo conservará la clave maestra independiente de recuperación?

## 11. Pantalla de purga y mantenimiento anual

33. ¿Qué formato y ubicación final tendrá el `PURGE_BACKUP` antes de solicitar la confirmación de eliminación?
34. ¿Qué registros de ejecución anual impedirán duplicar la purga y cómo se verificará la retención de cinco días?
35. ¿Qué procedimiento seguirá el administrador cuando falle la eliminación automática de un backup vencido?

## 12. Pantalla de verificación final y cierre del instalador

36. ¿Cuál será el conjunto mínimo definitivo de pruebas de autenticación, RBAC, sucursales, sesiones, auditoría, seguridad, responsive, SMTP y reversión?
37. ¿Qué marca persistente bloqueará el wizard y qué operación administrativa explícita permitirá reabrir una fase individual?
38. ¿Qué información debe incluir el resumen final sin secretos y qué información debe excluirse obligatoriamente?

## 13. Pantalla inicial del CRM y primer módulo operativo

39. ¿Cuál será el primer módulo funcional: clientes, órdenes, stock, estados, textos o configuración?
40. ¿`BACKUP_OPERATOR` tendrá una ruta y controlador exclusivos antes de la navegación común?
41. ¿Se implementará primero una biblioteca central de autorización, auditoría y validación de sucursal antes de los módulos de negocio?

## Decisiones ya consolidadas que no deben reabrirse

- La autorización proviene exclusivamente de `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`.
- La clave AES y el IV son globales; no dependen de la sucursal.
- `SYS_SESSIONS` es la tabla definitiva de sesiones Laravel.
- `BRANCH_ID = 0` existe únicamente en sesión para la vista consolidada.
- `PALETTE_ACTIVE` individual se guarda en `SYS_USERS`; la paleta global se obtiene de `SYS_CONFIG.PALETTE_DEFAULT`.
- La selección automática se aplica cuando existe una sola sucursal autorizada.
- `CRM Ventas` permanece fuera de alcance.

## Restricciones vigentes

- `database/computacioncom_crm.sql`, `src/config/manual_config.php` y `src/config/credenciales_mysql.php` permanecen protegidos.
- No se ejecutan migraciones ni SQL sin autorización específica.
- Las decisiones SQL pendientes se documentan en `dev_state/questions/`.
