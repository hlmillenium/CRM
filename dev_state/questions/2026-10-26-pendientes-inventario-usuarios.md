# Preguntas pendientes — Inventario, usuarios y recuperación

Fecha: 2026-10-26
Alcance: CRM Servicio

Estas preguntas permanecen abiertas después de actualizar `AGENTS.md`, `docs/`, `agents/`, `skills/`, `specs/` y `dev_state/manuals/`. No deben resolverse mediante suposiciones.

## 1. Política exacta de contraseñas

¿Cuáles son las funciones y valores exactos del criterio estricto de contraseña?

Debe definirse como mínimo:

- longitud mínima y máxima;
- cantidad mínima de mayúsculas;
- cantidad mínima de minúsculas;
- cantidad mínima de números;
- cantidad mínima de caracteres especiales;
- caracteres permitidos o prohibidos;
- si se prohíben datos derivados de `LOGIN_ID`, nombre o email;
- si existe historial de contraseñas reutilizadas.

## 2. Acceso de emergencia cuando ambos GLOBAL_ADMIN olvidan sus claves

Debe definirse el mecanismo técnico exacto para utilizar un código de recuperación cuando ninguno de los dos administradores puede iniciar sesión:

- rutina CLI, pantalla temporal protegida o procedimiento de instalación;
- cómo se identifica al `GLOBAL_ADMIN` que será recuperado;
- qué validación adicional exige el código;
- cómo se limita la cantidad de intentos;
- cómo se registra la recuperación sin guardar el código original.

## 3. Migración de movimientos existentes

Antes de ejecutar `database/cambios.sql` debe confirmarse:

- si `GLO_STK_ITEMS_MOV` fue eliminada y recreada o si conserva movimientos históricos;
- cómo se completará `MOV_REQUEST_ID` para movimientos anteriores;
- cómo se resolverá `USERS_ID` para movimientos históricos que no tengan usuario;
- si se conserva el nombre anterior `USER_ID` durante una etapa de compatibilidad;
- si existen datos que violen `QUANTITY > 0`, `IN_OUT`, `MOV_TYPE` o las referencias obligatorias.

## 4. Referencias comerciales

Debe definirse el catálogo de valores de `REFERENCE_TYPE` y las tablas/documentos válidos para `REFERENCE_ID` en:

- compras;
- ventas;
- devoluciones;
- reparaciones.

También debe confirmarse si esas referencias tendrán claves foráneas específicas o si se validarán exclusivamente desde PHP.

## 5. Recuperación y mínimo de administradores

Debe definirse cómo se verifica que una recuperación de emergencia no deje menos de dos `GLOBAL_ADMIN` habilitados, especialmente cuando se recupera la primera cuenta y la segunda todavía no puede iniciar sesión.

## 6. Umbral de SESSION_VERSION

Debe confirmarse la expresión SQL definitiva para el umbral del 90% de `BIGINT UNSIGNED` y la operación atómica de reinicio durante login, incluyendo el comportamiento ante dos logins concurrentes.

## 7. Esquema instalado versus dump

Debe compararse el esquema instalado de `computacioncom_crm` con `database/computacioncom_crm.sql` y `database/cambios.sql` antes de ejecutar cualquier migración. La comparación debe incluir columnas, índices, claves foráneas, checks, triggers y datos huérfanos.



## Actualización 2026-11-20 — Compras e ingreso de stock

### Pendiente de negocio — Destinatarios de discrepancias remito/factura

Regla acordada: el stock refleja la cantidad recibida por remito; ante una diferencia con la factura se genera una tarea y un email para resolverla, y el costo promedio se actualiza usando cantidad y precio facturados.

**Pregunta pendiente (no requiere agregar campos al stock):** ¿a quién se asigna la tarea y quién recibe el email?

A. A los destinatarios de Compras configurados para la división.
B. Al responsable de la sucursal donde se recibió la mercadería.
C. A Compras y al responsable de esa sucursal.
D. Otra: especificar.

Esta decisión se resolverá al diseñar el flujo de Compras e ingreso de stock.


### Pendiente de negocio — Permisos para ajustes de inventario físico

Regla acordada: según los permisos del usuario, una diferencia de conteo puede confirmarse con un ajuste directo o requerir aprobación de otra persona. El ajuste aprobado genera su movimiento de stock con motivo y auditoría.

**Pregunta pendiente (no requiere agregar campos al stock):** ¿qué permisos y asignaciones determinan cuándo se permite el ajuste directo y cuándo se exige una segunda aprobación?

A. Definir permisos RBAC distintos para registrar y aprobar ajustes.
B. Resolverlo mediante una matriz de roles/permisos por sucursal.
C. Exigir segunda aprobación según el tamaño de la diferencia, además de los permisos del usuario.
D. Otra: especificar.


## Actualización 2026-11-20 — Ajustes de pedidos y devoluciones

### Pendiente de negocio — Ajuste de pedidos con entrega parcial

Debe existir un mecanismo para que un supervisor ajuste las cantidades pendientes del pedido/reserva después de una entrega parcial. Quedan por definir el permiso requerido, el alcance del ajuste, la justificación y la auditoría. La cantidad ya entregada no debe suponerse modificable.

### Pendiente de diseño — Devoluciones y productos defectuosos

La política de devolución y tratamiento de devoluciones se definirá antes de su implementación. El relevamiento deberá determinar:

- un campo/estado que refleje la situación de revisión de la devolución;
- un campo/estado para identificar productos defectuosos, definir su comportamiento y permitir listarlos;
- las transiciones permitidas desde recepción y revisión hacia stock disponible, producto defectuoso, vencido o descarte;
- las operaciones permitidas sobre cada estado.

Regla indicada: `SCRAP` es definitivo y solo permite una salida para descarte. Queda pendiente reconciliarla con la indicación anterior de que un producto en `SCRAP` que vence sigue el tratamiento de vencidos y sale de `SCRAP`. No asumir ninguna transición hasta resolverlo.

No se asignan nombres ni tipos de campos en esta etapa. No se implementa la política hasta completar estas definiciones y su revisión de esquema.
