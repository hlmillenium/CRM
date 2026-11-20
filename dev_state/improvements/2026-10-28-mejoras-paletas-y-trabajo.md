# Mejoras y sugerencias de trabajo — 2026-10-28

## Paletas

- Crear un catálogo central de nombres de paleta y claves JSON para evitar diferencias entre HTML, documentación y `SYS_CONFIG`.
- Validar cada JSON con un esquema de colores: claves obligatorias, valores HEX válidos y contraste mínimo.
- Añadir una vista de previsualización de paletas en configuración antes de confirmar el cambio.
- Registrar en auditoría quién cambió la paleta, cuál era la anterior y cuál quedó activa, sin registrar secretos.
- Mantener `PALETTE_BLUE` como fallback seguro si una configuración falta o no supera la validación.
- Definir explícitamente la persistencia individual antes de habilitar `PALETTE_USER_CHANGE = 1`.

## Imagen corporativa

- Validar MIME real, tamaño máximo, dimensiones y extensión de logo e imagen de servicio.
- Generar nombres internos seguros y evitar servir rutas físicas o nombres subidos por el usuario.
- Preparar una plantilla Blade única para encabezado, menú, sesión, sucursal y contenido.
- Diseñar una variante específica para impresión sin romper la plantilla HTML normal.

## Proceso de desarrollo

- Mantener un archivo de preguntas consolidado por fecha y cerrar preguntas históricas solo cuando exista una decisión explícita.
- Ejecutar validaciones documentales automatizadas para detectar claves de paleta duplicadas o JSON incompleto.
- Separar siempre propuestas SQL de migraciones autorizadas y registrar el estado de ejecución.
- Crear primero pruebas de autorización y sesión antes de habilitar módulos funcionales.
