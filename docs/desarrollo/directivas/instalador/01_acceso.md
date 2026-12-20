# Paso 1 · Preparación de rutas, directorios y permisos

**Estado: diseño acordado; implementación y pruebas pendientes.** El instalador se distribuye en un ZIP separado que el usuario descomprime manualmente en el servidor. Contiene PHP nativo y no requiere Composer, Laravel ni herramientas adicionales.

## Secuencia

1. Detectar dónde se extrajo el instalador y mostrar el subdirectorio público del CRM (por ejemplo `crm`, `crm2` o `pgm`), su ruta relativa al DocumentRoot y su ruta física. Solicitar al usuario que confirme esa ubicación.
2. Solicitar la ruta física del HOME privado del CRM. No asumir nombres fijos para HOME ni para el subdirectorio público.
3. Pedir al usuario que conceda temporalmente permiso de escritura para `others` (`o+w`) al directorio público del instalador y al HOME indicado. Verificar las rutas y detenerse de forma segura si no se puede escribir o crear lo necesario.
4. Crear los directorios necesarios para la aplicación, configuración privada y almacenamiento. No sobrescribir archivos existentes sin verificar su estado.
5. Guardar las rutas en `<directorio público CRM>/.config/home_dir.php`. El archivo determina dinámicamente HOME y el directorio privado `.config`. Bloquear la descarga HTTP directa de este archivo y no incluir secretos.
6. Confirmar las rutas registradas y habilitar la continuación al paso 2.

## ZIP de la aplicación

Después del paso 1, el usuario carga el ZIP de la aplicación y el instalador lo descomprime en el destino configurado. Debe preservar archivos existentes y detenerse ante conflictos que requieran sobrescritura no autorizada.

## Permisos finales

Al finalizar toda la instalación, el instalador quita el permiso `o+w` (`o-w`) de los directorios del árbol de instalación CRM. Conserva escritura únicamente en ubicaciones necesarias para la operación normal de PHP, como logs, sesiones, caché y almacenamiento. Verifica los permisos resultantes y no modifica rutas fuera del CRM.

[Volver al índice](README.md) · [Paso 2: .env](02_env.md)