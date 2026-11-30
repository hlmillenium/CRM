# Instalador nativo

preflight.php comprueba requisitos y archivos; no establece conexión MariaDB ni inicia Laravel. security.php contiene funciones de validación, aún no invocadas por la entrada pública revisada. No habilitar recuperación hasta integrar y probar HTTPS, CSRF, límites y sesiones. Configuración privada fuera de public_html y GitHub. Ver AGENTS.md.
