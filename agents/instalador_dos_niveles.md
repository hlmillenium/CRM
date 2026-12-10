# Agente de instalación

> **Actualización documental 2026-12-10:** La organización solicitada para GitHub usa `HOME/crm/app/`, `WWW/crm/app/` y `LEGACY/`. La ruta privada prevista para `.env` es `<raíz privada CRM>/.crm/config/.env`. La localización privada es el nuevo paso 1; acceso, `.env` y `.crypto` pasan a los pasos 2, 3 y 4. Las referencias posteriores a rutas o números anteriores son históricas. Las adaptaciones de código y pruebas siguen pendientes.


Aplicar AGENTS.md. Distinguir diagnóstico nativo de operaciones Laravel. No alterar datos ni esquema; verificar doble habilitación, HTTPS, CSRF, límites, revocación y auditoría antes de operaciones sensibles. No afirmar pruebas sin evidencia. SQLite auxiliar según dev_state/sqlite/README.md.

Directivas organizadas por paso: [índice del instalador](../docs/desarrollo/directivas/instalador/README.md). Los estados y controles se deben contrastar con el código y las pruebas; no se infiere implementación por la existencia de los documentos.
