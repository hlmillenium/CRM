# Directivas del instalador CRM

Secuencia solicitada el 2026-12-10. Los pasos describen objetivos; su documentación no acredita implementación o pruebas. Se conservan nombres históricos de archivos para no romper enlaces.

1. [Localización de la raíz privada](01_localizacion_privada.md) — nuevo; pendiente.
2. [Acceso al instalador](01_acceso.md) — prueba separada; integración pendiente.
3. [Archivo .env y APP_KEY](02_env.md) — pendiente de integración.
4. [Claves propias y .crypto](03_crypto.md) — pendiente; ubicación exacta por definir.
5. [Base de datos](04_base_de_datos.md).
6. [División y sucursal](05_division_y_sucursal.md).
7. [Configuración general](07_configuracion_general.md).
8. [Usuarios y permisos](08_usuarios_y_permisos.md).
9. [Notificaciones y respaldo](09_notificaciones_y_respaldo.md).
10. [Verificación final y cierre](10_verificacion_y_cierre.md).

La verificación del entorno precede a la generación o escritura de claves y puede repetirse. El instalador inicial es PHP nativo independiente de Laravel y de una conexión inicial a MariaDB. Conservar configuraciones, claves y datos; no publicar secretos. Las referencias antiguas de numeración se entienden como antecedentes.

[Estado de directorios](../../../estructura_directorios_crm.md) · [Dudas pendientes](../../../../dev_state/questions/2026-12-10-instalador-rutas.md).
