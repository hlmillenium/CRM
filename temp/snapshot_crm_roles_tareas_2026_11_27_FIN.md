# Snapshot complementario — CRM, roles, tareas y agentes
Fecha: 27-11-2026 (Argentina). Repositorio: hlmillenium/CRM. Documento de continuidad; no implementa funcionalidades ni autoriza cambios de código o producción.

## Referencias verificadas
- En main se publicó el commit db2ebeef2e4c646765f97413e8a1d03d1d8adf94 de documentación: 14 archivos Markdown; `AGENTS.md` no se modificó.
- La especificación de continuidad es `specs/spec_roles_responsabilidad_tareas_2026-11-27.md`; pendientes: `dev_state/questions/2026-11-27-pendientes-roles-tareas.md`; mejoras: `dev_state/improvements/2026-11-27-mejoras-roles-tareas.md`.
- La propuesta comparativa para `AGENTS.md` está en `dev_state/improvements/2026-11-27-propuesta-cambio-agents.md` y no fue aplicada. Su protocolo exige autorización explícita según las directivas; no asumir que la petición de este snapshot autoriza modificarlo.
- El skill personal preguntas-por-lotes fue actualizado para mostrar «Otra» con aclaración en cada pregunta y confirmación conjunta dentro del chat, si la interfaz lo permite. Su gestión es independiente del repositorio CRM.

## Decisiones funcionales posteriores al snapshot anterior
- Distinguir roles de acceso/permisos de roles de responsabilidad/tareas. Los permisos son granulares por menú, pantalla, recurso, campo, acción y ámbito; el catálogo de tareas referencia permisos existentes sin duplicarlos.
- Las tareas se asignan al rol correspondiente, que puede tener varias personas. Las responsabilidades generales corresponden a roles globales y las de una HQ a roles de esa HQ. El mecanismo para identificar al ejecutor individual sigue pendiente.
- Cada tarea tiene tiempo previsto. Por tipo se configura si controla plazo de inicio, finalización o ambos y si el cómputo es continuo o laboral.
- Al definir la tarea se establecen tiempos de escalamiento con una base de X horas configurable en SYS_CONFIG; el valor X queda pendiente.
- Al vencer se consulta a una persona responsable. Si no responde, consultar al creador; si la tarea fue automática, al supervisor del área. Insistir y escalar por cargos superiores hasta el administrador del sistema; la cadena concreta por área queda pendiente.
- La persona consultada podrá elegir a quién asignar o indicar qué hacer; la tarea no se resuelve por enviar un aviso.
- En el último grupo: 1=C (configurable continuo/laboral), punto 2 es la aclaración de X horas en SYS_CONFIG (2=D fue una selección forzada y se descarta), 3=D (detalle de avisos tras llegar a administrador pendiente), 4=A (elegir asignación o indicar qué hacer).
- Se conservan decisiones previas de estados, responsable, historia, agrupación de incidencias, notificaciones, escalamiento, cierre crítico supervisado y reapertura configurable inicialmente siete días.

## Estado técnico contrastado
- El DDL del dump privado `computacioncom_crm (1)(1).sql`, huella afc03cb44e95b6d06f135848f053c6a93210876dbc73585209a0cb4933b7540a, contiene `GLO_BRANCHES` y exige `BRANCH_ID` en tareas, borradores y permisos de grupo. Se inspeccionó la estructura, no se ejecutó SQL ni se confirmó el servidor.
- El código revisado del release 0.0.2 conserva referencias a `GLO_BRANCHS`/`BCH_CRM` y crea tareas globales con sucursal nula en un flujo. No asumir compatibilidad ni cambios aplicados.
- Resolver representación de ámbitos globales sin sucursal ficticia y sin persistir `BRANCH_ID=0` como sucursal; cotejar permisos globales, tareas y borradores por separado.
- Se prohíben triggers y procedimientos; favorecer SQL neutro y verificar compatibilidad por motor. No exponer datos privados.

## Pendientes y límites
1. Completar revisión integral de documentación CRM, distinguir decisiones, antecedentes, implementaciones y preguntas sin resolver; cotejar fuentes primarias de Cajas, Bancos y Stock.
2. Determinar roles y supervisores reales de cada área, cadena jerárquica y tratamiento ante ausencia o falta de respuesta, conservando escalamiento al administrador.
3. Definir permisos granulares reales y cómo se asigna la ejecución entre integrantes del rol, sin duplicar permisos ni inventar esquema.
4. Validar primero el esquema y los datos existentes en entorno autorizado, sin inferir que el dump refleje el estado instalado.
5. Mantener en pausa cambios de aplicación, SQL, workflows, producción y archivos protegidos salvo instrucciones específicas; no se ejecutaron pruebas ni SQL.
6. El ZIP actualizado organiza las propuestas de 12 agentes y 13 skills, las referencias de la versión anterior y documentos actuales. Son propuestas, no instalaciones ni afirmaciones de implementación.

