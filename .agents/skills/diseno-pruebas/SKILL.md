---
name: diseno-pruebas
description: Diseñar pruebas de una etapa autorizada del CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# diseno-pruebas

## Flujo

Relacionar requisitos con casos relevantes de éxito, denegación, error y límites; revisar pruebas existentes; definir entorno aislado y datos mínimos; identificar qué no se puede comprobar.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

agents/agente_codigo_tests.md; specs/spec_pruebas_crm_servicio.md; skills/crm-tests-etapa/SKILL.md.
