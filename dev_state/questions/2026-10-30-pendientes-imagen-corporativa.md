# Pendientes de imagen corporativa

Fecha: 2026-10-30  
Alcance: CRM Servicio

## Decisión aprobada

Se aprobó validar logo e imagen de servicio con estos criterios:

- formatos permitidos: PNG, JPEG/JPG y WebP;
- rechazo de SVG, GIF animado, BMP, TIFF, ICO y formatos no reconocidos;
- logo: máximo 2 MB, dimensiones entre `128x64` y `2048x1024`, transparencia permitida y relación máxima 8:1;
- imagen de servicio: máximo 5 MB, dimensiones entre `320x180` y `4096x4096`, relación máxima 4:1;
- detección MIME real con `finfo_file()`;
- verificación con `getimagesize()` y decodificación real;
- coincidencia entre MIME, extensión y contenido;
- reprocesamiento de la imagen y eliminación de metadatos innecesarios;
- conservación del recurso anterior si el nuevo archivo falla la validación;
- auditoría del cambio sin registrar el archivo ni datos sensibles;
- `COMPANY_________LOGO` y `SERVICE________IMAGE` continúan siendo configuración global en `SYS_CONFIG`.

## Procedimiento aprobado de carga

1. El usuario proporciona el archivo nuevo para el logo o la imagen de servicio.
2. CRM valida el archivo antes de reemplazar el recurso vigente.
3. Si supera todas las validaciones, se acepta y se actualiza la referencia correspondiente.
4. Si falla, se rechaza el archivo, se conserva el anterior y se solicita una nueva carga.
5. El mensaje de rechazo debe explicar ampliamente la causa: formato, MIME, extensión, tamaño, dimensiones, relación de aspecto, contenido no decodificable u otra validación incumplida.

No se debe dejar el sistema sin imagen válida durante un intento fallido de reemplazo. `src/images/company_logo_seguro.jpg` queda registrado como recurso predeterminado seguro existente para el logo y `src/images/service_image_seguro.jpg` como recurso predeterminado seguro para la imagen de servicio.

## Decisiones excluidas de la aprobación

No se aprobó generar nombres aleatorios para los archivos ni se aprobó almacenar los archivos fuera de directorios ejecutables. Se utilizará temporalmente el procedimiento de carga manual en `src/images/`, con los nombres fijos `company_logo.png` y `service_image.jpg`, y validación previa al reemplazo. La definición final de permisos y controles compensatorios queda pendiente.

## Permisos y reemplazo

El reemplazo de `company_logo.png` y `service_image.jpg` solo podrá realizarse mediante el proceso autorizado de instalación/configuración. Los usuarios comunes no tendrán permisos de escritura sobre `src/images/`. CRM utilizará `company_logo_seguro.jpg` y `service_image_seguro.jpg` como imágenes predeterminadas seguras y registrará el problema si falta un recurso o si se detecta que no es válido durante una operación de carga o configuración.

No se realizará una validación automática de estos archivos en cada inicio de CRM.

Durante la instalación, el reemplazo podrá realizarlo el usuario instalador autenticado. Después de la instalación, únicamente `GLOBAL_ADMIN` podrá autorizarlo; `BRANCH_ADMIN` y los usuarios comunes quedan excluidos. El reemplazo posterior requerirá reautenticación y auditoría. La implementación de este flujo en `src/` queda pendiente.
