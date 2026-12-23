# Preguntas pendientes: configuración de instalador1

Registro del 2026-12-22. No acredita implementación ni pruebas en hosting.

## Ubicación de `.env` y `.crypto`

La documentación mantiene ubicaciones distintas:

- `02_env.md`: `<raíz privada CRM>/.crm/config/.env`.
- `03_crypto.md` y `03_configuracion_privada.md`: `<HOME físico del CRM>/.config/.env` y `.config/.crypto`.
- `estructura_directorios_crm.md`: `home/.crm/.env` y `home/.crm/.crypto`.
- `WWW/instalador2/releases/0.0.2/preflight.php`: `$root . '/.crm/config/.env'`.
- `HOME/crm/app/bootstrap/app.php`: carga actualmente desde `shared/.env`; `shared/.env` también figura como ubicación anterior candidata en `02_env.md`.

Antes de implementar la creación de `.env` o `.crypto` en instalador1 debe definirse la ubicación definitiva y actualizarse la documentación y las comprobaciones afectadas.

## Paso 2 de verificación

Definido en `docs/desarrollo/directivas/instalador/estado_configuracion_instalador1.md`: archivo creado manualmente en `<HOME>/.config/install/` con nombre y contenido exactos mostrados en pantalla; un solo uso, vencimiento de 15 minutos y consumo al validar; al completar, mostrar OK y continuar a instalador2.

## Pendiente de implementación

- Exigir la clave única de confirmación también en la rama con `handoff` vigente.
- Implementar el Paso 2 y su validación.
- Incorporar `.env`, `.crypto` y descargas al inventario de artefactos de configuración.
- Definir y completar las comprobaciones de los archivos futuros.
