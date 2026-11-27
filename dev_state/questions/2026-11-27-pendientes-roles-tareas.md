# CRM — Pendientes de roles, tareas y alcance — 2026-11-27

Fuente: conversación y especificación `specs/spec_roles_responsabilidad_tareas_2026-11-27.md`. Son preguntas o verificaciones pendientes, no autorización de implementación.

1. Identificar los roles y supervisores por área, HQ y división y la cadena de escalamiento hasta administración; definir qué sucede cuando un rol carece de persona habilitada.
2. Definir cómo se identifica al usuario ejecutor cuando varias personas integran el rol asignado, conservando la responsabilidad por rol y sin inferir copias de tareas.
3. Definir X horas en SYS_CONFIG, intervalos por tarea y prioridad, calendario laboral cuando corresponda y efecto de cambios de configuración sobre tareas existentes.
4. Confirmar el detalle de avisos y destinatarios si el administrador del sistema no responde. La insistencia y el escalamiento ya fueron indicados; este detalle quedó pendiente por elección D.
5. Verificar y adaptar los flujos de tareas al `BRANCH_ID` de origen ya definido en la especificación, incluido el código que hoy escribe `NULL`. Sigue pendiente definir el alcance global de borradores y permisos. No persistir `BRANCH_ID = 0` como sucursal.
6. Verificar el esquema instalado, los registros afectados y las relaciones con el dump privado de referencia antes de elaborar una transición; no exponer datos.
7. Definir permisos reales por menú, pantalla, tabla o recurso, campo, acción y alcance; cotejar cómo usar SYS_GROUP_PERMISSIONS y la política DENY sin duplicar definiciones.
8. Definir cómo registrar la elección de reasignación o la indicación de qué hacer tras vencimiento, conservando permisos, auditoría y decisión de la persona consultada.
9. Completar conciliación de documentación histórica y fuentes primarias de Cajas, Bancos y Stock; no asumir que un diseño o tabla exista en producción.
10. Preparar propuesta comparativa para AGENTS.md. La autorización actual prohíbe modificar archivos protegidos; la directiva de AGENTS.md exige presentación comparativa y autorización explícita de acuerdo con su protocolo.

Respuestas confirmadas para el grupo de seguimiento: 1=C, cómputo configurable continuo o laboral por tipo; 2=aclaración del usuario, tiempo de escalamiento definido al configurar tarea con base X horas en SYS_CONFIG; 3=D, detalle de avisos posterior al administrador pendiente; 4=A, elegir a quién asignar o indicar qué hacer. 2=D se descarta: se seleccionó solo por ausencia de «Otra».
