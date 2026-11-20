# Mejoras propuestas — pruebas y documentación — 2026-11-10

## Propuestas

1. Mantener una matriz requisito → pantalla → servicio → prueba → resultado.
2. Separar datos de fixtures de las credenciales del entorno de pruebas.
3. Ejecutar primero sintaxis y pruebas unitarias, luego Livewire/HTTP y finalmente integración.
4. Generar un reporte JUnit y un resumen humano por cada ejecución de etapa.
5. Registrar cada bloqueo de prueba en `dev_state/questions/` con causa, impacto y autorización requerida.
6. Usar nombres de directorios de tests en minúscula y clases compatibles con PSR-4.
7. Crear una copia descartable de desarrollo antes de probar autenticación, RBAC, sucursales o auditoría.
8. Agregar una lista de verificación de secretos para impedir que claves, IV, tokens o contraseñas lleguen a logs y reportes.
9. Mantener snapshots fechados después de cada etapa que cambie decisiones, pruebas o alcance.
10. No mezclar resultados de pruebas del PHP heredado con resultados de la aplicación Laravel nueva.

## Beneficio esperado

Estas medidas reducen pérdida de contexto, repeticiones, resultados no reproducibles y riesgo de ejecutar pruebas sobre la base real.
