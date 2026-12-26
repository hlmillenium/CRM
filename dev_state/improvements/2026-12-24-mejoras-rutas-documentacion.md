# Propuestas de mejora: rutas, documentación y flujo — 2026-12-24

Propuestas no vinculantes; no acreditan implementación ni pruebas y cualquier cambio de código requiere autorización separada.

## Instalador y rutas

- **Esquema/validador único del mapa:** mantener un esquema JSON (o especificación versionada) de `home_dir.php` y una función de validación por consumidor (instalador1, instalador2, entrada pública) que compruebe formato, campos obligatorios, coincidencia de `routes.public_root`, permisos y ausencia de enlaces simbólicos. Evita que cada archivo PHP reimplemente reglas distintas.
- **Prueba automatizada de resolución de rutas:** crear pruebas aisladas con árboles temporales para `/crm`, `/sistema/crm`, raíz en DocumentRoot, raíz fuera de DocumentRoot, enlaces simbólicos, mapa ausente/incompleto y acceso directo a archivos internos de `releases/<versión>/instalador2/` (`security.php`, `preflight.php`, `version.json`), verificando que `installer.php` sí es accesible. No tocar bases ni hosting real.
- **Prueba de integración Laravel:** validar en un entorno descartable que la entrada pública define `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT` y `CRM_PUBLIC_URL_PATH`; que `.env` se carga desde `config_dir`; que `storage_dir` es escribible; y que `php artisan about`/un comando simple usa el mismo mapa. Probar `config:cache`/`config:clear` antes y después.
- **Bloqueo de archivos internos de instalador2 y `.config/`:** incluir verificación negativa por HTTP en el entorno de pruebas (Apache/cPanel y Nginx si se soporta) para `security.php`, `preflight.php` y `version.json` dentro de `releases/<versión>/instalador2/`, además de la guarda PHP y del 404 de `.config/home_dir.php`; comprobar que HTTP permite únicamente `installer.php` dentro de ese subdirectorio y que las entradas y recursos públicos de CRM bajo `releases/<versión>/` siguen su propio contrato.
- **Regeneración controlada del mapa:** implementar una operación explícita de actualización de `home_dir.php` con lectura previa, validación de `home`, respaldo del archivo anterior y escritura atómica; nunca completar campos faltantes por inferencia.

## Documentación y flujo de trabajo

- **Verificador de enlaces Markdown:** agregar un script/CI que recorra `docs/`, `agents/`, `skills/`, `specs/` y `dev_state/` y reporte enlaces rotos (se ejecutó manualmente en esta tarea con Python).
- **Fichas de funciones generadas o verificadas:** mantener `docs/desarrollo/funciones.md` alineado con el código mediante una lista de funciones o una comprobación automática; las funciones nuevas de instalador2 ya se agruparon en `instalador2_paso0.md`, pero conviene una ficha por función si crece el archivo.
- **Evitar duplicación en `HOME/crm/app` y `HOME/crm/current`:** documentar que `current` es un espejo/junction del release; los README pueden divergir (ya ocurrió con la sección de continuidad). Un enlace simbólico o copia controlada en empaquetado reduciría el mantenimiento manual.
- **Marcar documentos históricos:** añadir una cabecera de vigencia con fecha y enlace al documento actual en `specs/spec_rutina_instalacion.md` y manuales que aún describen `src/`/`BASE_URL` antiguos; así se evita confundir historia con contrato vigente.
- **Checklist de empaquetado:** incluir una comprobación que verifique que `instalador.php` es archivo único en la raíz pública de destino, que la entrada versionada `releases/<versión>/instalador2/installer.php` existe y se corresponde con la versión compilada en `CRM_INSTALL1_VERSION`, y que las entradas/recursos públicos de CRM se ubican bajo `releases/<versión>/`; documentar la diferencia entre rutas del repositorio (`WWW/...`) y rutas de despliegue. El empaquetado actual aún no genera esa disposición pública versionada y el workflow termina en `:`.
- **Registro de decisiones:** mantener `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` actualizado y cerrar P-06/P-07/P-09/P-28 en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` a medida que se aprueben.

## Gobernanza

- **Cambios de código pendientes (2026-12-25):** instalador1 ya implementa localmente el mapa `V2`, la confirmación de rutas, el enlace versionado y el compilador `scripts/compilar_instalador1.php` (sin commit). Siguen requiriendo tarea autorizada la adaptación de `installer.php`, `preflight.php` y `security.php` de instalador2 al mapa `V2` y a la entrada versionada, el bloqueo de archivos internos, la alineación del empaquetado, las constantes de Laravel y `bootstrap/app.php`; no mezclarlos con documentación.
- **`AGENTS.md`:** actualizado en esta tarea solo con la autorización expresa `CAMBIAR DIRECTIVAS`; futuras modificaciones deben seguir mostrando el comparativo Antes/Después y solicitar la frase.
- **Diccionario:** cuando el usuario envíe `ACTUALIZAR TERMINOS`, incorporar `raíz pública`, `mapa de instalación`, `instalador2 paso 0` y `clave privada de instalador2` al listado y a sus definiciones.