## Contexto anterior
A continuación se conserva íntegramente el snapshot previo; cuando una nota histórica no contemple estas decisiones posteriores, aplicar la continuidad de arriba sin borrar el antecedente.

---

# Snapshot técnico — CRM: agentes, skills y consolidación

Fecha: 27-11-2026, hora de Argentina. Repositorio: `hlmillenium/CRM`. Alcance de trabajo: únicamente CRM. Documento de continuidad y propuesta; no acredita implementación ni autoriza cambios adicionales.

## 1. Estado de la sesión

El usuario solicitó organizar agentes y skills para el CRM, revisar documentación histórica en modo lectura, presentar contradicciones con sus fuentes y preparar propuestas sin aplicarlas. Posteriormente pidió expresamente guardar este snapshot nuevo en `temp/` de GitHub y generar un ZIP descargable con la propuesta completa. Esa instrucción autoriza la creación de este snapshot, no modifica las restricciones para el resto del repositorio, código, pruebas, workflows, base de datos, hosting o producción.

Se revisó parcialmente la documentación disponible en `main`, tomando como referencia el commit `7fa162ddf7807fba7a7df5ddb01fb93168628088`. Se recuperaron 125 Markdown de raíz y carpetas documentales, se inventariaron sus títulos y se revisaron cuatro README de releases y pruebas. La conciliación detallada de todos los documentos, `chatgpt1.txt` y demás subárboles no quedó completa; la matriz y la propuesta documental son preliminares. No se inspeccionó el servidor ni se probó su esquema instalado. `temp/` contiene archivos privados y no debe tratarse como fuente ordinaria ni copiar secretos.

## 2. Decisiones recientes registradas

- Preparar nueve roles generales: coordinador, arquitectura, base de datos, programador PHP/Laravel, creador de pruebas, ejecutor QA, seguridad/auditoría, despliegue/respaldo y documentación/continuidad.
- Preparar tres especialistas funcionales: Cajas Simples, Bancos y Valores, y Stock. La definición de agentes en archivos no demuestra que estén instalados ni activos.
- Utilizar un índice por tema para las referencias a snapshots y conservar los anteriores como historia. Un snapshot específico no reemplaza automáticamente otros temas.
- El CRM no debe usar triggers ni procedimientos almacenados. Priorizar SQL neutro y validar compatibilidad por motor, sin prometer compatibilidad universal. La política física para copias históricas con objetos heredados no quedó definida.
- Las tareas generales corresponden a roles globales; las tareas de cada HQ corresponden a sus roles definidos. El backup general corresponde al rol previsto para esa función. No se eligió un modelo de tablas ni la mecánica de asignación entre varias personas con el mismo rol.
- Para preguntas: presentar únicamente las necesarias por tema; grupos de hasta cinco, dividir cuando haya más de cinco; opciones independientes y una única aprobación conjunta por grupo. Si la interfaz no dispone de controles adecuados, usar confirmación conjunta en texto. No generar preguntas para completar un grupo.

## 3. Arquitectura y restricciones

La arquitectura objetivo documentada integra CRM Service, CRM Ventas y Administración Central en una aplicación Laravel con servicios y base de datos compartidos. Ventas y Service comparten identidad inicial; acceso directo a un módulo autorizado, selector con varios y denegación sin permisos. Cambiar de módulo requiere reautenticación y sesiones separadas; Administración Central tiene login y sesión propios. Esta es arquitectura objetivo y no significa que todos los módulos estén implementados.

Permisos: autorización en servidor, usuarios y grupos normalizados, `DENY` prevalece y lo no declarado se deniega conforme a la especificación. No crear sistemas paralelos por inferencia. La vista consolidada usa `BRANCH_ID = 0` solo en sesión; no se persiste como sucursal real. Excluir las tablas con prefijos `Z_*` y `W_*` conforme al snapshot SQL de 25-11. No incorporar contraseñas, claves, tokens o datos privados a informes o repositorios.

El entorno documentado incluye Laravel 13, PHP y MySQL/MariaDB; la versión exacta y compatibilidad deben confirmarse por entorno. El release local `0.0.2` y la junction `home/crm/current` son hechos documentados al 24-11, no comprobación del hosting. Verificar DocumentRoot, permisos y soporte de enlaces antes de cualquier despliegue.

## 4. Evidencia de QA y situación conocida

