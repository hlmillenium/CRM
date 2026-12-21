# Snapshot de continuidad CRM — revisión de configuración privada

**Fecha:** 2026-12-21  
**Rama activa:** `main`  
**Alcance:** revisión de solo lectura de `desarrollo/config-privada-crm`.

## Estado de Git conocido

- Existe la referencia local `origin/desarrollo/config-privada-crm`; no existe una rama local con ese nombre.
- Último commit conocido de esa referencia: `4de312b` — `Documentar estructura privada de configuración` (2026-12-08).
- Frente a `main`, la comparación local mostró 6 commits exclusivos de la rama y 52 exclusivos de `main`.
- No se hizo `fetch`; los datos describen las referencias locales conocidas y no confirman cambios posteriores en GitHub.
- No se cambió de rama, no se integraron commits y no se ejecutaron pruebas.

## Contenido de los seis commits revisados

1. `fba8597`: el bootstrap de la release busca `home/crm/config/.env` y, si falta, usa `home/crm/shared/.env`.
2. `fb7a8be`: repite la lógica en el bootstrap de `current`.
3. `1ca17e6`: el preflight busca `config/.env` y recurre a `shared/.env` si no existe.
4. `0bb1430`: documenta una transición desde `shared/.env`, con respaldo, copia y verificación antes de retirar la ubicación anterior.
5. `2be4e57`: agrega `config/instalador/acceso/.gitkeep`.
6. `4de312b`: agrega `config/backup/.gitkeep`.

## Evaluación

- Los cambios de código de la rama usan rutas en minúscula bajo `home/crm/config/` y no corresponden directamente a la estructura vigente de `main`, que usa `HOME/` y configuración bajo `.crm/config/` o la ruta privada dinámica registrada mediante `<directorio público CRM>/.config/home_dir.php`.
- El bootstrap y el preflight de `main` ya tratan la configuración privada conforme a rutas distintas; por ello, los cambios de la rama no se consideran integrados tal cual.
- El procedimiento de transición es el contenido potencialmente reutilizable: respaldar la configuración previa, conservar `APP_KEY`, restringir permisos y verificar lectura y funcionamiento antes de retirar una ubicación anterior. Para reutilizarlo, hay que actualizarlo a las rutas dinámicas vigentes.
- Los `.gitkeep` solo representan directorios vacíos; no implementan acceso del instalador ni respaldo.
- No se debe sustituir ni regenerar configuración o claves ante fallos de lectura. Cualquier transición debe preservar archivos existentes.

## Decisiones y pendientes

- El usuario indicó que el orden de pasos del instalador queda pendiente de confirmar en `main` y se revisará paso por paso.
- No se autorizó integrar esta rama ni sus commits.
- Antes de una futura integración, revisar las rutas reales vigentes, el bootstrap de `main`, la carga dinámica de `.env` y la transición segura de configuraciones existentes.
- Si se requiere conocer el estado actual de GitHub, actualizar las referencias remotas de forma autorizada y repetir la comparación.

## Evidencia

Revisión basada en referencias Git locales, `git log`, `git diff`, `git show` y el contenido de los archivos correspondientes en `main` y en `origin/desarrollo/config-privada-crm`. No se abrió ni incorporó ningún archivo de configuración con credenciales.
