# CRM — Mejoras propuestas de continuidad y tareas — 2026-11-27

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


Estas son ideas para revisión, no decisiones ni autorización de implementación.

1. Mantener índice de snapshots por tema y fecha, con referencia explícita a la diferencia entre diseño, estado verificado y antecedentes.
2. Construir una matriz tarea → rol de responsabilidad → acción → permiso existente → alcance, sin duplicar permisos y sin confundir avisos con concesión de acceso.
3. Diseñar pruebas aisladas para vencimiento, trabajo en días y horas configurados, escalamiento jerárquico, falta de respuesta, permisos denegados y cambios de responsables.
4. Preparar diagnóstico no destructivo del uso de GLO_BRANCHES/BCH_CRM y de BRANCH_ID NULL, identificando código, DDL y datos sin divulgar información privada.
5. Incorporar revisión documental que detecte referencias históricas presentadas como vigentes y datos de QA sin fecha o alcance.
6. Evaluar cómo representar alcances globales sin sucursal ficticia, conservando el histórico y las decisiones de roles.
7. Diseñar control de concurrencia para que múltiples integrantes de un rol no generen acciones duplicadas; definir primero la modalidad de asignación.
8. Preparar plan verificable y reversible de transición del esquema y contratos, respetando SQL neutro en lo posible y sin triggers ni procedimientos.
9. Añadir al formato de preguntas una opción «Otra» que incluya aclaración y confirmación conjunta. El skill personal se administra separadamente del repositorio CRM; no está actualizado con esta corrección.
