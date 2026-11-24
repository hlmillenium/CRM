# Mejoras propuestas — Continuidad y Stock — 2026-11-20

- Preparar una matriz campo por campo con origen, destino, transformación, nulabilidad y verificación de conservación.
- Utilizar una copia restaurada y plan de reversión por etapa; cotejar objetos ya creados antes de generar DDL incremental.
- Separar el identificador de solicitud del de cada movimiento para transferencias, reintentos y auditoría.
- Diseñar conciliación entre kardex, reservas y saldos por ubicación, lote y serie, con controles de concurrencia.
- Registrar fecha y evidencia del esquema; distinguir cambios ejecutados por el usuario de propuestas y dumps.
- Coordinar el renombrado de sucursales con código, manuales, instalador y claves foráneas.
- Mantener credenciales fuera del repositorio, con permisos mínimos; excluirlas de snapshots y logs.


## Propuestas derivadas del diagnóstico de código

- Introducir un contrato explícito de contexto de división y centralizar consultas de sucursal para evitar valores de Service fijados en múltiples capas.
- Preparar una matriz de equivalencia de recursos RBAC y auditar cualquier conversión, conservando DENY y alcance.
- Establecer una transición coordinada de esquema, sesión, auditoría, aplicación y fixtures con reversión; no hacer una sustitución global de nombres.
- Verificar configuración frontend y assets antes de proponer cambios o instalaciones de dependencias.
