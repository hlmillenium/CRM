# Directivas del instalador CRM

Índice de trabajo para el instalador de la release conjunta del CRM. Cada archivo describe un paso y su estado; el orden es una guía de dependencias, no una afirmación de que todas las fases estén implementadas.

- [01 · Acceso al instalador](01_acceso.md)
- [02 · Archivo .env y APP_KEY](02_env.md)
- [03 · Archivo .crypto y claves del CRM](03_crypto.md)
- [04 · Base de datos](04_base_de_datos.md)
- [05 · División y sucursal](05_division_y_sucursal.md)
- [07 · Configuración general](07_configuracion_general.md)
- [08 · Usuarios y permisos](08_usuarios_y_permisos.md)
- [09 · Notificaciones y respaldo](09_notificaciones_y_respaldo.md)
- [10 · Verificación final y cierre](10_verificacion_y_cierre.md)

La verificación del entorno se realiza antes de generar o guardar claves dentro del paso 2 y puede repetirse cuando sea necesario. La configuración privada queda recogida en los pasos 2 y 3. Los números 04, 05 y 07–10 conservan sus nombres mientras se definen sus dependencias.

## Reglas comunes

- Nivel inicial en PHP nativo, independiente del arranque de Laravel y de una conexión inicial a MariaDB. Las fases funcionales posteriores usan las autorizaciones y componentes correspondientes.
- Cada versión pública del instalador se corresponde con su release privada; la entrada general redirige a la versión principal. La estructura es objetivo pendiente de implementación; respetar [estructura de directorios](../../../estructura_directorios_crm.md).
- No exponer secretos; HTTPS, autorización, CSRF, límite de intentos y sesiones seguras donde correspondan. Preservar configuraciones y datos existentes.
- Una directiva documentada no equivale a implementación ni autoriza por sí sola operaciones sobre bases, datos o servidor.

## Referencias

- [AGENTS.md](../../../../AGENTS.md)
- [Especificación de la rutina de instalación](../../../../specs/spec_rutina_instalacion.md): contiene antecedentes y se lee junto con directivas y decisiones posteriores.
- [Agente de instalación](../../../../agents/instalador_dos_niveles.md)
- [Diagnóstico preliminar existente](../../modulos/instalador/procesos/diagnostico_preliminar.md)
