# Instrucciones de Limpieza y Generación de Base de Datos Base

## Objetivo
Generar un archivo SQL limpio (`instalador2/blank_database.sql`) a partir de un dump existente, manteniendo únicamente la estructura completa de la base de datos y los registros de un conjunto específico de tablas maestras/de configuración.

## Archivos Involucrados
* **Archivo de entrada (Dump original):** `database/computacioncom_crm.sql`
* **Archivo de salida (Base limpia):** `instalador2/blank_database.sql`

## Reglas de Procesamiento para el Agente

1. **Lectura de Estructura:**
   * Conservar todas las sentencias DDL (`CREATE TABLE`, `DROP TABLE`, `ALTER TABLE`, índices, claves foráneas, triggers, vistas, procedimientos almacenados, etc.) de todas las tablas presentes en `database/computacioncom_crm.sql`.

2. **Filtrado de Datos (`INSERT INTO`):**
   * **Conservar datos:** Mantener intactas todas las sentencias `INSERT INTO` correspondientes **exclusivamente** a las tablas detalladas en la sección *Tablas a Conservar Datos*.
   * **Descartar datos:** Eliminar todas las sentencias `INSERT INTO` del resto de las tablas que no figuren en dicho listado.

3. **Reinicio de `AUTO_INCREMENT`:**
   * Para todas las tablas cuyos datos fueron descartados (tablas vacías), restablecer el contador de autoincremento a `1` (ej. `AUTO_INCREMENT=1` en la definición `CREATE TABLE` o agregando `ALTER TABLE <nombre_tabla> AUTO_INCREMENT = 1;`).
   * No modificar el `AUTO_INCREMENT` de las tablas que conservaron sus datos.

4. **Exportación:**
   * Guardar el resultado final en `instalador2/blank_database.sql` respetando la codificación original (UTF-8) y las directivas de ejecución del motor SQL (como `SET FOREIGN_KEY_CHECKS=0;`).

---

## Lista de Tablas a Conservar Datos

El agente debe preservar los registros (`INSERT`) únicamente de las siguientes **15 tablas**:

* `GLO_ACCT_AR_PLEDGER_ACCT_TYPE`
* `GLO_ACCT_AR_SALES_AUTH_CODE2`
* `GLO_ACCT_AR_SALES_INVS_CONCEPTS_INC`
* `GLO_ACCT_AR_SALES_RECEIPTS_CODES`
* `GLO_ACCT_AR_TAX_DEF`
* `GLO_ACCT_AR_TAX_PAYER_TYPE`
* `GLO_AR_COUNTRIES`
* `GLO_AR_PROVINCES`
* `GLO_AR_TIN`
* `GLO_CURRENCY`
* `GLO_MEASURE_UNITS`
* `GLO_POSTAL_CODE`
* `SYS_CONFIG`
* `SYS_DATABASE_VERSIONS`
* `SYS_DISABLED_BEHAVIOR`

