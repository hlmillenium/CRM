# Directivas del instalador CRM

Secuencia solicitada el 2026-12-10. Los pasos describen objetivos; su documentación no acredita implementación o pruebas. Se conservan nombres históricos de archivos para no romper enlaces.

1. [Bootstrap, localización y preparación de directorios](01_localizacion_privada.md) — subpasos 1a, 1b y 1c; diseño aprobado, implementación pendiente.
2. [Acceso al instalador](01_acceso.md) — prueba separada; integración pendiente.
3. [Archivo .env y APP_KEY](02_env.md) — pendiente de integración.
4. [Claves propias y .crypto](03_crypto.md) — pendiente; ubicación exacta por definir.
5. [Base de datos](04_base_de_datos.md).
6. [División y sucursal](05_division_y_sucursal.md).
7. [Configuración general](07_configuracion_general.md).
8. [Usuarios y permisos](08_usuarios_y_permisos.md).
9. [Notificaciones y respaldo](09_notificaciones_y_respaldo.md).
10. [Verificación final y cierre](10_verificacion_y_cierre.md).

El paso 1a es un único `installer.php` PHP nativo, independiente de Laravel y de una conexión inicial a MariaDB. Las comprobaciones de acceso y preparación de rutas se completan antes de descargar o extraer paquetes. La pantalla «Revisar y aprobar» repite las comprobaciones reales de PHP; solo permite continuar cuando todas pasan. Las descargas se conservan bajo `crm/descargas/<fecha_hora>/` y el usuario recibe su ubicación y la indicación de que puede borrarlas manualmente si necesita espacio. Conservar configuraciones y claves; no exponer secretos. Los pasos describen objetivos y no acreditan implementación o pruebas. Las referencias antiguas de numeración se entienden como antecedentes.

[Estado de directorios](../../../estructura_directorios_crm.md) · [Dudas pendientes](../../../../dev_state/questions/2026-12-10-instalador-rutas.md).
