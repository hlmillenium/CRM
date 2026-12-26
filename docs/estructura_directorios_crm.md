# Estructura de directorios del CRM

> **Actualización documental 2026-12-10:** La organización solicitada para GitHub usa `HOME/crm/app/`, `WWW/crm/app/` y `LEGACY/`. Nota 2026-12-25: el material histórico `LEGACY/` fue movido a `../CRM_PRIVATE/LEGACY/`, fuera de Git y del workspace; ver `AGENTS.md` §2.4 y §2.5. La ruta privada definitiva para `.env` es `<HOME físico del CRM>/.config/.env`. La localización privada es el nuevo paso 1; acceso, `.env` y `.crypto` pasan a los pasos 2, 3 y 4. Las referencias posteriores a rutas o números anteriores son históricas. Las adaptaciones de código y pruebas siguen pendientes.


Fecha: 2026-12-09. Repositorio: `hlmillenium/CRM`.

## Regla de trabajo

Respetar esta estructura al crear, modificar o mover archivos. Cualquier cambio de estructura autorizado debe reflejarse aquí y en las referencias correspondientes. Las instrucciones más recientes del usuario y las reglas de seguridad aplicables prevalecen. Esta documentación no autoriza por sí sola movimientos, cambios de código, despliegues ni cambios de datos.

En esta documentación, `HOME` y `WWW` son marcadores lógicos / abreviaturas de uso documental: representan respectivamente el HOME físico de la cuenta (directorio privado) y su árbol público/DocumentRoot. La ruta real puede ser Windows, Linux, FreeBSD, macOS u otro sistema; no se asume un sistema operativo ni una ruta concreta, y no se deben asumir como nombres literales de directorios en el servidor. En el repositorio de GitHub, las carpetas `HOME/` y `WWW/` son etiquetas de referencia o ejemplo de esa separación privado/público. En tiempo de ejecución, `__DIR__` es la ruta física del archivo PHP que se está ejecutando: el instalador resuelve `WWW/` como `__DIR__` y registra la ruta física del `HOME` real (indicada por el usuario y validada) en `home_dir.php`.

## Directorios de directivas y documentación en GitHub

```text
CRM/
├── AGENTS.md                  Directivas generales
├── agents/                    Agentes y pautas por especialidad
├── skills/                    Procedimientos especializados
├── specs/                     Especificaciones y decisiones técnicas
├── docs/                      Manuales y documentación
│   ├── manuales/              Uso y administración
│   └── desarrollo/            Arquitectura, directivas, procesos y funciones
├── dev_state/
│   ├── improvements/          Propuestas y mejoras
│   ├── manuals/               Manuales de desarrollo
│   ├── questions/             Preguntas y decisiones pendientes
│   ├── snapshots/             Snapshots de continuidad
│   └── sqlite/                Documentación de SQLite auxiliar
├── snapshots/                 Otros snapshots técnicos
└── home/                      Aplicación privada y entrada pública
```

Las carpetas anteriores fueron comprobadas en la rama `main`; el diagrama es una selección y no un inventario completo. No utilizar `temp/` ni archivos `*.md.bak` como fuentes ordinarias; conservarlos según AGENTS.md.

## Estructura objetivo acordada para el sistema

```text
HOME/
├── .crm/                         Datos privados persistentes previstos
│   ├── .env                      APP_KEY y configuración
│   ├── .crypto                   Otras claves del CRM
│   ├── instalador/acceso/        Acceso temporal
│   └── storage/                  Almacenamiento persistente
├── crm_backup/                   Respaldos independientes
├── crm/                          Código privado
│   ├── current/                  Referencia a versión principal, si se usa
│   ├── descargas/                Paquetes del instalador conservados por ejecución
│   │   └── <fecha_hora>/         instalador.zip, crm.zip y checksums.txt
│   ├── releases/
│   │   ├── 0.0.2/
│   │   │   ├── installer/        Instalador de 0.0.2
│   │   │   ├── app/              CRM de 0.0.2
│   │   │   ├── vendor/
│   │   │   └── ...
│   │   └── 0.0.3/                Ejemplo de otra versión
│   │       ├── installer/
│   │       ├── app/
│   │       ├── vendor/
│   │       └── ...
│   └── legacy/
WWW/                              DocumentRoot (etiqueta de repositorio/ejemplo)
└── crm/                          <raíz pública> con todos los componentes del CRM
    ├── instalador.php            Único archivo PHP de la fase primaria (__DIR__ = <raíz pública>)
    ├── releases/                 Contenedor de versiones públicas
    │   ├── 0.0.2/
    │   │   ├── instalador2/      Código PHP nativo de la fase posterior
    │   │   │   └── installer.php Entrada pública versionada de instalador2
    │   │   ├── app/              Entradas y recursos públicos de CRM de la versión
    │   │   ├── assets/
    │   │   ├── build/
    │   │   ├── images/
    │   │   └── ...               CSS, JS y recursos de esa versión
    │   └── 0.0.3/                Ejemplo de otra versión pública
    │       ├── instalador2/
    │       │   └── installer.php
    │       ├── app/
    │       ├── assets/
    │       └── ...
    ├── .config/home_dir.php      Mapa de instalación CRM_INSTALL_HOME_V2 (0600, 404 directo)
    ├── index.php                 Entrada general; redirige a la versión principal
    └── ...                       Recursos públicos generales
```

