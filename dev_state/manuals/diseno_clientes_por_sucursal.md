# Diseño de clientes propios y compartidos por sucursal

Fecha: 2026-12-25  
Estado: **propuesta acordada; no implementada**. No modifica SQL, código ni el dump protegido.

## Contexto

`BCH_REFERENCE_CUSTOMERS` aparecía únicamente en fixtures de pruebas y no existe en el esquema actual de `GLO_BRANCHES`. En Stock existe un patrón equivalente con los campos `BCH_DEF_*` y sus modos (`0` = usar la sucursal actual, `1` = usar una sucursal de referencia).

Se aplica el mismo criterio para clientes: cada sucursal puede trabajar con su propia lista o compartir una lista con otras sucursales, conservando siempre la sucursal que creó cada cliente.

## Modelo propuesto

### `GLO_CONTACTS_MAIN`

- `CTC_ID` continúa siendo el identificador global y único del cliente.
- `BRANCH_ID` guarda siempre la sucursal que creó el cliente. No se modifica al compartir la lista.
- No se duplican clientes entre sucursales.

### `GLO_CONTACTS_BRANCH`

- Conserva los datos propios de cada sucursal (saldos y demás información por sucursal) mediante `CTC_ID` + `BRANCH_ID`.
- No se utiliza para decidir la visibilidad de la lista de clientes.

### `GLO_BRANCHES`

Se agregan dos campos por sucursal, sujetos a autorización SQL separada:

| Campo | Tipo propuesto | Descripción |
|---|---|---|
| `BCH_DEF_CONTACTS` | `BIGINT UNSIGNED NULL` | `BRANCH_ID` de la sucursal dueña de la lista compartida. |
| `BCH_DEF_CONTACTS_MODE` | `CHAR(1) NOT NULL DEFAULT '0'` | `0` = usar solo los clientes propios; `1` = usar la lista de `BCH_DEF_CONTACTS`. |

Si `BCH_DEF_CONTACTS_MODE = 0`, o si `BCH_DEF_CONTACTS` es nulo, la sucursal trabaja solo con sus propios clientes. Si el valor de referencia coincide con la sucursal actual, también se comporta como lista propia.

## Reglas de consulta

Con `BRANCH_ID` de la sucursal de sesión:

- Modo `0` o sin referencia: `WHERE BRANCH_ID = :branch_actual`.
- Modo `1`: `WHERE BRANCH_ID = :BCH_DEF_CONTACTS`.
- Cada fila conserva el `BRANCH_ID` original para identificar la sucursal creadora.
- El filtro debe aplicarse siempre en el servidor y no depender de filtros de interfaz.

## Escenarios

- **Cada sucursal con sus propios clientes:** todas con modo `0`. No se mezclan datos.
- **Una lista compartida para toda la empresa:** todas las sucursales apuntan a la sucursal central (por ejemplo la HQ) y usan modo `1`.
- **Varios grupos de sucursales con listas compartidas:** cada grupo apunta a su propia sucursal de referencia.

## Edición y permisos

- La sucursal creadora (`GLO_CONTACTS_MAIN.BRANCH_ID`) puede editar el cliente.
- Las demás sucursales en modo compartido pueden consultarlo y utilizarlo, pero la edición requiere un permiso explícito.
- Los saldos y movimientos por sucursal continúan separados en `GLO_CONTACTS_BRANCH`.

## Pendiente antes de implementar

1. Confirmar los nombres definitivos `BCH_DEF_CONTACTS` y `BCH_DEF_CONTACTS_MODE`, o conservar `BCH_REFERENCE_CUSTOMERS` con un campo de modo asociado.
2. Definir de qué sucursal dependerá la lista compartida inicial en una instalación nueva.
3. Definir si las sucursales que comparten lista pueden editar o solo consultar.
4. Obtener autorización SQL específica para agregar los campos y actualizar el dump protegido.
5. Implementar la consulta y sus pruebas en una etapa separada.
