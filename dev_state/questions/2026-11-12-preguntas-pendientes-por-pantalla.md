# Preguntas pendientes por pantalla — CRM Servicio — 2026-11-12

## Estado

Documento de trabajo vigente para continuar las decisiones de CRM Servicio. Las decisiones aceptadas durante la sesión se consideran cerradas; las preguntas de este archivo requieren definición, validación de esquema o una tarea de implementación separada.

## Reglas comunes

- CRM Ventas permanece fuera de alcance.
- No se modifica código funcional, dependencias, configuraciones protegidas ni el dump SQL sin autorización específica.
- Las pantallas sin sesión válida utilizan una interfaz moderna e independiente con `CRM SERVICIOS` e imagen del CRM.
- La plantilla corporativa persistente se utiliza únicamente después de autenticación, autorización y selección válida de contexto.
- Los mensajes visibles utilizan códigos numéricos; los detalles técnicos permanecen en auditoría o logs seguros.

## 1. Login

- ¿Qué claves exactas de `SYS_CONFIG` controlarán el CAPTCHA y cuál será el umbral por intentos?
- ¿Qué mecanismo y estructura persistirá el historial de las últimas cinco contraseñas?
- ¿Cuál será el catálogo definitivo de códigos numéricos y su relación con el manual administrativo?
- ¿Qué procedimiento administrativo exacto y qué confirmación se exigirán para desbloquear manualmente una cuenta privilegiada pausada tras fallar la reautenticación?

## 2. Cambio obligatorio de contraseña

- ¿La contraseña temporal se entregará por email, por pantalla administrativa o mediante otro canal autorizado?
- ¿Qué estructura aprobada almacenará el historial de contraseñas sin guardar valores en texto plano?
- ¿Qué mensaje y código se mostrarán cuando la contraseña esté vencida o pendiente de cambio?

## 3. Selección de sucursal

- ¿Qué controles adicionales se exigirán antes de rehabilitar una sucursal desde el contexto global?
- ¿Qué información mínima se mostrará al `GLOBAL_ADMIN` en el modo de recuperación?

## 4. Dashboard y plantilla corporativa

- ¿Cuál será la matriz final de `módulo → tabla → acción → permiso → alcance`?
- ¿Qué tablas y columnas podrán mostrarse en la vista consolidada para cada módulo?
- ¿Qué actualizaciones se consideran válidas desde la vista consolidada sin seleccionar una sucursal concreta?
- ¿Qué datos dinámicos ocuparán cada zona de `specs/plantilla_corporativa.html` en Laravel?

## 5. Usuarios

- ¿Cuál será la matriz definitiva de campos editables por rol y por estado `DISABLED`?
- ¿Qué flujo exacto se usará para administrar un usuario con `USER_DISABLED = '2'`?
- ¿Qué confirmaciones y reautenticaciones se exigirán para modificar roles, alcance, grupos o estados?
- ¿Qué email y tarea se generarán al deshabilitar un usuario con sesiones activas?

## 6. Grupos y permisos

- ¿Cómo se representará el alcance global en `SYS_GROUP_PERMISSIONS` sin depender de `BRANCH_ID = 0` persistido?
- ¿Qué recursos y acciones iniciales se cargarán para cada grupo de CRM Servicio?
- ¿Qué confirmación se exigirá para cambiar un permiso `ALLOW` a `DENY` o viceversa?

## 7. Auditoría

- ¿Cuál será el límite máximo de filas y el formato definitivo de exportación CSV?
- ¿Qué campos podrán visualizarse por cada rol sin exponer información sensible?
- ¿Qué política de retención y resolución se aplicará a los eventos de auditoría?

## 8. Errores y seguridad

- ¿Qué otros códigos numéricos se incorporarán al catálogo y al manual administrativo? Los códigos aprobados son `00001` para credenciales inválidas y `0002` para ausencia de sucursales activas.
- ¿Qué eventos se registrarán simultáneamente en `SYS_AUDIT_LOGS` y `SYS_ERRORLOG`?
- ¿Qué política final se aplicará si la detección de cambio de IP ocurre detrás de una configuración de proxy futura?
- ¿Qué plantilla moderna se utilizará para errores públicos, errores autenticados y logout?

## 9. Estados `DISABLED`

- ¿Qué tablas adicionales se incorporarán a `SYS_DISABLED_BEHAVIOR` después de validar su semántica?
- ¿Cómo se validará que una columna configurada exista y acepte los estados previstos?
- ¿Qué operación exacta podrá realizar `GLOBAL_ADMIN` sobre cada recurso en estado `2`?
- ¿Cómo se auditarán los cambios de estado y las confirmaciones explícitas?

## 10. Instalador, backups y restauración

- ¿Cómo se verificará `SYS_DISABLED_BEHAVIOR` durante la instalación sin aplicar DDL automático?
- ¿Cuál será la matriz de pantallas modernas del instalador y sus códigos de error?
- ¿Qué pruebas de restauración se ejecutarán contra la base temporal y cómo se limpiará sin afectar datos reales?
- ¿Qué pruebas de backup deben completarse antes de considerar habilitado el dashboard administrativo?

## Próximo orden recomendado

1. Resolver el procedimiento de desbloqueo manual de la pausa privilegiada.
2. Completar el catálogo de códigos y el manual administrativo.
3. Definir el historial de contraseñas y validar el esquema existente sin cambios SQL no autorizados.
4. Definir la matriz por tabla y módulo para la vista consolidada.
5. Completar pruebas focalizadas de acceso y sesión antes de considerar aprobada la etapa.

## Decisiones resueltas — 2026-11-12

- Credenciales inválidas muestran el código `00001` con mensaje genérico. La ausencia de sucursales activas mantiene el mensaje aprobado `Error 0002, indique este error al administrador del sistema`.
- El cambio de IP invalida la sesión y exige reautenticación de la misma identidad vinculada en servidor.
- Si falla la contraseña en esa reautenticación, la cuenta se pausa hasta revisión manual únicamente si su rol actual es `GLOBAL_ADMIN` o `BRANCH_ADMIN`. El mero cambio de IP no pausa cuentas.
- Se encola una tarea de seguridad y un email pendiente para cada `GLOBAL_ADMIN` habilitado con dirección válida. El envío efectivo depende del procesador de emails.
- Sin sucursales activas, solo `GLOBAL_ADMIN` de alcance global puede usar el modo de recuperación. `BACKUP_OPERATOR` conserva su acceso a Backup Global Completo.
- La aplicación nueva Laravel usa Argon2id para contraseñas nuevas y `password_verify()` para verificarlas, preservando hashes heredados. La regla general de `PASSWORD_DEFAULT` queda para PHP legado hasta que se autorice su migración.
- La pausa manual no define todavía el procedimiento exacto ni la confirmación necesaria para desbloquear la cuenta. Ese detalle permanece pendiente.
