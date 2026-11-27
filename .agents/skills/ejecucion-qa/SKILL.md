---
name: ejecucion-qa
description: Ejecutar y comunicar pruebas autorizadas de CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# ejecucion-qa

## Flujo

Comprobar versión y base aislada; seleccionar las pruebas pertinentes; ejecutar y recopilar resultados reales; informar cantidad, fallos, omisiones y evidencias. No atribuir a producción pruebas locales.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

agents/agente_ejecutor_qa.md; specs/spec_pruebas_crm_servicio.md; skills/crm-tests-etapa/SKILL.md.
