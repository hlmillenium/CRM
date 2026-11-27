---
name: esquema-e-integridad
description: Revisar esquema y relaciones de base de datos para CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# esquema-e-integridad

## Flujo

Comparar fuentes y nombres reales; verificar tipos, signos, claves, índices, restricciones y huérfanos sin publicar datos; separar diagnóstico de SQL propuesto y validación. No ejecutar DDL por la aplicación de esta skill.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

agents/foreign_keys_integrity.md; specs/spec_referential_integrity_review.md; dev_state/snapshots/snapshot_crm_sql_2026_11_25FIN.md.
