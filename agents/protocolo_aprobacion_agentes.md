# Protocolo de aprobación de agentes — CRM

## Aclaración de fuente y alcance — 2026-11-17
Para decisiones de arquitectura, prevalecen los documentos de continuidad 00–16 más recientes del usuario. El código y el snapshot técnico describen el estado implementado que se haya verificado, no sustituyen el diseño objetivo. Si una directiva heredada contradice esos documentos y la resolución afecta el alcance, presentar una propuesta y preguntar antes de cambiarla.

La arquitectura objetivo abarca CRM Ventas, CRM Service y Administración Central. La app Laravel y el login inicial de Service ya existen; la arquitectura unificada de tres módulos sigue pendiente. Ventas y Service usan identidad común, selección por permisos y reautenticación al cambiar de módulo; las sesiones son independientes y Administración Central conserva su login/sesión propios.


## Fuente de reglas

Los agentes deben respetar, en este orden:

1. Instrucciones del sistema y del entorno.
2. La instrucción explícita más reciente del usuario.
3. Los documentos 00–16 más recientes del usuario para decisiones de arquitectura.
4. AGENTS.md para reglas técnicas, salvo las aclaraciones más recientes del usuario.
5. El código inspeccionado y los snapshots describen el estado técnico existente. La definición del rol y la tarea aprobada delimitan el trabajo.

## Revisión antes de aprobar

El coordinador debe comprobar que cada definición indique:

- propósito y alcance;
- archivos permitidos y protegidos;
- alcance objetivo de los tres módulos y límites específicos de la etapa aprobada;
- reglas de base de datos y seguridad;
- validaciones obligatorias;
- formato de entrega;

## Estado de referencia histórico — 2026-11-13

El snapshot vigente para nuevas tareas es `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_13_FIN.md`. Las pruebas focalizadas de acceso y sesión registran 35 tests y 417 assertions aprobados, pero la validación de integración, el flujo interactivo de recuperación sin sucursales activas y varias decisiones de seguridad continúan pendientes. Este estado no autoriza cambios de código, dependencias ni SQL por sí solo; debe respetarse la autorización específica de cada tarea.
- condiciones para detenerse y pedir autorización.

## Flujo de trabajo

1. El coordinador asigna una tarea concreta.
2. El agente lee las reglas y el snapshot.
3. El agente informa entendimiento, archivos, riesgos y plan.
4. El coordinador aprueba o corrige el alcance.
5. El agente trabaja únicamente en el alcance aprobado.
6. El agente informa cambios y validaciones.
7. El coordinador revisa el resultado y decide la aceptación.

## Relación de agentes

- El agente programador PHP/Laravel implementa código funcional.
- El agente creador de tests escribe pruebas y fixtures.
- El agente ejecutor QA ejecuta pruebas y genera informes.
- El coordinador integra, revisa y autoriza el resultado final.

Los agentes comparten el workspace y la documentación, pero no comparten automáticamente su memoria conversacional. No se deben guardar secretos en estas definiciones.

## Actualización de contexto — 2026-11-12

- Las nuevas decisiones aceptadas deben incorporarse primero a preguntas, mejoras y snapshot.
- La implementación de cada decisión requiere una tarea separada con matriz de alcance, archivos, pruebas y autorización correspondiente.
- La existencia de una tabla adelantada en el dump no autoriza por sí sola modificar `src/` ni activar su comportamiento.


## Estado verificado — 2026-11-24

El snapshot vigente está en `snapshots/snapshot_contexto_tecnico_2026_11_24_FIN.md`. La verificación focalizada del login pasó con 14 tests y 214 assertions; la prueba manual en navegador, la suite integral y el despliegue siguen pendientes. Esta nota no amplía autorizaciones de código, SQL ni hosting.