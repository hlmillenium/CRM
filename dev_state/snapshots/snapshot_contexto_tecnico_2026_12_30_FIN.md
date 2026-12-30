# Snapshot de contexto técnico — 2026-12-30 (actualización documental del instalador)

## Motivo

Dejar la documentación `*.md` alineada con el estado local de `WWW/instalador1/instalador.php` y `WWW/instalador2/releases/0.0.2/installer.php`, sin modificar código ejecutable, SQL ni `version.json`. `AGENTS.md` se actualizó posteriormente con autorización explícita `CAMBIAR DIRECTIVAS` (§5.5 y §14.15).

## Estado local reflejado

### Instalador1 (`WWW/instalador1/instalador.php`)

- `crm_install1_prepare_install_directory()` aplica `@chmod($directory, 0777)` a directorios existentes y creados.
- `crm_install1_prepare_downloads_directory()` aplica `@chmod(0777)` a `<HOME>` y `<HOME>/descargas`. Esto contradice la regla de no reaplicar `chmod` sobre el HOME ingresado; queda registrado como discrepancia pendiente de decisión.
- Después de guardar `.env` correctamente, la pantalla muestra solo **«Continuar a .crypto»**; al recargar sin POST vuelve el formulario.
- La pantalla de revisión agrega el recuadro **«Instrucciones para instalador2»** con destino `<raíz pública>/releases/<versión>/instalador2/` y ejemplo de ZIP de datos.

### Instalador2 (`WWW/instalador2/releases/0.0.2/installer.php`)

- Validación de ruta física `<raíz pública>/releases/<versión>/instalador2/`.
- Extracción del ZIP de datos en `data/` con caché por SHA-256, límites de tamaño y validación de nombres de entrada.
- Lectura de `data/database_manifest.json` (`CRM_DATABASE_MANIFEST_V1`), normalización de versión y comparación de solo lectura contra `SYS_DATABASE_VERSIONS`.
- Acciones en recuadros con botón **«Proceder»**.
- **Discrepancia pendiente:** `crm_install2_db_export_zip()` solo acepta `blank_data_export_YYYYMMDD_HHMMSS.zip`, mientras `WWW/newdata/export_blank_keep_data_cmd.php` genera `blank_data_export_<slug>_<YYYYMMDD_HHMMSS>_<sufijo>.zip` (p. ej. `blank_data_export_computacioncom_crm_20261230_132620_0daef2.zip`). El ZIP nuevo no sería detectado hasta decidir si se ajusta el generador o se amplía el patrón del instalador.

## Documentos actualizados

- `docs/desarrollo/modulos/instalador/funciones/crm_install1_prepare_install_directory.md`
- `docs/desarrollo/directivas/instalador/01_localizacion_privada.md`
- `docs/desarrollo/directivas/instalador/02_env.md`
- `docs/desarrollo/directivas/instalador/04_base_de_datos.md`
- `docs/desarrollo/directivas/instalador/10_verificacion_y_cierre.md`
- `docs/desarrollo/directivas/instalador/estado_configuracion_instalador1.md`
- `docs/desarrollo/modulos/instalador/README.md`
- `docs/desarrollo/modulos/instalador/funciones/instalador2_base_datos.md`
- `docs/manual_instalacion.md`
- `dev_state/manuals/notas_de_desarrollo.md`
- `dev_state/CRM_INSTALADORES_INSTRUCCIONES.md`
- `WWW/newdata/info/crear_base_limpia.md`

## Pendientes

- Decidir el patrón definitivo del ZIP de datos y alinear generador, instalador2 y documentación.
- Decidir si se corrige el `chmod 0777` sobre `<HOME>` o se modifica la directiva.
- Ubicar `concepts_brief.md` (hoy en la raíz, fuera de las ubicaciones de `AGENTS.md §4.2`).
- `AGENTS.md`: actualizado con `CAMBIAR DIRECTIVAS` (§5.5 y §14.15); sin otros cambios normativos pendientes en esta sesión.
- Validar en hosting/HTTPS/MariaDB real; sin cambios SQL ni pruebas de ejecución en esta tarea.