Se documentan 35 pruebas y 417 aserciones en una suite del 13-11 y 14 pruebas y 214 aserciones en una ejecución focalizada del 24-11. Son ejecuciones diferentes y solo acreditan lo que cada una cubrió en su fecha. La aceptación manual en navegador, la suite integral y la configuración de producción figuraban pendientes; comprobar el estado actual antes de asumirlo. Esta sesión no ejecutó pruebas.

## 5. Sucursales, divisiones y tareas

El objetivo documental usa `GLO_BRANCHES`, `DIVISION_ID` y `BCH_HQ`; el dump histórico y parte del código documentado conservan referencias a `GLO_BRANCHS` y `BCH_CRM`. El estado efectivo del servidor, el renombrado, las FK, los recursos RBAC y el tratamiento de `CTC_ID` requieren verificación.

Existe un conflicto pendiente: `specs/spec_user_tasks.md` permitía `BRANCH_ID NULL` en tareas globales y `skills/crm-installer/SKILL.md` lo permitía en borradores globales, mientras el documento de 25-11 establece que `BRANCH_ID` persistido debe ser obligatorio y deja pendiente la representación de operaciones globales. La asignación funcional por roles globales o de HQ fue aclarada por el usuario; no implica que se haya aprobado una estructura física. No resolver inventando una sucursal ni persisting 0. Comparar el esquema real y los roles existentes antes de proponer alternativas.

## 6. Áreas funcionales

- **Stock:** el documento `agents/stock_multideposito.md` describe un diseño futuro por división, depósitos y ubicaciones. Permanecen preguntas sobre SCRAP, vencidos, saldos, reservas, costos, precios y migración; no afirmar implementación.
- **Cajas Simples:** el contexto de trabajo indica que se aprobó la Ronda 1 y la Ronda 2 quedó suspendida. Las decisiones específicas deben cotejarse con su documentación primaria antes de desarrollar.
- **Bancos y Valores:** el contexto registra una propuesta y decisiones sobre bancos, cuentas, cheques y ON; hay que contrastar SQL y decisiones con la referencia correspondiente. No inferir que hayan sido aplicados.
- **SQL:** el snapshot `dev_state/snapshots/snapshot_crm_sql_2026_11_25FIN.md` indica que el dump de referencia privado y el SQL previo requieren cotejo y validación en entorno aislado. No contiene autorización para ejecutar sentencias.

## 7. Fuentes e inventario

Reglas: `AGENTS.md`; roles existentes y protocolo: `agents/`; skills existentes: `skills/crm-backup-purge`, `crm-identificadores`, `crm-installer` y `crm-tests-etapa`; reglas de pruebas y funcionales: `specs/`; manuales: `docs/`; pendientes: `dev_state/questions/`; continuidad general: `snapshots/snapshot_contexto_tecnico_2026_11_24_FIN.md`; continuidad SQL parcial: `dev_state/snapshots/snapshot_crm_sql_2026_11_25FIN.md`. Los enlaces del paquete identifican el commit revisado, sin suponer que `main` permanezca igual.

Este ZIP incluye la propuesta de agentes, la matriz y el índice generados durante la sesión; sus versiones originales podrían contener formulaciones anteriores a decisiones posteriores, por lo que los documentos de decisiones y este snapshot prevalecen sobre aquellas propuestas cuando se señale la diferencia. El paquete distingue material de referencia original de definiciones propuestas. No copiar el contenido sobre el repositorio sin revisión y una instrucción posterior específica.

## 8. Pendientes para continuar

1. Conciliar de forma detallada toda la documentación del CRM y completar el inventario de los subárboles pertinentes, diferenciando histórico, aprobado, pendiente y propuesta. Señalar contradicciones con fuentes y consultar al usuario.
2. Cotejar la documentación primaria de Cajas y Bancos y el dump de referencia autorizado sin publicar datos; no convertir en hechos las notas de contexto no verificadas.
3. Identificar los roles reales globales y de cada HQ, permisos y relaciones, así como las reglas para asignar tareas; después preparar opciones técnicas compatibles con las decisiones.
4. Revisar definiciones y skills existentes, reconciliar duplicaciones y precisar mecanismo de activación para el entorno. Las propuestas adjuntas no constituyen instalación automática.
5. Preparar cambios documentales concretos para revisión; cualquier cambio al repositorio, instalación, código, SQL o producción requiere instrucción y alcance aplicables.

## 9. Cómo continuar

«Trabajamos solo con CRM. Leer este snapshot y la matriz de decisiones. Continuar la consolidación documental desde los pendientes indicados, conservar antecedentes y presentar conflictos con sus fuentes. No modificar código, SQL, workflows ni producción; no aplicar cambios documentales sin una instrucción específica. Usar preguntas por tema, de una a cinco, con aprobación conjunta y sin inventar preguntas.»
