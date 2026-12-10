# Estado del instalador 0.0.2

> **Actualización documental 2026-12-10:** La organización solicitada para GitHub usa `HOME/crm/app/`, `WWW/crm/app/` y `LEGACY/`. La ruta privada prevista para `.env` es `<raíz privada CRM>/.crm/config/.env`. La localización privada es el nuevo paso 1; acceso, `.env` y `.crypto` pasan a los pasos 2, 3 y 4. Las referencias posteriores a rutas o números anteriores son históricas. Las adaptaciones de código y pruebas siguen pendientes.


Verificado por lectura de main: entrada pública y prevuelo privado de solo lectura; security.php valida configuración y clave pero no está integrado en la entrada pública. Versiones raíz y release coinciden. No se acredita ejecución de pruebas por esta revisión. SQLite auxiliar: 13 archivos subidos y recuperados de Drive según registro previo; no equivale a SQLite del instalador ni acredita pruebas PHP. No distribuir desarrollo.json ni secretos. Pendientes en dev_state/questions/2026-11-30-instalador.md.

Relectura de cierre: prevuelo solo verifica disponibilidad de archivos y extensiones; no conecta MariaDB ni inicia Laravel. security.php no está integrado; no habilitar recuperación.
