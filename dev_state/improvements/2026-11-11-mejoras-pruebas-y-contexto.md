# Mejoras e ideas — 2026-11-11

## Informes de pruebas

- Mantener siempre JUnit para herramientas y TestDox HTML/TXT para revisión humana.
- Conservar informes generales e informes exclusivos de integración con prefijos distintos.
- Añadir al futuro CI una validación que rechace informes con secretos, tokens o credenciales.

## Fixtures y base de desarrollo

- Mantener fixtures mínimos, transaccionales y compatibles con datos preexistentes.
- Evitar assertions que exijan que una copia de desarrollo esté vacía.
- Crear más adelante un verificador de esquema de solo lectura que compare columnas requeridas sin aplicar DDL.

## Flujo de trabajo

- Implementar un incremento funcional pequeño por sesión: login, contraseña, sucursal y luego auditoría.
- Ejecutar primero tests focalizados, después la suite general y finalmente integración.
- Mantener una matriz requisito→test→informe para evitar cobertura aparente sin validación real.
- Separar claramente cambios de código, decisiones SQL y actualizaciones documentales.

## Pendientes que no se ejecutan sin autorización adicional

- Cambios de esquema o migraciones.
- Actualización de dependencias Composer/npm.
- Pruebas destructivas o restauraciones.
- Eliminación adicional de código heredado.
