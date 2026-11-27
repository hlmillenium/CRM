---
name: preguntas-crm
description: Presentar decisiones del CRM por tema con aprobación conjunta. Usar para tareas autorizadas en el proyecto CRM.
---

# preguntas-crm

## Flujo

Usar únicamente preguntas necesarias; con hasta cinco preguntas presentar un grupo; con más dividir en grupos de hasta cinco. Ofrecer alternativas seleccionables en el chat, incluyendo «Otra» con campo de aclaración por pregunta, y una confirmación conjunta que envíe todas las respuestas y textos. Si no hay controles, informar la limitación y solicitar confirmación en texto. No registrar aprobación por preselección.

## Reglas comunes

Respetar las instrucciones del usuario, AGENTS.md y la documentación vigente. Proteger información sensible. No usar triggers ni procedimientos almacenados. Preferir SQL neutro y validar por motor. No modificar código, SQL, archivos protegidos o producción fuera del alcance autorizado. Tratar `BRANCH_ID = 0` como valor de sesión, no sucursal persistida.

## Entrega

Indicar fuentes, decisiones, evidencias, pruebas ejecutadas, conflictos y pendientes; nunca presentar una propuesta como implementación o prueba realizada.


## Fuentes del CRM

dev_state/questions/; skill personal preguntas-por-lotes cuando esté disponible.

Usar la skill personal preguntas-por-lotes si está disponible. Presentar solo preguntas necesarias, en grupos de hasta cinco, con una opción Otra y aclaración por pregunta y una confirmación conjunta. No declarar respuestas aprobadas antes de recibir la confirmación.
