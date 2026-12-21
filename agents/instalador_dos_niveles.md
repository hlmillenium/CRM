# Agente de instalación

> **Actualización documental 2026-12-19:** El instalador se distribuye como ZIP independiente de la aplicación. El paso 1 solicita las rutas pública y privada, detecta la ubicación publicada y prepara directorios con confirmación de permisos; los pasos posteriores se rigen por `docs/desarrollo/directivas/instalador/README.md`. Las rutas y numeraciones anteriores son históricas. La implementación debe verificarse por separado.

Aplicar AGENTS.md. Distinguir diagnóstico nativo de operaciones Laravel. No alterar datos ni esquema; verificar doble habilitación, HTTPS, CSRF, límites, revocación y auditoría antes de operaciones sensibles. No afirmar pruebas sin evidencia. SQLite auxiliar según dev_state/sqlite/README.md.

Directivas organizadas por paso: [índice del instalador](../docs/desarrollo/directivas/instalador/README.md). Los estados y controles se deben contrastar con el código y las pruebas; no se infiere implementación por la existencia de los documentos.

## Nomenclatura vigente — 2026-12-21

- **instalador1**: fase primaria ubicada en `WWW/instalador1/`, formada por un solo archivo `instalador.php`, PHP nativo y autónomo.
- **instalador2**: fase posterior ubicada en `WWW/instalador2/`, compuesta por uno o varios archivos PHP nativos.
- La fase 2 no es Laravel. `WWW` debe resolverse contra el DocumentRoot real y mostrarse como ruta relativa y física en el paso 1.
- Mantener controles para código ejecutable dentro del árbol público: HTTPS, autorización, CSRF, prevención de repetición y protección de secretos. La implementación y validación siguen pendientes.
