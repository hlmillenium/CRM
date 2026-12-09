---
name: crm-identificadores
description: Listar en pantalla los identificadores reconocidos del contexto CRM, conservando exactamente su nomenclatura y capitalización.
---

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


# Identificadores de CRM

> **Continuidad 2026-11-20:** El diseño de Stock multidepósito se implementará en una etapa futura; consultar `agents/stock_multideposito.md` y `dev_state/questions/2026-11-20-pendientes-stock.md`. El dump revisado usa `DIVISION_ID` en la tabla de sucursales con su nombre anterior y `BCH_HQ`; `GLO_BRANCHES` es el nombre objetivo cuyo renombrado y referencias requieren verificación y autorización SQL. Las referencias históricas a `BCH_CRM` en este documento no describen ese dump. No inferir que el código Laravel ya aplica el nuevo modelo.


Usar esta skill cuando el usuario solicite “listar identificadores”, “decime los identificadores”, “mostrar los identificadores” o una expresión equivalente dentro del contexto de CRM.

## Comportamiento

- Confirmar brevemente que se entendió qué elementos se consideran identificadores.
- Mostrar la lista directamente en pantalla, sin crear archivos ni modificar código.
- Conservar exactamente la capitalización, guiones bajos, puntos y prefijos originales.
- Incluir los identificadores reconocidos en el contexto activo, no solo los mencionados en la última frase.
- No inventar identificadores ni convertir nombres de tablas, claves o roles a otra nomenclatura.
- Si la lista es extensa, agruparla por categorías claras, manteniendo cada identificador visible.
- Distinguir entre identificadores y explicaciones: el identificador debe aparecer como texto literal o código inline.

## Categorías que pueden aplicar

Según el pedido y el contexto disponible, considerar:

- paletas y configuración visual, como `PALETTE_WARM_MODERN`;
- identificadores visuales, como `crm.brand.logo`, `crm.session.user` y `crm.menu.settings`;
- roles, grupos y permisos, como `GLOBAL_ADMIN`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`;
- tablas y prefijos, como `GLO_*`, `SERVICE_*`, `SYS_*` y `SALES_*`;
- sucursales y sesión, como `BRANCH_ID`, `GLO_BRANCHES`, `BCH_CRM`, `BCH_HQ` y `SESSION_VERSION`;
- configuración, auditoría, errores, backups y tareas, como `SYS_CONFIG`, `SYS_AUDIT_LOGS`, `SYS_ERRORLOG`, `LAST_BACKUP_DATE` y `SYS_USER_TASKS`;
- nombres de módulos, componentes, rutas o claves cuando estén definidos explícitamente por el proyecto.

## Límites

- Incluir identificadores de Ventas, Service, Administración Central y servicios compartidos cuando pertenezcan al contexto activo; no inferir alcance de implementación a partir de un listado.
- No leer `temp/` ni archivos `*.md.bak` para completar la lista.
- No mostrar secretos, contraseñas, claves AES, IV, tokens ni credenciales como identificadores.
- No modificar `AGENTS.md`, el dump SQL ni archivos protegidos.

## Formato recomendado

Para una lista corta, usar una lista simple:

- `PALETTE_WARM_MODERN`
- `crm.brand.logo`
- `GLOBAL_ADMIN`

Para una lista amplia, agrupar por categoría y mantener el formato literal de cada elemento.

## Actualización de contexto — 2026-11-12

- Las pantallas sin sesión válida muestran únicamente `CRM SERVICIOS`, la imagen del CRM, mensajes seguros y códigos numéricos.
- La plantilla corporativa persistente se reserva para sesiones autenticadas y autorizadas.
- `SYS_DISABLED_BEHAVIOR`, `STATE_0_ACCESS`, `STATE_1_ACCESS` y `STATE_2_ACCESS` son identificadores reconocidos del estado documental actual.
