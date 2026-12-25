# Instalador

- [Procesos](procesos/): secuencias y componentes involucrados.
- [Funciones](funciones/): fichas de funciones propias.

**Estado local al 2026-12-24:** `WWW/instalador1/instalador.php` implementa el gate de instalación previa, la captura de HOME, la preparación de directorios, `.env`, `.crypto`, la revisión y el cierre de fase 1; ya no tiene paso de base de datos ni `db_reviewed.json` y no emite `installer1_handoff` al cerrar. `WWW/instalador2/index.php` selecciona la release más alta con `version.json` válido; `releases/0.0.2/installer.php` implementa localmente el paso 0 con clave privada `installer2_*.key`, sesión `__Host-Installer2SessionID` y bloqueo persistente de 3 intentos/30 minutos, y luego ejecuta el diagnóstico preliminar de solo lectura. El wizard completo no está implementado.

**Contrato de despliegue/rutas pendiente de implementación:** `<raíz pública>/instalador.php`, `<raíz pública>/instalador2/index.php` y el mapa único `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`). La resolución actual de `home_dir.php` en instalador2 y de `$root` en `preflight.php` todavía usa inferencias de layout; debe reemplazarse por el mapa y las constantes descritas en el [manual de instalación](../../../manual_instalacion.md) y en el [proceso de diagnóstico](procesos/diagnostico_preliminar.md). No se permite acceso HTTP directo a los archivos de `releases/`; su bloqueo efectivo sigue pendiente de verificación en el servidor.

Las ubicaciones antiguas `HOME/crm/app/installer/` y `HOME/crm/current/installer/` se retiraron como destinos de código del instalador. En el repositorio, las fuentes y releases están bajo `WWW/instalador1/` y `WWW/instalador2/`; el empaquetado debe alinearlas con el contrato de despliegue. La documentación vigente permanece en `docs/`.
