# Plan de reorganización física de directorios

**Estado:** reorganización local ejecutada el 2026-11-18; ver registro de ejecución al final. La configuración del hosting queda pendiente.

## Objetivo

Adoptar la estructura conceptual definida en 03_ESTRUCTURA_DIRECTORIOS.md y en las directivas vigentes:

- Mantener el espacio de asistencia y documentación en la raíz privada del repositorio.
- Reunir bajo home/ los componentes privados de la aplicación, incluidos Laravel, sus dependencias, configuración, datos persistentes y código que no deba servirse directamente por HTTP.
- Ubicar bajo `home/public_html/crm/` el punto de entrada y los recursos que el servidor web necesite exponer para CRM; `home/public_html/` puede servir otros propósitos.
- Conservar el public_html que exista sin borrar ni sobrescribir su contenido actual. Su inventario y cualquier colisión se revisarán antes de agregar archivos.

## Dibujo de la estructura propuesta

    /
    ├── agents/                         # directivas y perfiles
    ├── database/                       # dumps y documentación de esquemas
    ├── dev_state/                      # preguntas, mejoras y snapshots
    ├── docs/                           # manuales y planes
    ├── scripts/
    ├── skills/
    ├── specs/
    ├── temp/
    └── home/                           # aplicación privada
        ├── app/
        │   └── Modules/
        │       ├── Ventas/
        │       ├── Service/
        │       └── Shared/
        ├── releases/
        │   └── <version>/              # release Laravel completo e inmutable
        ├── shared/
        │   ├── storage/                # almacenamiento persistente privado
        │   └── .env                    # configuración y secretos privados
        ├── current -> releases/<version>/
        └── public_html/                # raíz web; puede alojar otros usos
            └── crm/                    # raíz pública de CRM en /crm/
                ├── index.php           # entrada web hacia el release activo
                ├── .htaccess           # solo si lo permite/requiere el hosting
                ├── build/              # assets compilados requeridos por HTTP
                ├── images/
                └── assets/

La estructura local confirmada ubica Laravel completo en releases privados, con `home/public_html/crm/` como subdirectorio público de CRM. La relación de despliegue mediante `home/crm/current/`, DocumentRoot, symlinks, permisos y reescrituras sigue sujeta a verificación en el hosting.

## Clasificación preliminar de archivos

| Origen actual | Destino propuesto | Tratamiento |
|---|---|---|
| agents/, database/, dev_state/, docs/, scripts/, skills/, specs/, temp/ | Raíz / | Se conservan como espacio privado de asistencia y gestión. |
| src/laravel/ y componentes Laravel asociados | home/crm/app/ y release bajo home/crm/releases/<version>/ | Inventariar y mapear archivo por archivo; mantener privados vendor, bootstrap, config, routes, resources, pruebas, archivos de Composer y configuración. |
| src/laravel/storage/ y almacenamiento de ejecución | home/crm/shared/storage/ | Preservar datos y conectar el release mediante el mecanismo compatible con el entorno. |
| .env de ejecución | home/crm/shared/.env | Mantener privado; nunca copiarlo a public_html. No incluir .env_prod en una publicación web. |
| `src/laravel/public/` | `home/public_html/crm/` (copia selectiva) | Mantener el `public/` nativo dentro del release; publicar solo la entrada y recursos necesarios. |
| PHP legado y sus componentes bajo `src/` | Área privada de `home/` | El PHP heredado queda privado en `home/crm/legacy/src/`; no se publica su flujo. |
| Archivos ajenos a CRM bajo `home/public_html/` | Permanecen en su lugar | No borrar, reemplazar ni mover contenido de otros usos del DocumentRoot. Resolver colisiones antes de copiar un recurso CRM. |
| .git/ y metadatos del repositorio | Raíz / | No mover. La reorganización debe seguir dentro del mismo repositorio. |

## Secuencia aplicada y referencia para el despliegue

1. Inventariar las rutas actuales de Laravel, PHP legado, recursos públicos y archivos persistentes.
2. Revisar referencias de rutas en Composer, Laravel, scripts, pruebas y puntos de entrada; preparar una tabla completa de origen y destino antes de mover.
3. Confirmar dónde queda el Laravel root dentro de home/, cómo se conecta home/crm/app/Modules/ con el autoload y cómo home/crm/current/ seleccionará un release.
4. Confirmar las capacidades del destino para symlinks, permisos y raíz web. No contactar ni modificar hosting o producción como parte de esta etapa local.
5. Crear los directorios privados de destino y mover los archivos clasificados, preservando nombres y contenido.
6. Preparar los recursos públicos requeridos bajo `home/public_html/crm/` sin reemplazar archivos existentes. Cualquier colisión o necesidad de alterar contenido existente se presenta para tu decisión.
7. Actualizar solo las referencias de rutas que sean indispensables para que la estructura reorganizada funcione. No crear archivos PHP nuevos; si se necesita una excepción a esto, detenerse y preguntar.
8. Verificar la tabla origen/destino, que la aplicación privada no haya quedado bajo la raíz web y que .env, vendor y storage no sean accesibles directamente por HTTP. Informar el diff y el estado Git. No ejecutar pruebas de aplicación ni hacer despliegue salvo autorización específica.

