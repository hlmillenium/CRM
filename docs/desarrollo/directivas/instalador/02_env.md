# Paso 3 · Archivo .env y APP_KEY

> **Vigencia 2026-12-10:** Es el paso 3. El nombre del archivo se conserva para mantener enlaces existentes. Las rutas y referencias antiguas que aparecen debajo son antecedentes; consultar [índice vigente](README.md) y [localización privada](01_localizacion_privada.md). `.env` se ubica en `<HOME físico del CRM>/.config/.env` y `.crypto` en `<HOME físico del CRM>/.config/.crypto`. No se acredita implementación.


## Objetivo

Preparar `<HOME físico del CRM>/.config/.env`, donde se guardará la configuración del entorno y la `APP_KEY` de Laravel.

## Secuencia

1. Después de validar el acceso del paso 2, comprobar PHP, extensiones necesarias, directorios, permisos y disponibilidad de generación aleatoria segura. Si una comprobación imprescindible falla, explicar el problema y permitir volver a verificar.
2. Comprobar el acceso a `<HOME físico del CRM>/.config/` y buscar una configuración y clave ya existentes, incluidas las ubicaciones anteriores que puedan estar en uso, como `HOME/crm/shared/.env`.
3. Si existe una APP_KEY válida, conservarla. Si hay varias claves distintas, o una clave existente no se puede validar, detenerse e informar sin sustituir ninguna.
4. Solo para una instalación nueva y cuando se haya comprobado que no existe una clave que deba conservarse, generar una APP_KEY adecuada a la configuración del cifrado de Laravel.
5. Preparar o completar el archivo sin borrar ajustes existentes ni exponer claves. Registrar únicamente los valores que ya estén disponibles; completar URL y conexión de base de datos en las fases correspondientes.
6. Verificar lectura y formato de la clave y que Laravel pueda usar la configuración efectiva. Comprobar caché de configuración cuando corresponda.
7. Mostrar el estado y habilitar la continuación al paso 4 si las verificaciones necesarias son satisfactorias. La `APP_KEY` solo puede mostrarse en su campo no editable de la pantalla del paso `.env` según la excepción aprobada; fuera de esa pantalla no se revela ni se registra.

## Ajustes aprobados para el paso `.env` — 2026-12-23

- **Pantalla dividida en dos columnas:** izquierda con el formulario de datos de `.env`; derecha con la tabla de estado de la instalación.
- **Diseño elegido «Fondo C · Minimalista»:** fondo negro, sin cajas ni sombras, solo líneas finas grises; texto blanco, campos oscuros y tabla de estado con color semántico (`OK` verde, `PENDIENTE` ámbar, `FALTA` rojo). Implementado localmente en `instalador.php`.
- **Campos y comportamiento definidos:**
  - `APP_NAME`: valor por defecto `CRM`.
  - `APP_ENV`: desplegable con opciones explicadas `production`, `local`, `staging` y `testing`.
  - `APP_KEY`: botón **Generar** activo solo si no hay una `APP_KEY` definida. Si existe una `APP_KEY` válida se conserva, se muestra en un campo no editable visualmente igual a los demás y el botón queda inactivo. La visualización del valor real en esta pantalla es una excepción expresa al criterio general de no mostrar claves y debe limitarse al entorno de instalación.
  - `APP_DEBUG`: desplegable en castellano con **Activo** y **Desactivado** (se persiste como `true`/`false`).
  - `APP_URL`: se obtiene dinámicamente desde la URL efectiva del servidor y termina en `/index.php`, sin fijar dominio ni subdirectorio en código. Esa entrada general debe apuntar al ingreso versionado del CRM; su creación/ajuste queda pendiente conforme a §4.4.
  - `DB_CONNECTION`: desplegable con valores fijos `mysql` y `mariadb`.
  - `DB_PASSWORD`: campo oculto con un segundo campo para repetir la contraseña; deben coincidir. Si ambos quedan vacíos se conserva la contraseña existente; nunca se muestra el valor.
  - `SESSION_DRIVER`: desplegable con `database` y `file`. Con `database`, `SESSION_TABLE` se muestra con el formato normal pero no editable y fijo en `SYS_SESSIONS`. Con `file`, `SESSION_TABLE` se oculta/deshabilita y el resto de campos de sesión se ajusta a la elección.
  - `SESSION_TABLE`: nunca editable; en modo `database` muestra `SYS_SESSIONS`.
- **Después de guardar `.env` (implementado localmente el 2026-12-29):** si el guardado concluye correctamente, la misma respuesta muestra únicamente el enlace **«Continuar a .crypto»** (se ocultan el formulario y los enlaces de revisión). Al recargar la pantalla sin POST vuelve a mostrarse el formulario con los valores guardados.

## Protección y continuidad

- Mantener `.env` fuera de `public_html` y de las releases, con permisos restrictivos adecuados al usuario de PHP.
- No mostrar ni registrar claves fuera de la pantalla de instalación; la visualización no editable de la `APP_KEY` existente en el paso `.env` es la excepción aprobada. Conservar una copia verificable de configuración antes de una transición o cambio que pudiera afectar una instalación existente.
- No sustituir ni regenerar una clave existente por un error de lectura o de permisos. Las demás claves del CRM se tratan en `.crypto`.
- El instalador inicial funciona sin Laravel ni una conexión inicial a MariaDB; una comprobación real de arranque Laravel puede realizarse una vez disponibles sus dependencias y debe reportarse por separado.

## Estado

Definición acordada. El bootstrap de Laravel recibe `CRM_CONFIG_DIR` desde el mapa `<raíz pública>/.config/home_dir.php` (`config_dir`, por defecto `<HOME físico del CRM>/.config`) y carga el entorno con `useEnvironmentPath(CRM_CONFIG_DIR)` + `loadEnvironmentFrom('.env')`; no infiere la ubicación con `dirname`/`basename`. El diagnóstico preliminar comprueba la legibilidad de `<config_dir>/.env` sin mostrar su contenido. Si existe `bootstrap/cache/config.php`, Laravel no relee `.env`; tras editar `.env` hay que limpiar/regenerar la caché. La creación/edición local de `.env` está implementada en `WWW/instalador1/instalador.php` con pantalla dividida (formulario de datos y estado de la instalación), conservación de `APP_KEY` y `DB_PASSWORD` existentes, generación de `APP_KEY` cuando falta, preservación de ajustes desconocidos y permisos `0600`. Los ajustes de diseño Minimalista y de campos descritos arriba están implementados localmente en `instalador.php`; la creación/ajuste de la entrada general `WWW/crm/index.php` como redirección versionada, el contrato de mapa/constantes en Laravel y las pruebas funcionales en hosting siguen pendientes. Las ubicaciones anteriores, como `HOME/crm/shared/.env`, se consideran candidatas para una transición planificada; nunca se sobrescriben ni se mueven automáticamente.

[Volver al índice](README.md) · [Paso 3](03_crypto.md)
