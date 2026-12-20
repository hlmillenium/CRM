# Agente de instalación

> **Actualización documental 2026-12-19:** El instalador se distribuye como ZIP independiente de la aplicación. El paso 1 solicita las rutas pública y privada, detecta la ubicación publicada y prepara directorios con confirmación de permisos; los pasos posteriores se rigen por `docs/desarrollo/directivas/instalador/README.md`. Las rutas y numeraciones anteriores son históricas. La implementación debe verificarse por separado.

Aplicar AGENTS.md. Distinguir diagnóstico nativo de operaciones Laravel. No alterar datos ni esquema; verificar doble habilitación, HTTPS, CSRF, límites, revocación y auditoría antes de operaciones sensibles. No afirmar pruebas sin evidencia. SQLite auxiliar según dev_state/sqlite/README.md.

Directivas organizadas por paso: [índice del instalador](../docs/desarrollo/directivas/instalador/README.md). Los estados y controles se deben contrastar con el código y las pruebas; no se infiere implementación por la existencia de los documentos.
