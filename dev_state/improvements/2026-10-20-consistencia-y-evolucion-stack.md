# Mejoras sugeridas — 2026-10-20

Estas propuestas no constituyen autorización de implementación.

1. Crear una verificación estática que compare los nombres de columnas vigentes (`BCH_CRM`) entre `AGENTS.md`, documentación, especificaciones, `src/` y el dump SQL, diferenciando referencias históricas de referencias activas.
2. Añadir una lista de comprobación de release que confirme que el código, el dump y la documentación usan el mismo contrato de sucursal antes de cada despliegue.
3. Centralizar en una librería de autorización la lectura de `SYS_USERS.ROLE`, `SYS_USER_GROUPS`, `SYS_GROUP_PERMISSIONS` y `SYS_USER_BRANCHES`, y la aplicación de `BRANCH_ID`/`BCH_CRM`.
4. Preparar pruebas de regresión para HQ: inserción de una segunda HQ, actualización de una sucursal a HQ y cambio de CRM.
5. Antes de evaluar Laravel + Blade + Livewire + Alpine.js, crear un contrato de autorización compatible con el modelo actual, sin introducir `role_id` ni una segunda fuente de permisos.
6. Evaluar primero un piloto aislado y reversible, con artefactos de producción precompilados (`vendor/` y assets), sin exigir Composer o Node.js al usuario final.
7. Medir el piloto por seguridad, cobertura de pruebas, facilidad de reversión, mantenibilidad y compatibilidad de despliegue; no aprobar la migración solo por preferencia tecnológica.
8. Mantener Alpine.js limitado a comportamiento visual y Tailwind CSS limitado a presentación; ninguna de las dos tecnologías debe decidir permisos.
