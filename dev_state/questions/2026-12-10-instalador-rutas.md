# Preguntas pendientes: instalador y rutas

- ¿Cómo identificar y validar el HOME sin depender de una estructura fija y qué ocurre si no puede identificarse?
- ¿Cómo proteger la pantalla y las rutas privadas antes de completar el acceso del paso 2?
- ¿Cómo verificar que el destino es privado cuando hay enlaces simbólicos, alias o raíces web múltiples?
- ¿Dónde y con qué formato se guardará la clave propia .crypto y cómo se respaldará y recuperará? La ruta exacta aún no está definida.
- ¿Qué mecanismo común seleccionará la versión principal y dónde se conservará la ruta privada entre solicitudes?
- ¿Cómo se transitará desde shared/.env sin sobreescribir claves o ajustes y se verificará su integridad?
- ¿Qué cambios necesitan scripts, CI y documentación por las rutas HOME, WWW y LEGACY? La revisión completa está pendiente.
