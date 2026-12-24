# Preguntas pendientes: configuración de instalador1

Registro del 2026-12-22. No acredita implementación ni pruebas en hosting.

## Ubicación de `.env` y `.crypto`

Resuelto el 2026-12-23: la ubicación definitiva es `<HOME físico del CRM>/.config/.env` para `.env` y `<HOME físico del CRM>/.config/.crypto` para `.crypto`.

Se actualizaron `02_env.md`, `03_crypto.md`, `03_configuracion_privada.md`, `estructura_directorios_crm.md`, `AGENTS.md`, el bootstrap de Laravel (`HOME/crm/app` y `HOME/crm/current`) y `preflight.php` de instalador2. `shared/.env` queda como ubicación anterior de transición y no se mueve ni sobrescribe automáticamente.

## Paso 2 de verificación

Definido en `docs/desarrollo/directivas/instalador/estado_configuracion_instalador1.md`: archivo creado manualmente en `<HOME>/.config/install/` con nombre y contenido exactos mostrados en pantalla; un solo uso, vencimiento de 15 minutos y consumo al validar; al completar, mostrar OK y continuar a instalador2.

## Pendiente de implementación

- Exigir la clave única de confirmación también en la rama con `handoff` vigente.
- Implementar el Paso 2 y su validación.
- Incorporar `.env`, `.crypto` y descargas al inventario de artefactos de configuración.
- Definir y completar las comprobaciones de los archivos futuros.
