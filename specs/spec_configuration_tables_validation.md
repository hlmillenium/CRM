# Validación de configuración, tablas de valores y sucursales

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


> Estado: respuesta documental para la pregunta 7 de las preguntas consolidadas. No autoriza cambios SQL ni modifica el dump protegido.

## `CONTENT_TYPE` y `CONTENT`

El backend debe aceptar únicamente estos valores normalizados en mayúsculas:

- `TEXT`: cadena UTF-8; no se interpreta como JSON.
- `JSON`: JSON válido, sin errores de sintaxis y con la estructura requerida por la clave de configuración.
- `INTEGER`: entero decimal con signo permitido únicamente cuando la definición de la clave lo autorice; no se aceptan decimales ni notación exponencial.
- `DECIMAL`: número decimal finito; la escala, precisión y rango deben validarse según la definición de la clave.
- `BOOLEAN`: únicamente `0` o `1` en almacenamiento; la interfaz puede utilizar controles booleanos.
- `DATE`: fecha estricta `YYYY-MM-DD` que además debe ser una fecha de calendario válida.

No se aceptan tipos desconocidos, `CONTENT` nulo, conversiones silenciosas ni valores truncados. La validación debe ejecutarse antes de insertar o actualizar y debe repetirse al leer configuración crítica. Los errores deben ser seguros para HTML y registrarse sin secretos.

## `GLO_TABLES`

Contiene valores globales. El backend debe comprobar que `TABLE_NAME` y `TABLE_ID` estén presentes, que la combinación lógica `(TABLE_NAME, TABLE_ID)` no se duplique y que `CONTENT_TYPE` sea compatible con `CONTENT`. `ADITIONAL_DATA`, cuando tenga formato JSON por definición de la clave, debe validarse de la misma manera.

## `GLO_BRANCH_TABLES`

Contiene valores por sucursal. El backend debe comprobar que `TABLE_ID`, `TABLE_NAME` y `BRANCH_ID` estén presentes, que `BRANCH_ID` sea una sucursal real existente y que no sea `0`. La combinación lógica `(TABLE_ID, TABLE_NAME, BRANCH_ID)` no debe duplicarse. La sucursal deshabilitada solo permite lectura/listado; no recibe altas ni modificaciones.

## `BCH_ID`

En `GLO_BRANCHES` debe ser obligatorio, no nulo, no vacío después de normalizar espacios, de longitud máxima 4 según el esquema y único sin permitir duplicados case-insensitive. La validación se realiza en backend durante alta y edición, y se repite dentro de la operación concurrente antes de confirmar. No se debe cambiar un identificador que ya sea referencia histórica sin un procedimiento autorizado.

## Orden de validación

1. Validar sesión, autorización y sucursal seleccionada.
2. Cargar la definición de la clave y su `CONTENT_TYPE` esperado.
3. Validar el contenido y la estructura específica.
4. Validar unicidad y referencias de sucursal.
5. Ejecutar la escritura con consulta preparada y registrar auditoría.

La precisión y escala para cada clave `DECIMAL` permanece como decisión funcional pendiente.

## Actualización de contexto — 2026-11-12

- La validación de configuración deberá incluir la existencia, columnas, índices y filas iniciales de `SYS_DISABLED_BEHAVIOR`.
- Esta validación será de lectura y no autoriza DDL ni cambios automáticos sobre la base.
