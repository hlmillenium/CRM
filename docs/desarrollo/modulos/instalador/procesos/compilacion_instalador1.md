# Compilación versionada de instalador1

**Estado:** implementado localmente en `scripts/compilar_instalador1.php` y referenciado en `.github/workflows/empaquetar-crm.yml`; no verificado en GitHub Actions ni en hosting.

## Propósito

`WWW/instalador1/instalador.php` es un archivo fuente único con la constante compilable `CRM_INSTALL1_VERSION = '0.0.2'`. Antes de publicar un paquete debe compilarse con la versión oficial de `version.json` para que el enlace final apunte a la entrada pública versionada de instalador2.

## Flujo

1. El empaquetado ejecuta:

   ```bash
   php scripts/compilar_instalador1.php <archivo_salida>
   ```

2. El script lee `version.json` de la raíz y valida que `version` cumpla `MAJOR.MINOR.PATCH`.
3. Exige que exista `WWW/instalador2/releases/<versión>/installer.php`.
4. Sustituye la constante `CRM_INSTALL1_VERSION` en `WWW/instalador1/instalador.php` y escribe el archivo de salida.
5. Instalador1 compilado construye el enlace con `crm_install1_phase2_url()`:
   `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`.

## Límites y advertencias

- El script fuente conserva temporalmente el literal `'0.0.2'` hasta la compilación.
- El script exige la ruta de origen `WWW/instalador2/releases/<versión>/installer.php`; el empaquetado actual todavía no genera la disposición pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php`.
- El archivo de workflow en el repositorio es `.github/workflows/empaquetar-crm.yml` (extensión `.yml`, reconocida por GitHub Actions); su ejecución debe verificarse.
- `crear_instalador2`/empaquetado y las pruebas en hosting siguen pendientes.
