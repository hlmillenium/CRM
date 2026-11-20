# Sugerencias y mejoras de trabajo — 2026-10-30

## Trazabilidad

- Mantener un único inventario canónico en `dev_state/questions/` y una copia de uso manual en `test/`.
- Identificar cada pregunta con un número estable y registrar si está abierta, parcialmente resuelta o cerrada.
- Separar decisiones funcionales, tareas de implementación y autorizaciones SQL.

## Login y seguridad

- Crear una matriz de pruebas que cubra login correcto, usuario deshabilitado, privilegios inválidos, cambio de IP, expiración, bloqueo progresivo y `SESSION_VERSION`.
- Usar códigos de resultado seguros para el usuario y detalles técnicos únicamente en auditoría/error log sin secretos.
- Probar explícitamente dos pestañas del mismo perfil y dos perfiles independientes.

## Imagen corporativa

- Mantener siempre los dos fallbacks validados en el paquete: `company_logo_seguro.jpg` y `service_image_seguro.jpg`.
- Validar y reemplazar de forma atómica desde el flujo autorizado; conservar el anterior si falla la validación.
- Auditar actor, fecha, recurso y resultado, sin registrar el contenido del archivo.

## Documentación y entregas

- Antes de cada cambio de código, actualizar el snapshot y la lista de preguntas afectadas.
- Ejecutar `git diff --check` y pruebas proporcionales antes de cerrar una tarea.
- No mezclar cambios SQL, cambios de directivas y cambios de código en una misma autorización.
