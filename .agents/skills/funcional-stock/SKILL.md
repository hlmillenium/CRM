---
name: funcional-stock
description: Analizar el diseño futuro de stock multidepósito del CRM. Usar para tareas autorizadas en el proyecto CRM.
---

# funcional-stock

## Flujo

Consultar agents/stock_multideposito.md y preguntas de stock; mapear divisiones, depósitos, ubicaciones, lotes, saldos, reservas y precios; distinguir decisiones de propuestas de migración pendientes.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

agents/stock_multideposito.md; dev_state/questions/2026-11-20-pendientes-stock.md.
