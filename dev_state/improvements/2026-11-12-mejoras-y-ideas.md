# Mejoras, sugerencias e ideas — 2026-11-12

## Objetivo

Mejorar la continuidad del trabajo de CRM Servicio, reducir pérdida de contexto y evitar que una decisión aprobada se confunda con una funcionalidad implementada.

## Mejoras propuestas

1. Mantener una matriz única de decisiones con columnas para pregunta original, respuesta aceptada, archivo fuente, estado de implementación, pruebas y autorización requerida.
2. Mantener una matriz por pantalla y por tabla para la vista consolidada, con visibilidad, columnas, acciones, alcance y comportamiento de estados `DISABLED`.
3. Mantener un catálogo central de códigos numéricos de usuario y separar siempre el código visible del código descriptivo interno.
4. Incorporar un manifiesto de cambios por sesión que distinga archivos modificados en la sesión actual de cambios preexistentes del usuario.
5. Ejecutar una validación documental que detecte referencias a snapshots obsoletos, rutas inexistentes y decisiones contradictorias.
6. Añadir pruebas de contrato para verificar que cada módulo autorizado valide permisos en servidor aunque el menú o botón no sea visible.
7. Mantener separados los estados “tabla existente”, “servicio implementado”, “prueba validada” y “aprobado para producción”.
8. Crear un checklist de preimplementación para login: sesión, CSRF, códigos, bloqueo, contraseña, IP, sucursal, auditoría y mensajes seguros.
9. Crear un checklist de revisión del dump que confirme tablas adelantadas sin convertirlas automáticamente en migraciones ni lógica activa.
10. Usar siempre el snapshot de cierre como punto de entrada de la sesión siguiente y conservar el historial anterior sin sobrescribirlo.

## Ideas futuras

- Generar automáticamente una tabla de cobertura decisión → especificación → código → prueba.
- Crear una pantalla administrativa de solo lectura para consultar el catálogo de códigos numéricos.
- Agregar una prueba de regresión que compare la plantilla corporativa autenticada con las pantallas públicas modernas.
- Añadir una verificación de consistencia entre `SYS_DISABLED_BEHAVIOR` e `INFORMATION_SCHEMA` en la copia de desarrollo.
- Automatizar la generación de informes de pruebas sin incluir secretos ni payloads sensibles.

## Restricciones

Estas ideas no autorizan cambios de código, dependencias, SQL, migraciones ni archivos protegidos. Cada implementación futura requerirá una tarea concreta, alcance aprobado y validaciones.
