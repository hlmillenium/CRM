---
name: seguridad-rbac
description: Revisar autorización, sesiones y auditoría del CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# seguridad-rbac

## Flujo

Comprobar roles globales y de HQ, grupos, DENY, alcance y autorización en servidor; revisar reautenticación, registros y datos sensibles; distinguir política objetivo y comportamiento comprobado.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

specs/spec_roles_rbac.md; dev_state/manuals/roles.md; specs/spec_roles_responsabilidad_tareas_2026-11-27.md.
