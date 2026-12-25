# Cómo contribuir a CRM Servicio

Antes de realizar cambios, lee [`AGENTS.md`](AGENTS.md) y la documentación vigente en `docs/` y `specs/`. Este proyecto trabaja actualmente sobre la rama `main` y la primera versión está en desarrollo.

## Flujo de trabajo

1. Verifica que el árbol de trabajo esté limpio (`git status`).
2. Realiza cambios acotados y coherentes con la estructura del repositorio.
3. No crees ramas ni worktrees sin autorización explícita del responsable.
4. No modifiques `version.json` ni crees tags o Releases hasta que se autorice una nueva versión.
5. No modifiques los archivos protegidos indicados en `AGENTS.md` (§4.3) ni el dump SQL.
6. No hagas commit ni push de secretos, credenciales, configuraciones privadas ni resultados de pruebas.

## Validaciones recomendadas

- `git diff --check` sin errores.
- `php -l` sobre los archivos PHP modificados.
- JSON válido en `version.json`, `composer.json` y similares.
- `cd HOME/crm/app && php artisan test` con la base de prueba aislada cuando el cambio afecte la aplicación.
- Ejecutar el workflow de empaquetado cuando el cambio afecte el instalador o las rutas públicas.

## Convenciones

- Idiomas: código, documentación y comentarios en español; nombres de clases y archivos se ajustan a la convención del módulo existente.
- SQL: sintaxis compatible con MySQL/MariaDB (y PostgreSQL cuando corresponda); migraciones aditivas y reversibles.
- No se usan tablas ni archivos `Z_*`, `W_*`, `*.md.bak`, `temp/`, `../CRM_PRIVATE/LEGACY/` ni `../CRM_PRIVATE/zbaul/` como fuente de trabajo.
- No se publican secretos en logs, mensajes de error, auditorías ni documentación.

## Commits

Usa mensajes cortos y descriptivos en español o inglés, por ejemplo:

- `Implementar mapa V2 de instalador1`
- `Actualizar documentación de instalación`
- `Corregir validación de sesión`

Explica en el cuerpo el alcance, los archivos principales y las validaciones ejecutadas cuando el cambio no sea obvio.
