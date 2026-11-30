# SQLite auxiliar de CRM

Se autoriza SQLite para necesidades de desarrollo, QA, incidencias, decisiones, tareas, diagnósticos y seguimiento de versiones. MariaDB permanece como motor operativo y referencia de compatibilidad. SQLite no sustituye pruebas reales en MariaDB.

- Bases de desarrollo bajo `dev_state/sqlite/`, excluidas de paquetes cPanel.
- Esquemas reproducibles y versionados; sin triggers ni procedimientos almacenados.
- No guardar credenciales, datos reales de clientes ni secretos.
- Registrar resultados de pruebas únicamente con evidencia de ejecución real.
- No modificar esquemas ni datos existentes de MariaDB por esta autorización.
- Cualquier uso SQLite en el instalador desplegado requiere almacenamiento privado, controles de acceso y validación de disponibilidad; las operaciones sensibles deben fallar de forma segura.
- Mantener workflows y producción protegidos.
