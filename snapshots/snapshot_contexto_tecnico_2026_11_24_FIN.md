# Snapshot Técnico CRM — 2026-11-24 FIN

## Objetivo y alcance de la sesión

Se organizó la estructura local del proyecto CRM bajo `home/crm/` y se actualizaron las referencias vigentes en directivas, documentación, especificaciones, skills y archivos de release. Se creó `home/crm/current` como junction local hacia el release oficial `0.0.2`. No se modificaron la base de datos ni el hosting.

## Estructura física vigente

- Código fuente futuro de módulos: `home/crm/app/Modules/`.
- PHP heredado: `home/crm/legacy/src/`; `composer.json` y `vendor/` permanecen privados en `home/crm/legacy/`.
- Releases Laravel: `home/crm/releases/0.0.1/` y `home/crm/releases/0.0.2/`.
- Configuración y almacenamiento compartidos: `home/crm/shared/`, con `.env`, `.env_prod` y `storage/`.
- Entrada pública y recursos web: `home/public_html/crm/`; la raíz `home/public_html/` puede alojar otros usos.
- `home/crm/current` es una junction local hacia `home/crm/releases/0.0.2/`. El front controller en `home/public_html/crm/index.php` carga Composer y Laravel mediante esa ruta.

La instrucción nombró `home/hared/`, pero esa carpeta no existía. Se movió la carpeta disponible `home/crm/shared/` a `home/crm/shared/`.

Windows rechazó crear un symlink simbólico por requerir privilegios de administrador. Se utilizó una junction para el checkout local. El symlink de producción queda pendiente de verificar con el hosting.

## Referencias actualizadas

Se actualizaron las rutas vigentes en `AGENTS.md`, `agents/`, `docs/`, `dev_state/`, `skills/`, `specs/`, `chatgpt1.txt` y los README de ambos releases. También se actualizó el front controller. Los snapshots fechados del 2026-11-17 y 2026-11-20 conservan su contexto histórico; el plan de reorganización conserva el registro del 2026-11-18 y agrega la estructura actual.

## Estado Git y validación

- Los directorios fueron movidos sin alterar sus contenidos. `.git/index` no permitió actualizar el índice; los movimientos siguen sin stage ni commit.
- Se verificó que la junction apunta al release 0.0.2, que existen `artisan` y `version.json` a través de `current` y que la versión leída es 0.0.2.
- La búsqueda estática no encontró referencias antiguas en archivos ejecutables.
- No se ejecutaron pruebas de aplicación, migraciones, SQL ni acciones remotas.
- No se cambió DocumentRoot ni la configuración del hosting.

## Continuidad

Antes de desplegar, verificar el hosting y crear allí el symlink compatible al release activo. Mantener código, dependencias, configuración y almacenamiento fuera de `home/public_html/`.