# Preguntas pendientes: paletas individuales y accesibilidad

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


Fecha: 2026-11-03  
Alcance: CRM Servicio

## Decisiones ya resueltas

1. La preferencia individual se guarda en `SYS_USERS.PALETTE_ACTIVE VARCHAR(30) DEFAULT NULL`.
2. La habilitación global se controla con `SYS_CONFIG.CONFIG_ID = 'PALETTE_USER_CHANGE'`.
3. `SYS_CONFIG.PALETTE_DEFAULT` es la paleta global de respaldo.
4. La preferencia individual solo afecta la presentación del usuario actual.
5. No se crea una tabla paralela de preferencias.
6. `SYS_USERS.PALETTE_USER_CHANGE` existe en el dump, pero no se utiliza hasta definir su semántica.

## Preguntas pendientes con propuesta

### 1. ¿Quién puede cambiar su paleta individual?

Propuesta: cualquier usuario habilitado podrá elegir una paleta aprobada cuando `SYS_CONFIG.PALETTE_USER_CHANGE = 1`. La selección se validará en el servidor y no otorgará permisos adicionales.

### 2. ¿Qué precedencia tendrá la paleta individual?

Propuesta: si la preferencia individual es válida y la política global está habilitada, se utilizará `SYS_USERS.PALETTE_ACTIVE`; en cualquier otro caso se utilizará `PALETTE_DEFAULT`. La preferencia individual no se aplicará a usuarios deshabilitados.

### 3. ¿Qué valores se aceptarán en `SYS_USERS.PALETTE_ACTIVE`?

Propuesta: únicamente identificadores del catálogo aprobado. Se rechazarán valores libres, nombres desconocidos, códigos hexadecimales y CSS personalizado. La longitud máxima vigente del campo es 30 caracteres.

### 4. ¿La selección individual se aplicará inmediatamente?

Propuesta: sí, después de guardar una selección válida se aplicará en la sesión actual sin cerrar sesión. Las demás sesiones del mismo usuario la utilizarán al recargar o en su siguiente respuesta, sin invalidar sesiones.

### 5. ¿Se auditarán los cambios de paleta individual?

Propuesta: sí. Registrar en `SYS_AUDIT_LOGS` el usuario, paleta anterior, paleta nueva, fecha UTC, sucursal activa y resultado. No registrar contraseñas, tokens ni contenido de recursos visuales.

### 6. ¿Se habilitará una paleta de accesibilidad?

**Resuelta y aprobada:** se agrega `PALETTE_HIGH_CONTRAST` al catálogo aprobado como paleta independiente de `PALETTE_GRAPHITE`. La variante seleccionada es `temp/alto6.html`, con verde oscuro, texto violeta claro sobre las áreas verdes, superficies claras, amarillo de resaltado, foco visible y estados acompañados por texto o iconos.

### 7. ¿Cómo se almacenarán las definiciones de colores de las paletas?

**Resuelta y aprobada:** guardar cada definición como JSON validado en `SYS_CONFIG.CONTENT`, utilizando una clave por paleta (`PALETTE_BLUE`, `PALETTE_GRAPHITE`, `PALETTE_HIGH_CONTRAST`, etc.). `PALETTE_DEFAULT` guardará el identificador activo y `SYS_USERS.PALETTE_ACTIVE` guardará únicamente la selección individual. El JSON deberá contener todos los roles semánticos, superar las validaciones de estructura y contraste y no permitir CSS, HTML ni valores ejecutables. Si falta o es inválido, se utilizará `PALETTE_BLUE`.

### 8. ¿Se deben auditar los cambios de paleta individual?

**Pendiente de aprobación.** Propuesta: registrar en `SYS_AUDIT_LOGS` el usuario, paleta anterior, paleta nueva, fecha UTC, sucursal activa y resultado, sin registrar credenciales, tokens ni contenido binario de imágenes.

### 9. ¿Se debe confirmar la estructura visual en la base remota?

**Pendiente técnico.** Propuesta: consultar la estructura real de `SYS_USERS`, `SYS_CONFIG` y `GLO_BRANCHES` en una conexión de desarrollo; confirmar `PALETTE_ACTIVE`, `PALETTE_DEFAULT`, `PALETTE_USER_CHANGE`, `BCH_COUNTRY`, `BCH_TIMEZONE` y la eventual ausencia de `BCH_LANGUAGE`. No se ejecutará DDL sin autorización SQL separada.

## Restricciones

- No modificar `database/computacioncom_crm.sql` sin autorización SQL específica.
- No utilizar `SYS_USERS.PALETTE_USER_CHANGE` hasta definir su semántica mediante una decisión separada.
- No permitir CSS, imágenes o colores personalizados introducidos por usuarios.
- La configuración visual continúa siendo global; la preferencia individual solo cambia la presentación del usuario.
