# Instalador nativo

> **Actualización 2026-12-18:** Consultar `docs/desarrollo/directivas/instalador/README.md`; el diagnóstico y el bootstrap apuntan a `<raíz privada CRM>/.crm/config/.env`. La selección interactiva de la raíz, preparación del archivo y las pruebas siguen pendientes.

preflight.php comprueba requisitos, archivos y la legibilidad de `<raíz privada CRM>/.crm/config/.env`; no lee su contenido, establece conexión MariaDB ni inicia Laravel. security.php contiene funciones de validación, aún no invocadas por la entrada pública revisada. No habilitar recuperación hasta integrar y probar HTTPS, CSRF, límites y sesiones. Configuración privada fuera de public_html y GitHub. Ver AGENTS.md.

Cierre 2026-11-30: la coincidencia de version.json raíz y release 0.0.2 fue comprobada por hash Git. No existe validación funcional nueva. SQLite de desarrollo se mantiene fuera del paquete cPanel; consultar dev_state/sqlite/OPERACION.md.

Organización 2026-12-09: código privado dentro de la release; la entrada pública usa current/installer. current debe corresponder a la release activa. El acceso por código preparado aparte no forma parte de este diagnóstico.
