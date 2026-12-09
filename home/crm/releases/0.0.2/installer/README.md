# Instalador nativo

preflight.php comprueba requisitos y archivos; no establece conexión MariaDB ni inicia Laravel. security.php contiene funciones de validación, aún no invocadas por la entrada pública revisada. No habilitar recuperación hasta integrar y probar HTTPS, CSRF, límites y sesiones. Configuración privada fuera de public_html y GitHub. Ver AGENTS.md.

Cierre 2026-11-30: la coincidencia de version.json raíz y release 0.0.2 fue comprobada por hash Git. No existe validación funcional nueva. SQLite de desarrollo se mantiene fuera del paquete cPanel; consultar dev_state/sqlite/OPERACION.md.

Organización 2026-12-09: código privado dentro de la release; la entrada pública usa current/installer. current debe corresponder a la release activa. El acceso por código preparado aparte no forma parte de este diagnóstico.
