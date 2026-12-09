# Pendientes abiertos

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


- Confirmar topología HTTPS/proxy y permisos reales de cPanel, symlink current y extensiones PDO SQLite/Argon2id.
- Conciliar validación de versión completa entre preflight y security; revisar propiedad y permisos del archivo privado.
- Confirmar esquema y RBAC efectivos antes de crear o recuperar GLOBAL_ADMIN; reconciliar requisito histórico de dos administradores y creación inicial de uno.
- Verificar el nombre anterior de la tabla de sucursales/GLO_BRANCHES, BCH_CRM y alcance de BRANCH_ID sin cambios SQL.
- Obtener evidencia reproducible de pruebas previas y cobertura CI; verificar integración HTTPS/CSRF/sesiones y revocación.
