# Directivas del instalador CRM

Actualización 2026-12-19. Los pasos describen el diseño acordado y no acreditan implementación o pruebas. Se conservan nombres históricos de archivos para no romper enlaces.

1. [Preparación de rutas, directorios y permisos](01_acceso.md) — implementación y pruebas pendientes.
2. [Archivo .env y APP_KEY](02_env.md) — pendiente.
3. [Claves propias y .crypto](03_crypto.md) — pendiente.
4. [Base de datos](04_base_de_datos.md) — pendiente.
5. [División y sucursal](05_division_y_sucursal.md).
6. [Configuración general](07_configuracion_general.md).
7. [Usuarios y permisos](08_usuarios_y_permisos.md).
8. [Notificaciones y respaldo](09_notificaciones_y_respaldo.md).
9. [Verificación final y cierre](10_verificacion_y_cierre.md).

## Paquetes y flujo inicial

Se entregan dos ZIP. El usuario descomprime en el servidor el ZIP del instalador, que contiene PHP nativo ejecutable sin Composer, Laravel ni herramientas adicionales. Luego carga el ZIP de la aplicación y el instalador lo descomprime en el destino preparado.

En el paso 1 el instalador muestra el subdirectorio público donde se extrajo (por ejemplo `crm`, `crm2` o `pgm`), tanto relativo al DocumentRoot como en su ruta física. Solicita la ruta física del HOME privado. El usuario concede temporalmente `o+w` en los directorios requeridos. El instalador crea los directorios necesarios y guarda las rutas en `<directorio público CRM>/.config/home_dir.php`; ese archivo determina HOME y la ruta privada `.config`.

Al terminar toda la instalación, el instalador quita `o+w` (`o-w`) de los directorios del árbol CRM, salvo las rutas runtime que necesiten escritura para logs, sesiones, caché y almacenamiento. Debe verificar los permisos finales y no cambiarlos fuera del árbol CRM. La configuración de `home_dir.php` no contiene secretos y no se descarga directamente por HTTP.

Los pasos 2 y 3 preparan `.env` y `.crypto` en el directorio privado `.config`, preservando configuraciones existentes. El paso 4 configura y verifica la base de datos sin alterar esquema o datos sin autorización.

## Seguimiento

- [Estado de integración de los pasos 2 y 3](estado_integracion_pasos_2_3.md): decisiones vigentes, pendientes y observaciones históricas.

## Reglas comunes

- El instalador inicial funciona con PHP nativo, sin Laravel ni conexión inicial a MariaDB.
- No exponer secretos ni regenerar APP_KEY existente por fallos de lectura.
- Preservar configuraciones y datos; distinguir diseño de implementación y pruebas verificadas.
- Consultar la [estructura de directorios](../../../estructura_directorios_crm.md), [AGENTS.md](../../../../AGENTS.md), [especificación de instalación](../../../../specs/spec_rutina_instalacion.md) y [agente de instalación](../../../../agents/instalador_dos_niveles.md).

Los documentos con numeración anterior se conservan para mantener enlaces; el orden vigente está definido en este índice.

[Estado de directorios](../../../estructura_directorios_crm.md) · [Dudas pendientes](../../../../dev_state/questions/2026-12-10-instalador-rutas.md).