## Límites de esta propuesta

- La reorganización local fue autorizada y ejecutada; los pasos que dependan del hosting continúan pendientes.
- `home/public_html/` puede alojar otros sitios o aplicaciones. No se crea una redirección desde `/`; los recursos de CRM van bajo `home/public_html/crm/`.
- No se modifica MariaDB, el dump SQL, GitHub remoto, dependencias ni producción.
- No se eliminan archivos legacy. Si algún archivo no tiene destino claro, se conserva y se consulta antes de moverlo.
- Al finalizar la reorganización se actualizarán las directivas y mapas de rutas para que reflejen la estructura real.

## Registro de ejecución local — 2026-11-18

- `src/laravel/` se reubicó completo en `home/crm/releases/0.0.1/`, conservando allí `public/index.php` y los assets de origen.
- `src/laravel/.env` y `.env_prod` se reubicaron en `home/crm/shared/`; `src/laravel/storage/` pasó a `home/crm/shared/storage/`. Laravel ahora resuelve el entorno, el almacenamiento y la raíz pública mediante las rutas compartidas/configuradas en `bootstrap/app.php`.
- Se conservó una copia de `version.json` en el release. El archivo oficial permanece en la raíz Git.
- En la primera fase local, el front controller Laravel se copió a `home/public_html/index.php` y los recursos públicos se copiaron a la raíz. El ajuste posterior del 2026-11-18 movió el conjunto CRM a `home/public_html/crm/` y adaptó el front controller para cargar `home/crm/current/` desde el nuevo nivel.
- El PHP restante de `src/` pasó a `home/crm/legacy/src/`; `composer.json` y `vendor/` de la raíz se movieron a `home/crm/legacy/`. `src/vendor/crm_ui/` se conservó como `home/crm/legacy/src/vendor/crm_ui/`.
- Las imágenes de `src/images/` pasaron inicialmente a `home/public_html/assets/`; el ajuste posterior las ubicó en `home/public_html/crm/assets/`. El árbol CRM contiene el punto de entrada y recursos HTTP.
- `home/crm/app/Modules/` queda como árbol fuente futuro. `home/current` no se versiona ni se crea en este checkout Windows; el symlink se genera en despliegue tras verificar soporte. DocumentRoot y permisos del hosting siguen sin verificar.
- La raíz Git no cambió. Los cambios de la reorganización quedaron preparados en el índice local; no se hizo commit, push ni operación remota. El dump SQL y archivos protegidos mantuvieron su contenido; no se ejecutaron pruebas de aplicación.

## Aprobación y estado al 2026-11-18

El usuario aprobó la reorganización local el 2026-11-18 y resolvió las decisiones de estructura registradas arriba. La reorganización local está ejecutada. El contenido de CRM se ubicó bajo `home/public_html/crm/` sin redirección desde `/`. `home/current`, DocumentRoot, reglas de reescritura y permisos de hosting permanecen pendientes hasta verificar el destino de despliegue.

## Ajuste de subdirectorio público de CRM — 2026-11-18

- El contenido CRM que estaba en la raíz `home/public_html/` se movió a `home/public_html/crm/`; la raíz permanece sin redirect.
- `home/crm/releases/0.0.1/bootstrap/app.php` configura `home/public_html/crm/` como ruta pública.
- `home/public_html/crm/index.php` resuelve el release desde `home/crm/current/` con la profundidad del nuevo subdirectorio.
- La URL pública toma host, protocolo y subdirectorio de la solicitud. `APP_URL` es fallback para procesos sin solicitud.
- Se requiere Apache o LiteSpeed. Un `.htaccess` bajo `crm/` se agregará/configurará solo tras verificar que el hosting permite y requiere esas reglas.

## Estado local vigente — 2026-11-24

La estructura física quedó agrupada en `home/crm/app/`, `home/crm/legacy/`, `home/crm/releases/` y `home/crm/shared/`. En Windows, `home/crm/current` es una junction local hacia `home/crm/releases/0.0.2/`; el symlink de producción y la configuración del hosting quedan pendientes de verificación.

## Estado técnico de login y assets — 2026-11-24

El front controller en `home/public_html/crm/index.php` carga el release activo por `home/crm/current/`. `bootstrap/app.php` apunta el public path a `home/public_html/crm/`, donde se encuentra el manifiesto Vite. La vista de login tiene control local para mostrar/ocultar contraseña y estado de envío. La suite focalizada pasó con 14 tests/214 assertions; el hosting de producción no se modificó.