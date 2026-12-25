# Preguntas abiertas: instalador, rutas y configuración — 2026-12-24

Registro de decisiones pendientes detectadas al revisar el código y la documentación. No autoriza cambios de código, SQL ni archivos protegidos. Las decisiones ya aprobadas están en `temp/` y `docs/`; este archivo solo conserva lo que falta.

## 1. Implementación del mapa de instalación

> **Actualización 2026-12-25 (Opción A versionada):** `WWW/instalador1/instalador.php` ya escribe `CRM_INSTALL_HOME_V2`, confirma rutas y enlaza a `releases/<versión>/instalador2/installer.php`; la versión se compila desde `version.json`. La entrada versionada deriva la raíz con `dirname(__DIR__, 3)`, lee el mapa `V2` y valida `routes.public_root`; el despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`. El bloqueo HTTP se limita a los archivos internos de `releases/<versión>/instalador2/` (`security.php`, `preflight.php`, `version.json`), permitiendo HTTP solo a `installer.php`; las entradas y recursos públicos de CRM bajo `releases/<versión>/` rigen su propio contrato. Los puntos 1, 4, 5 y 6 se ajustan a este contrato.

1. **Migración de `home_dir.php` V1 a V2:** instalador1 escribe `CRM_INSTALL_HOME_V2` en instalaciones nuevas, pero puede existir un `home_dir.php` anterior `CRM_INSTALL_HOME_V1` (`home`, `remote_ip`, `created_at`, `routes`). ¿Cómo se actualizará un archivo existente a `CRM_INSTALL_HOME_V2` sin perder `home` ni sobrescribir una configuración inválida? ¿Se regenera desde instalador1 con confirmación del usuario o se admite un lector de transición?
2. **Contenido exacto de `releases` y `active_release`:** ¿qué estructura tiene cada entrada (`private`, `public`) y qué componente la escribe cuando se instalan varias versiones simultáneas? ¿`active_release` es un string de versión o una ruta?
3. **`storage_dir` concreto:** el mapa lo registra, pero no está decidido si el valor efectivo será `<private_root>/shared/storage`, `<private_root>/storage`, `home/.crm/storage` u otro. Debe definirse antes de implementar el bootstrap y la verificación de permisos.
4. **Ubicación de la release privada:** confirmar si la estructura canónica es `<private_root>/releases/<versión>/` con `current` como symlink/junction o si se mantiene otra disposición; de ello depende cómo `artisan` encuentra el mapa.
5. **Transporte del mapa a la entrada versionada:** la entrada `<raíz pública>/releases/<versión>/instalador2/installer.php` deriva la raíz con `dirname(__DIR__, 3)` y lee `<raíz pública>/.config/home_dir.php`; confirmar si el mapa se pasa como constante/array a los archivos auxiliares de la release o si cada componente lo relee, evitando validaciones contradictorias. La entrada pública de Laravel debe seguir el mismo contrato fijo a su ubicación.
6. **Bloqueo de archivos internos de instalador2:** definir si se implementa con `.htaccess`/regla del servidor, guarda PHP al inicio de `installer.php` o ambas, permitiendo HTTP solo a `installer.php` dentro de `releases/<versión>/instalador2/` y denegando `security.php`, `preflight.php`, `version.json` y archivos internos; las entradas y recursos públicos de CRM bajo `releases/<versión>/` no se bloquean en conjunto y rigen su propio contrato. Debe probarse en el hosting real (Apache/cPanel y, si corresponde, Nginx).

## 2. Confirmación de raíz pública y URL

7. **Esquema de URL mostrado:** el contrato indica HTTPS (`https://<sitio>/<camino>/`). ¿En desarrollo/pruebas locales sin HTTPS se muestra el esquema actual y se impide continuar igualmente, o se exige HTTPS desde el inicio?
8. **Host en la URL confirmada:** ¿la confirmación del usuario incluye el host (`HTTP_HOST`) o solo el camino? Debe validarse contra una lista/configuración confiable para evitar depender de un `Host` falsificado.
9. **Raíz fuera del DocumentRoot:** alias o reescrituras que ubiquen `<raíz pública>` fuera del árbol físico del DocumentRoot se rechazan según el contrato. Confirmar que no se requiere soportar alias en esta etapa.
10. **Denegación de `.config/`:** definir la regla concreta por tipo de servidor (`.htaccess` en Apache/cPanel, configuración de Nginx si aplica) y cómo se verifica que un GET directo a `.config/home_dir.php` no expone contenido.

## 3. Integración de Laravel

11. **Puntos de entrada:** enumerar todos los que deben definir las constantes (`index.php` público, entradas versionadas, `artisan`, colas, PHPUnit, cualquier script de mantenimiento). ¿Se crea un helper privado `bootstrap/paths.php` o cada entrada lee el mapa?
12. **Caché de configuración:** definir quién ejecuta `config:clear`/`config:cache` durante instalación y cierre, con qué permisos y cómo se verifica que no queden rutas absolutas antiguas. En hosting compartido, ¿se permite ejecutar `artisan` por CLI o se requiere un mecanismo alternativo?
13. **Public path por versión:** confirmar si `CRM_PUBLIC_ROOT` apunta a `<raíz pública>` o a `<raíz pública>/<versión>/` cuando hay varias versiones públicas simultáneas; debe coincidir con la ubicación de `assets/` y `build/`.
14. **Storage compartido entre versiones:** confirmar si todas las versiones usan el mismo `storage_dir` y cómo se manejan cachés de vistas/configuración al convivir releases. ¿Se requiere limpieza en cada despliegue?
15. **Código actual con heurísticas:** `HOME/crm/current/bootstrap/app.php`, `HOME/crm/app/bootstrap/app.php`, `WWW/crm/app/index.php`, `preflight.php` y `security.php` deben migrarse al mapa/constantes. Se requiere autorización separada para tocar código; no se autorizó en la tarea documental.

## 4. Documentación y gobernanza

16. **Restos históricos:** hay referencias a `src/laravel/`, `home/public_html/crm/`, `WWW/instalador1/`, `shared/storage`, `credenciales_mysql.php` y al wizard exclusivamente Laravel en `specs/`, `agents/`, `skills/` y manuales. ¿Se dejan como historia fechada o se marcan como obsoletas en una limpieza posterior?
17. **Diccionario de términos:** no se actualizó en esta tarea porque `AGENTS.md` pide `ACTUALIZAR TERMINOS` para hacerlo. Si se desea incorporar términos nuevos (`raíz pública`, `mapa de instalación`, `instalador2 paso 0`), debe indicarse esa frase.
18. **Instalador1 y `db_reviewed.json`:** confirmar que cualquier archivo `db_reviewed.json` existente en disco se conserva sin borrar (ya no se usa). ¿Se documenta como artefacto histórico en el inventario?
19. **Pruebas mínimas:** aprobar la matriz T-23 a T-29 de `temp/instalador2_requerimientos.md` y definir si se ejecutan solo en un entorno descartable o también en hosting autorizado.

## Referencias

- `docs/manual_instalacion.md`
- `docs/estructura_directorios_crm.md`
- `docs/desarrollo/directivas/instalador/README.md`
- `temp/rutas_sin_adivinanza_brainstorm.md`
- `temp/instalador2_requerimientos.md`
- `temp/instalador2_preguntas.md`
