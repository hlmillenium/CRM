# Snapshot técnico de continuidad — CRM / SQL

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


**Fecha de referencia:** 25-11-2026 (Argentina).
**Repositorio:** hlmillenium/CRM.
**Estado:** reconstrucción parcial a partir de información recuperada de conversaciones y documentación; el snapshot anterior no pudo recuperarse íntegramente. No supone que las propuestas estén implementadas o validadas.

## Alcance y reglas

- El trabajo corresponde exclusivamente a CRM; los demás repositorios quedan fuera de alcance.
- El análisis reciente se centró en estructura y relaciones SQL. PHP, login y Stock se tratan por separado, después del trabajo SQL.
- No ejecutar SQL ni modificar una base de datos, el dump protegido, código o producción basándose únicamente en este documento; verificar el alcance y las autorizaciones vigentes.
- No usar procedimientos almacenados ni triggers; la lógica funcional corresponde a Laravel. Excluir tablas con prefijos `Z_` y `W_`.
- Diseño objetivo: una aplicación Laravel con CRM Service, CRM Ventas y Administración Central, y una base MariaDB compartida. Distinguir diseño aprobado de implementación real.

## Fuentes y límites

- Referencia actual indicada por el usuario: `computacioncom_crm (1)(1).sql`, generado el 25-11-2026 a las 19:12:19, de 600449 bytes. SHA-256: `afc03cb44e95b6d06f135848f053c6a93210876dbc73585209a0cb4933b7540a`. Disponible en la biblioteca del usuario (ID `libfile_468d8797055c8191bad33bbb266cf278`); contiene datos y no se incorporó a GitHub. El SQL basado en dump 2 se retiró de la rama principal por indicación del usuario.

- Se recibió el dump `computacioncom_crm(4).sql`, generado el 25-11-2026 a las 18:05:30, con estructura y datos de `computacioncom_crm`. No se adjunta al repositorio en esta tarea.
- Los detalles de la revisión de relaciones siguientes proceden de resultados comunicados en la conversación anterior y deben comprobarse nuevamente contra el dump y el SQL de trabajo antes de actuar.
- El archivo propuesto previamente `snapshot_crm_sql_2026_11_25.md` no pudo recuperarse completo. Este documento no es una copia textual.

## Sucursales y divisiones

- Decisión registrada: todo `BRANCH_ID` persistido debe ser obligatorio y referenciar `GLO_BRANCHES`. El valor `0` se reserva para la vista consolidada en sesión y no se persiste como sucursal.
- Las sucursales y divisiones se deshabilitan; no se eliminan.
- La documentación del repositorio advierte que existen referencias históricas a `GLO_BRANCHES` y `BCH_CRM`; verificar nombres y referencias en el dump, el código y la base instalada antes de proponer modificaciones.
- Quedan por revisar el tratamiento de maestros globales, la habilitación por sucursal, la sucursal principal por división y el reemplazo de `BCH_CRM`, conservando `CTC_ID` según la conversación. No asumir que las decisiones estén implementadas.

## Bancos, valores y relaciones SQL

- Se comunicó en la revisión anterior que `GLO_ACCT_BANK_ACCOUNT_LIMITS.BRANCH_ID` figuraba como `NOT NULL` con la clave `FK_ACCOUNT_LIMITS_BRANCH_V2` y que se habían eliminado claves duplicadas. Volver a comprobarlo en el dump concreto antes de reutilizarlo.
- La revisión anterior identificó como pendientes siete campos `BRANCH_ID` que admitían NULL y trece relaciones de moneda y contactos: diez de moneda y tres de contactos. Estas cifras son un resultado histórico, no una verificación efectuada al crear este snapshot.
- Se generó SQL adicional en la conversación anterior; no se dispone aquí de su contenido completo ni se confirmó su ejecución o validación en MariaDB. DDL puede ejecutarse parcialmente ante errores.
- El usuario solicitó revisar el nuevo dump y completar el último SQL: agregar relaciones ausentes y modificar las que ya existan según corresponda. Sigue pendiente recuperar el SQL exacto, compararlo con el dump y validar los cambios en un entorno aislado antes de considerar el trabajo completo.
- Convención documentada para tablas del módulo: `DISABLED CHAR(1)` (0 activo, 1 deshabilitado) y `DISABLE_DT DATE NULL`; verificar su aplicación caso por caso.

## Stock

La revisión de productos, depósitos, ubicaciones y sus relaciones queda pendiente para una etapa separada. Consultar `agents/stock_multideposito.md` y las preguntas vigentes antes de proponer cambios; no presentar la propuesta como implementación terminada.

## Continuidad y verificaciones pendientes

1. Recuperar el último SQL completo que se estaba editando y confirmar su versión.
2. Compararlo con `computacioncom_crm (1)(1).sql`, incluyendo tipos, índices, claves existentes, duplicadas y nombres efectivos de las tablas.
3. Identificar las diferencias reales y preparar el SQL correspondiente sin incorporar datos del dump a GitHub.
4. Validar sintaxis y relaciones en una instancia MariaDB 10.6 aislada, bajo la autorización aplicable; registrar resultados reales y cualquier ejecución parcial.
5. Resolver por separado los temas de maestros, HQ, `BCH_CRM` y Stock antes de implementarlos.
6. Para el login CRM Service, la documentación de `AGENTS.md` registra 14 pruebas y 214 aserciones aprobadas al 24-11-2026; la aceptación manual en navegador seguía pendiente en ese registro. Comprobar el estado actual antes de continuarlo.

Este snapshot es documentación de continuidad; no es respaldo del repositorio ni de la base de datos, ni autorización para desplegar o ejecutar cambios.