> **Actualización 2026-12-25 — contrato de despliegue:** por la convención aprobada, todos los componentes públicos del CRM se instalan bajo la misma `<raíz pública>` (`WWW/crm/` en este ejemplo) sin moverlos a otra raíz. `instalador.php` es un archivo único directamente en `<raíz pública>/`; la entrada pública de instalador2 y los recursos públicos de cada versión viven bajo `<raíz pública>/releases/<versión>/`. Las carpetas `WWW/instalador1/`, `WWW/instalador2/` y `WWW/crm/` de versiones anteriores del repositorio son ubicaciones de empaquetado/origen, no el contrato de despliegue; su alineación con esta distribución está pendiente. La `<raíz pública>` se detecta con `realpath(__DIR__)` de `instalador.php`, se contrasta con `realpath(DOCUMENT_ROOT)` y el usuario confirma `routes.public_url_path` (por ejemplo `/crm/` o `/sistema/crm/`). Instalador1 construye su enlace final como `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`.

CRM e instalador se entregan juntos con un mismo número de versión; cada versión pública de CRM bajo `<raíz pública>/releases/<versión>/` corresponde a su release privada y dispone de sus propios recursos. Varias versiones pueden estar activas simultáneamente mediante URLs diferentes. La entrada general `<raíz pública>/index.php` redirige a una versión principal seleccionada desde el mapa de instalación o la fuente común definida. `instalador.php` es el único archivo PHP de la fase primaria y `<raíz pública>/releases/<versión>/instalador2/` contiene la fase posterior en PHP nativo. `current/`, si se utiliza, puede identificar la versión principal y no debe impedir el acceso directo a las demás versiones; el mapa de instalación es la fuente de verdad para resolver release privada y rutas públicas. El bootstrap conserva los ZIP descargados y sus checksums bajo `HOME/crm/descargas/<fecha_hora>/`; el usuario puede borrarlos manualmente para liberar espacio. La configuración privada y el almacenamiento persistente se prevén en `HOME/.crm/`; los respaldos tienen su propio lugar en `HOME/crm_backup/`. No se publican en `WWW/`.

El instalador de primer nivel conserva su independencia de Laravel y Composer; compartir una release no implica depender de ellos. No editar normalmente `vendor/`: contiene Laravel y dependencias PHP. `app/`, `routes/`, `resources/`, `config/` y `bootstrap/` son partes del proyecto Laravel que pueden requerir cambios. Los recursos compilados de interfaz pueden generarse con npm/Vite y no necesariamente están en `vendor/`.

**Directiva aprobada el 2026-12-21 (actualizada el 2026-12-25):** `instalador1` es un único archivo `instalador.php` PHP nativo; `instalador2` es PHP nativo con uno o varios archivos. En el despliegue, la entrada pública versionada de instalador2 es `<raíz pública>/releases/<versión>/instalador2/installer.php`; el código privado de CRM reside en la raíz privada y las entradas/recursos públicos de CRM bajo la misma `<raíz pública>` en `releases/<versión>/`. En el repositorio, las carpetas `WWW/instalador1/`, `WWW/instalador2/` y `WWW/crm/` son etiquetas de origen/ejemplo que deben alinearse con el empaquetado; no describen rutas de ejecución. El instalador debe resolver y mostrar las rutas relativas al DocumentRoot y físicas antes de actuar, y confirmar la raíz pública con el usuario. No mover ni publicar código CRM privado, `.env`, `.crypto`, `vendor/` o almacenamiento privado.

### Mapa de instalación y resolución de rutas — 2026-12-25

