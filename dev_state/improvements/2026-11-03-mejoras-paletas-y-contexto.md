# Mejoras e ideas — paletas y contexto técnico

Fecha: 2026-11-03  
Alcance: CRM Servicio

## Ideas registradas

1. Crear un catálogo validado de roles semánticos para impedir que cada pantalla defina colores propios.
2. Implementar un validador de paletas que compruebe JSON, roles obligatorios, formato hexadecimal, contraste y consistencia de texto claro/oscuro.
3. Agregar pruebas automatizadas de contraste para los estados normal, hover, foco, activo, deshabilitado, éxito, advertencia, error e información.
4. Implementar una vista administrativa de previsualización antes de guardar una paleta global.
5. Mantener una vista de comparación de paletas basada en la plantilla corporativa, usando `temp/alto1.html` a `temp/alto6.html` solo como material de evaluación.
6. Crear una estrategia de versionado de paletas para que una actualización de configuración pueda revertirse sin perder la definición anterior.
7. Aplicar la preferencia individual mediante `SYS_USERS.PALETTE_ACTIVE` sin invalidar sesiones ni modificar permisos.
8. Incorporar pruebas visuales responsive para la cabecera de tres renglones y la navegación por teclado.
9. Centralizar la resolución de `PALETTE_DEFAULT`, `PALETTE_USER_CHANGE` y `PALETTE_ACTIVE` en un servicio Laravel, evitando lecturas directas desde las vistas.
10. Registrar en el snapshot la diferencia entre decisiones aprobadas, propuestas pendientes y validaciones que requieren conexión remota.

## Restricciones

- No ejecutar SQL ni modificar el dump protegido sin autorización específica.
- No utilizar `temp/` como fuente del estado vigente; sus HTML solo sirven como referencia visual solicitada.
- No permitir CSS, HTML, imágenes ni colores arbitrarios introducidos por usuarios.
