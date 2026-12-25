# Propuestas de mejora: rutas, documentación y flujo — 2026-12-24

Propuestas no vinculantes; no acreditan implementación ni pruebas y cualquier cambio de código requiere autorización separada.

## Instalador y rutas

- **Esquema/validador único del mapa:** mantener un esquema JSON (o especificación versionada) de `home_dir.php` y una función de validación por consumidor (instalador1, instalador2, entrada pública) que compruebe formato, campos obligatorios, coincidencia de `routes.public_root`, permisos y ausencia de enlaces simbólicos. Evita que cada archivo PHP reimplemente reglas distintas.
- **Prueba automatizada de resolución de rutas:** crear pruebas aisladas con árboles temporales para `/crm`, `/sistema/crm`, raíz en DocumentRoot, raíz fuera de DocumentRoot, enlaces simbólicos, mapa ausente/incompleto y acceso directo a `releases/`. No tocar bases ni hosting real.
- **Prueba de integración Laravel:** validar en un entorno descartable que la entrada pública define `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT` y `CRM_PUBLIC_URL_PATH`; que `.env` se carga desde `config_dir`; que `storage_dir` es escribible; y que `php artisan about`/un comando simple usa el mismo mapa. Probar `config:cache`/`config:clear` antes y después.
- **Bloqueo de `releases/` y `.config/`:** incluir verificación negativa por HTTP en el entorno de pruebas (Apache/cPanel y Nginx si se soporta), además de la guarda PHP y del 404 del archivo.
- **Regeneración controlada del mapa:** implementar una operación explícita de actualización de `home_dir.php` con lectura previa, validación de `home`, respaldo del archivo anterior y escritura atómica; nunca completar campos faltantes por inferencia.

## Documentación y flujo de trabajo

- **Verificador de enlaces Markdown:** agregar un script/CI que recorra `docs/`, `agents/`, `skills/`, `specs/` y `dev_state/` y reporte enlaces rotos (se ejecutó manualmente en esta tarea con Python).
- **Fichas de funciones generadas o verificadas:** mantener `docs/desarrollo/funciones.md` alineado con el código mediante una lista de funciones o una comprobación automática; las funciones nuevas de instalador2 ya se agruparon en `instalador2_paso0.md`, pero conviene una ficha por función si crece el archivo.
- **Evitar duplicación en `HOME/crm/app` y `HOME/crm/current`:** documentar que `current` es un espejo/junction del release; los README pueden divergir (ya ocurrió con la sección de continuidad). Un enlace simbólico o copia controlada en empaquetado reduciría el mantenimiento manual.
- **Marcar documentos históricos:** añadir una cabecera de vigencia con fecha y enlace al documento actual en `specs/spec_rutina_instalacion.md` y manuales que aún describen `src/`/`BASE_URL` antiguos; así se evita confundir historia con contrato vigente.
- **Checklist de empaquetado:** incluir una comprobación que verifique que `instalador.php` es archivo único en la raíz pública de destino y que `instalador2/index.php` y `releases/` están en la misma raíz; documentar la diferencia entre rutas del repositorio (`WWW/...`) y rutas de despliegue.
- **Registro de decisiones:** mantener `dev_state/questions/2026-12-24-instalador-rutas-y-pendientes.md` actualizado y cerrar P-06/P-07/P-09/P-28 en `temp/instalador2_preguntas.md` a medida que se aprueben.

## Gobernanza

- **Cambios de código pendientes:** el mapa `V2`, las entradas fijas, `preflight.php`, `security.php` y `bootstrap/app.php` requieren una tarea de implementación autorizada; no mezclarlos con documentación.
- **`AGENTS.md`:** actualizado en esta tarea solo con la autorización expresa `CAMBIAR DIRECTIVAS`; futuras modificaciones deben seguir mostrando el comparativo Antes/Después y solicitar la frase.
- **Diccionario:** cuando el usuario envíe `ACTUALIZAR TERMINOS`, incorporar `raíz pública`, `mapa de instalación`, `instalador2 paso 0` y `clave privada de instalador2` al listado y a sus definiciones.