- `<raíz pública>/.config/home_dir.php` es el mapa único de la instalación, formato objetivo `CRM_INSTALL_HOME_V2`. Guarda `home` (raíz privada), `config_dir`, `storage_dir`, `routes.document_root`, `routes.public_root`, `routes.public_url_path`, `routes.installer_directory`, `releases`, `active_release`, `remote_ip` y `created_at`. No contiene secretos.
- Debe ser un archivo regular, legible, sin enlaces simbólicos y con permisos `0600`; responde 404 a acceso HTTP directo y el servidor web debe denegar `.config/`.
- **Instalador2:** la entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` deriva `<raíz pública>` con un desplazamiento fijo de tres niveles (`dirname(__DIR__, 3)`), sin búsqueda iterativa en ancestros ni `REQUEST_URI`/`SCRIPT_NAME`; lee `<raíz pública>/.config/home_dir.php` con formato `CRM_INSTALL_HOME_V2`, valida que `routes.public_root` coincida con la raíz derivada y continúa con su lógica de fase 2. El despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`. El servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar el acceso directo a `security.php`, `preflight.php`, `version.json` y demás archivos internos; las entradas y recursos públicos de CRM bajo `<raíz pública>/releases/<versión>/` se rigen por su contrato de entradas públicas. **Estado actual (actualizado el 2026-12-26):** `WWW/instalador2/releases/0.0.2/installer.php` lee y valida localmente `CRM_INSTALL_HOME_V2` (incluido `routes.public_root` frente a la raíz derivada) y completa de forma atómica `storage_dir`, `releases` y `active_release`; `preflight.php` y `security.php` consumen el mapa sin inferencias de layout anterior. El bloqueo HTTP de archivos internos, el wizard completo, la alineación del empaquetado y la verificación en hosting siguen pendientes de implementar y verificar.
- **Laravel web:** la entrada pública lee el mapa desde una ruta relativa fija a su ubicación, valida `routes.public_root`, resuelve la release con `releases`/`active_release` y define `CRM_PRIVATE_ROOT`, `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT` y `CRM_PUBLIC_URL_PATH` antes de cargar `vendor/autoload.php` y `bootstrap/app.php`. `bootstrap/app.php` aplica `useEnvironmentPath(CRM_CONFIG_DIR)`, `loadEnvironmentFrom('.env')`, `useStoragePath(CRM_STORAGE_DIR)` y `usePublicPath(CRM_PUBLIC_ROOT)`; no usa `dirname`/`basename` ni `public_html/crm`/`shared/storage` como inferencias. Los `config/*.php` de Laravel permanecen en la release.
- **Laravel CLI:** `artisan` y demás puntos de entrada cargan el mismo mapa mediante el layout privado fijo o una ruta privada generada, definen las mismas constantes y fallan de forma controlada si falta el mapa.
- **Caché y storage:** si existe `bootstrap/cache/config.php`, Laravel no relee `.env`; tras cambiar `.env`, rutas o storage se limpia y regenera la caché. `storage_dir` debe existir con `framework/views`, `framework/sessions`, `framework/cache` y `logs` escribibles. El public path debe apuntar al directorio de la release con los assets compilados. Véase [manual de instalación](manual_instalacion.md) y [configuración privada](desarrollo/directivas/instalador/03_configuracion_privada.md).

## Compatibilidad de la base de datos

Las versiones simultáneas que compartan una base deben mantener compatibilidad hacia atrás: revisar lecturas, escrituras y datos compartidos; evitar cambios de esquema incompatibles con versiones activas y verificar cada versión contra el esquema actualizado antes de activarla. La compatibilidad de sesiones y archivos compartidos también debe diseñarse y probarse. Las modificaciones en la base requieren su autorización aplicable.

## Estado verificado y transición

- **Estado anterior a la implementación del versionado público:** en GitHub, el instalador nativo se encuentra en `home/crm/releases/0.0.2/installer/`; la entrada pública carga `home/crm/current/installer/preflight.php`. La carpeta `current/` registrada en GitHub contiene una copia idéntica para representar la release activa; al actualizar la release deben mantenerse sincronizadas mientras `current/` sea una carpeta física. **Sincronizado el 2026-12-26:** `HOME/crm/current/` se alineó con `HOME/crm/app/` (commit `d705467`, publicado en `main`) y ambos quedaron idénticos; `current/version.json` recuperó el booleano `desarrollo`.
- La directiva del 2026-12-21 usaba `WWW/instalador1/`, `WWW/instalador2/`, `HOME/crm/` y `WWW/crm/` como estructura objetivo de repositorio; el contrato de despliegue actualizado el 2026-12-25 exige todos los componentes públicos bajo la misma `<raíz pública>` con versiones en `releases/<versión>/` (véase arriba). La reorganización local descrita abajo no cambia el servidor.
- En la revisión anterior, `home/public_html/crm/` contenía `index.php`, `installer.php`, `acceso.css`, `assets/`, `build/` e `images/` sin subdirectorios por versión. Esa observación es histórica. La entrada antigua `WWW/crm/app/installer.php` se retiró localmente; la validación previa está ahora en `WWW/instalador1/instalador.php` y la release de diagnóstico en `WWW/instalador2/`.
- Las rutas objetivo de configuración son `<HOME físico del CRM>/.config/.env` y `<HOME físico del CRM>/.config/.crypto`; las rutas objetivo restantes son `home/.crm/instalador/acceso/`, `home/.crm/storage/` y `home/crm_backup/`. Deben implementarse y verificarse en cada entorno; su existencia en el servidor no está comprobada.
- El código revisado todavía puede utilizar `home/crm/shared/.env` y `home/crm/shared/storage/`; la prueba de acceso anterior utiliza `home/crm/config/instalador/acceso/`. No mover ni eliminar sus contenidos antes de planificar y verificar la transición.
- La naturaleza y destino de `current`, los permisos y la configuración efectiva deben verificarse en el servidor. Las observaciones de GitHub no demuestran su estado en cPanel.
- El paquete de prueba de acceso usa una entrada pública separada de `installer.php`; no implica que se haya integrado o validado el instalador completo.

