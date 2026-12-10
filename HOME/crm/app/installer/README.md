# Instalador nativo

> **Actualización documental 2026-12-10:** La organización solicitada para GitHub usa `HOME/crm/app/`, `WWW/crm/app/` y `LEGACY/`. La ruta privada prevista para `.env` es `<raíz privada CRM>/.crm/config/.env`. La localización privada es el nuevo paso 1; acceso, `.env` y `.crypto` pasan a los pasos 2, 3 y 4. Las referencias posteriores a rutas o números anteriores son históricas. Las adaptaciones de código y pruebas siguen pendientes.


preflight.php comprueba requisitos y archivos; no establece conexión MariaDB ni inicia Laravel. security.php contiene funciones de validación, aún no invocadas por la entrada pública revisada. No habilitar recuperación hasta integrar y probar HTTPS, CSRF, límites y sesiones. Configuración privada fuera de public_html y GitHub. Ver AGENTS.md.

Cierre 2026-11-30: la coincidencia de version.json raíz y release 0.0.2 fue comprobada por hash Git. No existe validación funcional nueva. SQLite de desarrollo se mantiene fuera del paquete cPanel; consultar dev_state/sqlite/OPERACION.md.

Organización 2026-12-09: código privado dentro de la release; la entrada pública usa current/installer. current debe corresponder a la release activa. El acceso por código preparado aparte no forma parte de este diagnóstico.
