# Mejoras propuestas — 2026-11-04

## Objetivo

Reducir pérdida de contexto y errores de integración mientras CRM Servicio pasa del PHP legado al espacio Laravel.

## Propuestas

1. Crear una prueba estática que compare rutas, componentes Livewire, nombres de tablas y permisos documentados con los archivos reales.
2. Crear una prueba de humo que levante Laravel, consulte `/login`, `/sucursal`, `/dashboard`, `/configuracion/usuarios` y `/configuracion/grupos`, y verifique respuestas seguras sin credenciales reales.
3. Mantener un registro de “implementado”, “validado solo estáticamente” y “validado contra base” en cada snapshot.
4. Centralizar `AuthorizationService`, auditoría, errores seguros y request IDs para evitar duplicación entre usuarios, grupos y módulos operativos.
5. Agregar pruebas de concurrencia para el mínimo de dos `GLOBAL_ADMIN`, `SESSION_VERSION`, permisos `DENY` y selección de sucursal.
6. Documentar un procedimiento de retiro del PHP legado que incluya backup, verificación del instalador Laravel y reversión.
7. Revisar el conflicto entre nomenclatura de archivos minúscula y PSR-4 antes del empaquetado Linux.
8. Mantener el dump SQL protegido y generar diagnósticos separados antes de cualquier migración aditiva autorizada.
9. Incorporar una matriz de pantallas con permisos requeridos, alcance, sucursal y auditoría esperada.
10. Ejecutar una revisión de secretos que confirme que claves, IV, contraseñas y tokens no aparecen en logs, vistas, snapshots ni mensajes.

## Priorización sugerida

1. Pruebas contra una copia de desarrollo.
2. Sesiones simultáneas y auditoría completa.
3. Instalador Laravel y verificación posterior.
4. Pruebas de reversión y retiro controlado del legado.
