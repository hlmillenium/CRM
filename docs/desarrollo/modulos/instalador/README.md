# Instalador

- [Procesos](procesos/): secuencias y componentes involucrados.
- [Funciones](funciones/): fichas de funciones propias.

`WWW/instalador1/instalador.php` implementa la validación previa y la transferencia segura a instalador2. `WWW/instalador2/index.php` selecciona la release más alta con `version.json` válido; la release `0.0.2` conserva el diagnóstico de solo lectura. El wizard completo no está implementado.

Las ubicaciones antiguas `HOME/crm/app/installer/` y `HOME/crm/current/installer/` se retiraron como destinos de código del instalador. Las fuentes y releases del instalador permanecen bajo `WWW/instalador2/`; la documentación vigente permanece en `docs/`.
