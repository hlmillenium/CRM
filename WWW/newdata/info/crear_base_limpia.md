# Generación del paquete de datos base limpia

## Objetivo

Generar un paquete ZIP con la estructura completa de la base y los datos únicamente de las tablas maestras/de configuración, para que instalador2 pueda extraerlo y leer su manifiesto de versión.

## Herramienta actual

- **Script CLI:** `WWW/newdata/export_blank_keep_data_cmd.php` (solo terminal; responde 403 por HTTP).
- **Uso:** ejecutar `php export_blank_keep_data_cmd.php` desde el directorio que contiene los dumps `*.sql`. El script lista los dumps encontrados y pregunta si se procesa cada uno.
- **Salida de trabajo:** `<directorio_del_script>/data/<run_id>/` (contiene `blank_database.sql`, `tablas/<TABLA>.sql`, `database_manifest.json` y `export_blank_keep_data.log`).
- **ZIP generado:** en el directorio actual de ejecución, con nombre `blank_data_export_<slug>_<YYYYMMDD_HHMMSS>_<sufijo>.zip`.
- **Copia automática:** el script copia el ZIP a `WWW/instalador2/releases/0.0.2/` con permisos `0644`.

## Contenido esperado del ZIP

- `blank_database.sql`: estructura de todas las tablas con `AUTO_INCREMENT` reiniciado en las tablas cuyos datos se descartan e `INSERT` solo de las tablas conservadas.
- `tablas/<TABLA>.sql`: estructura y datos individuales de las tablas maestras conservadas.
- `database_manifest.json`: formato `CRM_DATABASE_MANIFEST_V1` con `database_version`, `generated_at` y `blank_sql_sha256`.
- `export_blank_keep_data.log`: registro de la generación.

## Reglas de procesamiento

1. **Estructura:** conservar todas las sentencias DDL del dump original.
2. **Datos:** conservar `INSERT` solo de las tablas de la lista siguiente; descartar los del resto.
3. **Autoincremento:** en las tablas cuyos datos se descartan, reiniciar el contador en `1`; no modificarlo en las que conservan datos.
4. **Codificación y directivas:** conservar UTF-8 y las directivas del dump (`SET FOREIGN_KEY_CHECKS=0;`, etc.).

## Tablas cuyos datos se conservan (15)

- `GLO_ACCT_AR_PLEDGER_ACCT_TYPE`
- `GLO_ACCT_AR_SALES_AUTH_CODE2`
- `GLO_ACCT_AR_SALES_INVS_CONCEPTS_INC`
- `GLO_ACCT_AR_SALES_RECEIPTS_CODES`
- `GLO_ACCT_AR_TAX_DEF`
- `GLO_ACCT_AR_TAX_PAYER_TYPE`
- `GLO_AR_COUNTRIES`
- `GLO_AR_PROVINCES`
- `GLO_AR_TIN`
- `GLO_CURRENCY`
- `GLO_MEASURE_UNITS`
- `GLO_POSTAL_CODE`
- `SYS_CONFIG`
- `SYS_DATABASE_VERSIONS`
- `SYS_DISABLED_BEHAVIOR`

## Relación con instalador2 y discrepancia pendiente

- Instalador2 extrae el ZIP en `data/` dentro de `WWW/instalador2/releases/0.0.2/` y lee `data/database_manifest.json`; no usa ya un `instalador2/blank_database.sql` suelto.
- **Discrepancia pendiente de decisión (2026-12-30):** el patrón de nombre que genera el script (`blank_data_export_<slug>_<YYYYMMDD_HHMMSS>_<sufijo>.zip`, por ejemplo `blank_data_export_computacioncom_crm_20261230_132620_0daef2.zip`) no coincide con `^blank_data_export_([0-9]{8})_([0-9]{6})\.zip$` que exige `crm_install2_db_export_zip()`. Antes de usar el paquete con instalador2 hay que decidir si se ajusta el generador al formato documentado o se amplía el patrón del instalador.
- Véase la ficha vigente: `docs/desarrollo/modulos/instalador/funciones/instalador2_base_datos.md`.
