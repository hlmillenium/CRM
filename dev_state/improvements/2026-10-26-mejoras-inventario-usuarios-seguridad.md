# Mejoras, sugerencias e ideas — 2026-10-26

## Objetivo

Mejorar la consistencia del desarrollo de CRM Servicio, reducir pérdida de contexto y mantener alineadas la base de datos propuesta, el código, las directivas, las especificaciones y los manuales.

## Sugerencias de proceso

1. Mantener un único registro de decisiones confirmadas y separar claramente decisiones aprobadas de preguntas pendientes.
2. Antes de cada modificación relevante, comparar el estado real del repositorio con el último snapshot y revisar cambios no pertenecientes a la tarea.
3. Para cada cambio de esquema, conservar tres elementos: propuesta SQL, prevalidaciones de datos y procedimiento de reversión.
4. Ejecutar revisiones periódicas de consistencia entre `AGENTS.md`, `agents/`, `skills/`, `specs/`, `docs/` y `dev_state/manuals/`.
5. Usar códigos de error y códigos de decisión estables para facilitar soporte, auditoría y documentación.
6. Validar primero en una copia controlada de la base antes de aplicar cualquier cambio SQL al entorno real.

## Mejoras técnicas recomendadas

### Inventario y movimientos

- Implementar una capa única de servicio transaccional para ingresos, egresos, transferencias y ajustes.
- Aplicar `SELECT ... FOR UPDATE` sobre el artículo y la sucursal antes de validar y actualizar el saldo.
- Mantener `GLO_STK_ITEMS_MOV` como historial inmutable; corregir mediante movimientos compensatorios.
- Validar que `MOV_REQUEST_ID` sea generado por el servidor, único y reutilizado para correlacionar auditoría e idempotencia.
- Crear pruebas para cantidad `NULL`, primer ingreso, stock decimal, stock negativo permitido y stock negativo rechazado.
- Documentar y validar el catálogo de `REFERENCE_TYPE` antes de crear relaciones adicionales.

### Usuarios, sesiones y seguridad

- Centralizar las reglas de deshabilitación, mínimo de dos administradores globales y bloqueo de sesiones activas.
- Centralizar la comparación de `SESSION_VERSION` y su reinicio transparente al iniciar sesión cuando alcance el umbral blando definido.
- Separar claramente cambio de contraseña propia, reseteo por administrador y recuperación de emergencia.
- No mostrar nunca contraseñas, hashes, privilegios cifrados, claves, IV, tokens ni credenciales.
- Auditar toda consulta administrativa explícita de información sensible.
- Diseñar una prueba de recuperación que verifique que los códigos usados queden inutilizados y que un nuevo conjunto invalide al anterior.

### Calidad y documentación

- Incorporar una lista de comprobación para cambios SQL: columnas relacionadas, huérfanos, índices, claves foráneas, restricciones, reversión y compatibilidad histórica.
- Mantener los manuales orientados a operación y las especificaciones orientadas a implementación, evitando duplicar reglas contradictorias.
- Agregar una prueba de `git diff --check` y una revisión de archivos protegidos antes de cerrar cada tarea documental.
- Registrar en cada snapshot qué cambios fueron realizados por el agente y cuáles ya existían en el árbol de trabajo.

## Ideas para una etapa posterior

- Crear pruebas automatizadas de concurrencia para dos operaciones simultáneas sobre el mismo artículo.
- Crear un verificador de consistencia documental que detecte nombres antiguos de la base, roles no documentados y campos divergentes.
- Evaluar un piloto aislado y reversible de Laravel + Blade + Livewire + Alpine.js cuando CRM Servicio alcance la fase prevista por las directivas.
- Incorporar un reporte administrativo de movimientos compensatorios y rechazos de stock, limitado por RBAC.

## Restricciones

- Estas sugerencias no autorizan cambios de código, migraciones ni modificaciones del dump SQL.
- CRM Ventas continúa fuera del alcance actual.
- Las decisiones SQL pendientes deben permanecer documentadas en `dev_state/questions/` hasta recibir autorización.