Antes de aplicar la transición, revisar referencias, compatibilidad, permisos y pruebas de las rutas existentes; preservar los datos, configuraciones y claves. Las pruebas y operaciones de instalación requieren sus autorizaciones aplicables. No crear una APP_KEY nueva para sustituir una existente sin evaluar su impacto.

### Reorganización local del instalador — 2026-12-21

- `WWW/instalador1/instalador.php` contiene el gate autónomo de instalación previa. No tiene helpers PHP externos.
- `WWW/instalador2/index.php` permanece en el repositorio como selector de releases desde `WWW/instalador2/releases/<versión>/`, leyendo el `version.json` de cada release; el despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`.
- La release local `0.0.2` contiene el diagnóstico nativo anterior (`preflight.php` y `security.php`). La copia de trabajo `WWW/instalador2/source/` fue retirada el 2026-12-25: `security.php` era byte-idéntico a la release y `preflight.php` idéntico salvo un comentario, por lo que ambos eran duplicados.
- El código de instalador se retiró de `HOME/crm/app/installer/`, `HOME/crm/current/installer/` y `WWW/crm/app/installer.php`. La entrada del sitio enlaza a instalador1.
- En la implementación local actual de instalador1, el HOME registrado se usa directamente como raíz privada y las claves de confirmación se guardan en `<HOME ingresado>/.config/install/`; no deben versionarse. El archivo local `.gitignore` de ese directorio excluye `*.key`. La ubicación definitiva para configuración y claves es `<HOME físico del CRM>/.config/` (`.env` y `.crypto`); véase [estado de configuración de instalador1](desarrollo/directivas/instalador/estado_configuracion_instalador1.md).
- El wizard completo de instalador2 y la comprobación funcional en un hosting real siguen pendientes.

## Referencias y diferencias históricas

`AGENTS.md` contiene referencias anteriores a `home/crm/installer/` y `shared/.env`. Se conservan como antecedentes del estado anterior; para la organización objetivo prevalece la decisión posterior recogida aquí y en la directiva del 2026-12-09. Las especificaciones de instalación conservan decisiones funcionales y de seguridad que deben revisarse junto con esta estructura. La ubicación física implementada en GitHub no acredita que el instalador esté terminado ni que sus controles hayan pasado pruebas.

## Documentación de manuales, procesos y funciones

- `docs/manuales/` agrupa manuales de usuario, administración, instalación y mantenimiento. Los manuales anteriores se conservan en sus rutas actuales mientras no se autorice su traslado.
- `docs/desarrollo/arquitectura/` y `directivas/` agrupan información de desarrollo; `docs/desarrollo/funciones.md` es el índice general de funciones propias.
- `docs/desarrollo/modulos/<tema>/procesos/` documenta paso a paso el funcionamiento; `funciones/` contiene una ficha por función o método propio, con contrato, ubicación, efectos, estado y límites.
- El catálogo inicial abarca las funciones nativas del instalador de la release 0.0.2; no representa un inventario completo. Cada ficha debe reflejar el código verificado y distinguir el estado implementado del propuesto.

- `docs/desarrollo/directivas/instalador/README.md` es el índice de las directivas del instalador; cada fase cuenta con su propio Markdown y estado de implementación.

## Archivos privados de configuración y claves

La ubicación acordada es `<HOME físico del CRM>/.config/.env` para APP_KEY y configuración, y `<HOME físico del CRM>/.config/.crypto` para las demás claves criptográficas del CRM. Son dos archivos distintos al mismo nivel. El catálogo de claves de `.crypto` y su formato siguen pendientes; no se deben regenerar claves existentes. Estas rutas aún requieren integración y verificación.
