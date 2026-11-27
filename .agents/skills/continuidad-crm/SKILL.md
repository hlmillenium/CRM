---
name: continuidad-crm
description: Consolidar decisiones y preparar continuidad documental del CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# continuidad-crm

## Flujo

Identificar documento, fecha y commit; agrupar decisiones y fuentes por tema; registrar decisiones confirmadas y preguntas abiertas; anotar hechos no verificados y próximos pasos. Conservar snapshots históricos.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

docs/manual_proyecto.md; dev_state/questions/; dev_state/improvements/; snapshots/.
