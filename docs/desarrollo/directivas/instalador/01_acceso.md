# 01 · Acceso al instalador

El primer paso previsto genera un código aleatorio en una carpeta privada bajo `home/crm/config/instalador/acceso/`. El responsable lo obtiene por el administrador de archivos, lo introduce en la pantalla y el instalador valida el acceso antes de permitir continuar. La solución debe proteger las operaciones sensibles mediante HTTPS, CSRF, limitación de intentos y tratamiento seguro de la sesión; no exponer secretos en registros.

**Estado:** existe un paquete de prueba separado; su integración, controles y ejecución deben verificarse. La entrada del instalador en GitHub no implementa este paso.

[Volver al índice](README.md)
