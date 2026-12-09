# CRM — Roles de acceso, responsabilidad y tareas

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.

Fecha: 2026-11-27. Estado: decisiones funcionales documentadas y aspectos de diseño pendientes. No implica código implementado, SQL aplicado ni autorización para despliegue.

## 1. Roles y permisos
- Distinguir roles de acceso, que agrupan permisos, de roles de responsabilidad, que identifican las tareas que corresponde atender.
- Los permisos deben contemplar opciones de menú, pantallas, recursos o tablas, campos y acciones, así como su ámbito. Una persona puede tener varios roles según las reglas aprobadas.
- El catálogo de tipos de tarea referencia permisos existentes; no los duplica ni los concede automáticamente. Validar permisos efectivos y alcance en el servidor al realizar cada acción, respetando DENY y las reglas de auditoría vigentes.
- Las tareas generales corresponden a roles globales competentes y las tareas de cada HQ a sus roles correspondientes. Los roles concretos se definirán por área.

## 2. Asignación y seguimiento
- El sistema asigna cada tarea al rol de responsabilidad correspondiente; el rol puede tener varias personas. El mecanismo para identificar al ejecutor individual queda por definir.
- Una tarea automática también tiene una persona responsable de seguimiento; por ejemplo, el supervisor del área correspondiente. Determinar responsables concretos por área.
- Cada tipo de tarea configura si controla el plazo de inicio, de finalización o ambos. El cómputo puede ser continuo o laboral según el tipo; el calendario y los valores concretos quedan pendientes.
- Los tiempos de escalamiento se establecen al definir la tarea, con una base de X horas configurable en SYS_CONFIG. El valor X y su comportamiento ante cambios posteriores están pendientes.
- Al vencer, consultar a la persona responsable qué hacer o a quién asignarla. Si no responde, consultar a quien creó la tarea; para tareas automáticas, al supervisor del área. Insistir y escalar por cargos superiores hasta el administrador del sistema. Definir la cadena y los intervalos por área.
- La persona consultada puede elegir a quién asignar la tarea o indicar qué hacer. Las operaciones deberán respetar permisos y auditoría.
- Queda pendiente el detalle de avisos y destinatarios si el administrador tampoco responde. La tarea no se considera resuelta por recibir o enviar un aviso.

### Sucursal de origen y tareas automáticas

- Cada tarea conserva en `SYS_USER_TASKS.BRANCH_ID` una sucursal real como origen. En las solicitudes manuales se guarda la sucursal desde la que se pidió la tarea. En las automáticas se guarda la sucursal activa indicada en la configuración del tipo de tarea, tanto si lo define el usuario como si lo define el sistema.
- El CRM genera y presenta la tarea automática cuando se cumple la condición configurada. El ámbito del rol responsable (`HQ` o `GLOBAL`) se determina por separado de la sucursal de origen. `BRANCH_ID = 0` se reserva para sesión.
- Si se deshabilita la sucursal configurada, el CRM pausa la generación para esa configuración y avisa al administrador global. Las tareas abiertas quedan pendientes de su decisión. Puede reasignarlas a una sucursal activa, conservando el origen y registrando la nueva sucursal responsable en el historial, o cancelarlas con motivo registrado.
- Para reanudar la generación, el administrador global debe elegir una sucursal activa en la configuración. El cambio aplica a las tareas futuras. Las reglas de acceso a los listados consolidados se definirán más adelante.

## 3. Decisiones anteriores preservadas
Reutilizar la tabla de tareas existente tras cotejar estructura y alcance; ciclo de vida con prioridad, responsable, historial y reapertura; agrupar incidencias equivalentes abiertas conservando ocurrencias; notificación y escalamiento según prioridad; cierre crítico con verificación y aprobación de supervisor; reapertura dentro de plazo configurable inicialmente de siete días y nueva tarea vinculada después. Los criterios de riesgo y auditoría se mantienen. Fuente de continuidad: CRM_ARQUITECTURA_CONVERSACION_COMPLETA.docx, decisiones 24–36; cotejar sus fuentes originales antes de implementar.

## 4. Estado técnico y conflictos
El dump privado de referencia indicado en el snapshot SQL de 25-11 contiene SYS_USER_TASKS con usuario asignado y BRANCH_ID obligatorios; SYS_DRAFTS y SYS_GROUP_PERMISSIONS también exigen BRANCH_ID. El código revisado de AuthorizationService usa GLO_BRANCHES/BCH_CRM y contempla BRANCH_ID NULL en permisos; PrivilegedReauthenticationNotifier crea una tarea global con BRANCH_ID NULL. Son constataciones de fuentes distintas, no prueba del estado instalado ni de funcionamiento conjunto.
Para las tareas globales se definió conservar una sucursal real como origen. Queda pendiente adaptar y verificar el código que hoy escribe NULL, así como definir el alcance global de borradores y permisos. No alterar datos ni imponer un esquema mediante esta especificación.
No usar triggers ni procedimientos almacenados; preferir SQL neutro y verificar la compatibilidad real por motor.

## 5. Restricciones y pruebas futuras
Prohibido tomar este documento como autorización para modificar código, dependencias, archivos protegidos, workflows, SQL, producción o el servidor. La validación futura debe cubrir asignación por rol y ámbito, permisos efectivos y de campos, vencimiento, ausencia de respuesta, escalamiento hasta administrador, concurrentes, auditoría, historial y datos existentes, en un entorno aislado autorizado.
