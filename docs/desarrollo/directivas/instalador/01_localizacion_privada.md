# Paso 1 · Localización de la instalación privada

**Estado: diseño solicitado; no implementado ni verificado.** La entrada obtiene una ruta de partida mediante `__DIR__`, intenta identificar el HOME del usuario y permite corregirlo. Solicita el nombre o ruta de la instalación privada del CRM y presenta su resultado en un contexto autorizado. Comprobar existencia, acceso y ubicación privada de la raíz; no asumir rutas fijas. Si falla, detener y permitir corregir. El método fiable de identificación de HOME, el tratamiento de enlaces simbólicos y la protección de rutas antes del acceso seguro están pendientes de diseño.

Ejemplo solicitado:

- Ruta pública de partida: `/home/computacioncom/public_html/crm3/app/versions/0.0.2/`.
- HOME propuesto: `/home/computacioncom`.
- Directorio ingresado: `crm2`; raíz privada: `/home/computacioncom/crm2/`.
- Configuración: `/home/computacioncom/crm2/.crm/config/`; entorno: `/home/computacioncom/crm2/.crm/config/.env`.

No se debe modificar un .env existente ni regenerar sus claves. La ausencia de .env en una instalación nueva no impide localizar la raíz; su preparación corresponde al paso 3. Si la carpeta de configuración todavía no existe, su creación y validación se resolverán en la fase de configuración, sin modificar datos durante este paso. El paso 2 realizará la verificación de acceso.

Las rutas son propuestas de servidor y deben validarse allí. El archivo público `WWW/crm/app/installer.php` y el diagnóstico `HOME/crm/app/installer/preflight.php` conservan referencias anteriores; adaptar y probar requiere trabajo posterior autorizado.
