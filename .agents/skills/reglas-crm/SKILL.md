---
name: reglas-crm
description: Aplicar reglas, límites y fuentes de trabajo del proyecto CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# reglas-crm

## Flujo

Identificar la solicitud y autorización; consultar AGENTS.md, snapshot por tema y documentos pertinentes; distinguir diseño, historia, estado probado y propuestas; señalar conflictos antes de actuar.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

AGENTS.md; docs/manual_proyecto.md; temp/snapshot_crm_roles_tareas_2026_11_27_FIN.md solo si se autorizó su uso.
