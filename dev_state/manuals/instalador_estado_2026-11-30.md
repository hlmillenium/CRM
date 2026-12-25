# Estado del instalador 0.0.2

> **Nota de vigencia 2026-12-19:** Este documento conserva un diagnóstico histórico del instalador 0.0.2. La distribución en dos ZIP y el flujo actualizado del paso 1 están descritos en `docs/desarrollo/directivas/instalador/`; este estado no acredita que esas decisiones estén implementadas ni probadas.

Verificado por lectura de main: entrada pública y prevuelo privado de solo lectura; security.php valida configuración y clave pero no está integrado en la entrada pública. Versiones raíz y release coinciden. No se acredita ejecución de pruebas por esta revisión. SQLite auxiliar: 13 archivos subidos y recuperados de Drive según registro previo; no equivale a SQLite del instalador ni acredita pruebas PHP. No distribuir desarrollo.json ni secretos. Pendientes en dev_state/questions/2026-11-30-instalador.md.

## Actualización de estado — 2026-12-24

- El registro anterior del 2026-11-30 es histórico del instalador 0.0.2. El código local actual incorpora en instalador1 el gate, HOME, `.env`, `.crypto`, revisión y cierre de fase 1; retiró el paso de base de datos y `db_reviewed.json` y ya no emite `installer1_handoff` al cerrar. Instalador2 incorpora el paso 0 con clave privada, sesión propia y bloqueo persistente de intentos, seguido del diagnóstico preliminar de solo lectura.
- Está documentado pero pendiente de implementación el contrato de mapa único `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`), la entrada fija `instalador2/index.php`, la resolución de rutas de Laravel mediante constantes (`CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT`) y el bloqueo de acceso directo a releases. Véanse `docs/manual_instalacion.md`, `docs/estructura_directorios_crm.md` y `dev_state/questions/2026-12-24-instalador-rutas-y-pendientes.md`.
- No se ejecutaron pruebas funcionales en hosting/HTTPS real ni cambios SQL. `version.json` y el dump protegido no se modificaron.

Relectura de cierre: prevuelo solo verifica disponibilidad de archivos y extensiones; no conecta MariaDB ni inicia Laravel. security.php no está integrado; no habilitar recuperación.
