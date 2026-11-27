# Propuesta comparativa para AGENTS.md — 2026-11-27

Estado: **no aplicada**. Este archivo no modifica directivas ni habilita código, SQL, workflows o producción.

## Antes
AGENTS.md contiene reglas generales y referencias históricas; en algunas secciones un snapshot anterior aparece como vigente. Incluye reglas de roles y tareas que deben conciliarse con las decisiones más recientes. El protocolo de control exige comparación Antes/Después y autorización explícita para modificar AGENTS.md.

## Después propuesto: agregar una sección de continuidad, sin borrar historial

> ### Continuidad y tareas — 2026-11-27
> - Consultar el índice de fuentes por tema. Los snapshots anteriores conservan su carácter histórico; el snapshot SQL de 25-11 es parcial y no sustituye la continuidad de otros módulos.
> - Distinguir roles de acceso y roles de responsabilidad. El catálogo de tareas referencia los permisos existentes; validar en servidor acciones, recursos, campos y alcance aplicables.
> - Asignar tareas al rol responsable; cada tipo configura el control de plazo. Los tiempos de escalamiento se definen al configurar la tarea con una base de X horas en SYS_CONFIG, cuyo valor queda pendiente.
> - En vencimiento, consultar a la persona responsable; si no responde, al creador de la tarea o, para tareas automáticas, al supervisor del área; insistir y escalar por cargos superiores hasta el administrador del sistema.
> - La representación de operaciones globales y la transición de BRANCH_ID NULL quedan pendientes; no utilizar una sucursal ficticia ni persistir BRANCH_ID=0 como sucursal.
> - No usar triggers ni procedimientos almacenados; preferir SQL neutro y verificar su compatibilidad por motor.
> - Estas reglas describen diseño y decisiones, no acreditan implementación ni autorizan modificar código, datos o producción.

## Archivos relacionados
Ver `specs/spec_roles_responsabilidad_tareas_2026-11-27.md` y `dev_state/questions/2026-11-27-pendientes-roles-tareas.md`. Antes de aplicar la sección revisar su compatibilidad con el documento vigente y resolver los conflictos identificados.

## Autorización
AGENTS.md establece que solo se procesará su modificación cuando el usuario autorice explícitamente con la frase exacta `CAMBIAR DIRECTIVAS`. No se aplicó en esta tarea.
