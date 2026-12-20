> **Actualización documental 2026-12-19:** Se entregan dos ZIP. El usuario descomprime manualmente el ZIP del instalador PHP nativo; el instalador descomprime el ZIP de la aplicación. En el paso 1 se muestra el subdirectorio público donde se extrajo (por ejemplo `crm`, `crm2` o `pgm`), su ruta relativa al DocumentRoot y su ruta física; se solicita la ruta física del HOME, se preparan directorios y se registra la configuración dinámica. Paso 2: `.env`; paso 3: `.crypto`; paso 4: base de datos. El usuario habilita temporalmente `o+w` en los directorios requeridos; al finalizar, el instalador aplica `o-w` a los directorios del CRM, salvo los necesarios para logs, sesiones, caché y almacenamiento. La implementación y las pruebas siguen pendientes.

Fecha: 2026-12-09. Repositorio: `hlmillenium/CRM`.

## Regla de trabajo

Respetar esta estructura al crear, modificar o mover archivos. Cualquier cambio de estructura autorizado debe reflejarse aquí y en las referencias correspondientes. Las instrucciones más recientes del usuario y las reglas de seguridad aplicables prevalecen. Esta documentación no autoriza por sí sola movimientos, cambios de código, despliegues ni cambios de datos.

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

## Estructura objetivo vigente del paquete y las rutas

Las ubicaciones cambian por instalación. El directorio público del CRM se encuentra bajo el DocumentRoot y se identifica por ruta relativa y física. HOME es la ruta física privada que se solicita al usuario.

```text
<DocumentRoot>/<subdirectorio público CRM>/
├── .config/
│   └── home_dir.php             Rutas dinámicas; bloquear descarga directa
└── app/                          Entradas y recursos públicos del CRM

<HOME físico del CRM>/
├── .config/
│   ├── .env                      Configuración y APP_KEY
│   └── .crypto                   Claves propias del CRM
├── app/                          Código y releases privadas
└── storage/                      Logs, sesiones, caché y otros datos runtime
```

El usuario extrae manualmente el ZIP autónomo del instalador. En el paso 1 se muestra la ubicación pública, se solicita HOME físico, se preparan los directorios y se guardan las ubicaciones en `<directorio público CRM>/.config/home_dir.php`. Luego el usuario carga el ZIP de la aplicación y el instalador lo descomprime en el destino configurado.

El usuario concede temporalmente `o+w` a los directorios requeridos. Al terminar toda la instalación, el instalador quita el permiso de escritura de `others` (`o-w`) en los directorios del árbol CRM y conserva escritura únicamente en las rutas runtime necesarias. No cambia permisos fuera del árbol CRM.

El instalador inicial es PHP nativo y no depende de Composer, Laravel, Node ni herramientas de compilación. Esta estructura y flujo son objetivos documentales; la integración y validación en hosting siguen pendientes.

## Compatibilidad de la base de datos

Las versiones simultáneas que compartan una base deben mantener compatibilidad hacia atrás: revisar lecturas, escrituras y datos compartidos; evitar cambios de esquema incompatibles con versiones activas y verificar cada versión contra el esquema actualizado antes de activarla. La compatibilidad de sesiones y archivos compartidos también debe diseñarse y probarse. Las modificaciones en la base requieren su autorización aplicable.

## Estado verificado y transición — antecedentes históricos

- **Estado anterior a la implementación del versionado público:** en GitHub, el instalador nativo se encuentra en `home/crm/releases/0.0.2/installer/`; la entrada pública carga `home/crm/current/installer/preflight.php`. La carpeta `current/` registrada en GitHub contiene una copia idéntica para representar la release activa; al actualizar la release deben mantenerse sincronizadas mientras `current/` sea una carpeta física.
- La antigua ubicación `home/crm/installer/` fue retirada del repositorio al trasladar sus archivos a la release y a la copia `current/`. Esto no realiza cambios en el servidor.
- En la revisión anterior, `home/public_html/crm/` contiene `index.php`, `installer.php`, `acceso.css`, `assets/`, `build/` e `images/` sin subdirectorios por versión. La estructura pública versionada y las redirecciones son la decisión objetivo; aún deben implementarse y probarse.
- Las rutas objetivo son `home/.crm/.env`, `home/.crm/.crypto`, `home/.crm/instalador/acceso/`, `home/.crm/storage/` y `home/crm_backup/`. Deben implementarse y verificarse en cada entorno; su existencia en el servidor no está comprobada.
- El código revisado todavía puede utilizar `home/crm/shared/.env` y `home/crm/shared/storage/`; la prueba de acceso anterior utiliza `home/crm/config/instalador/acceso/`. No mover ni eliminar sus contenidos antes de planificar y verificar la transición.
- La naturaleza y destino de `current`, los permisos y la configuración efectiva deben verificarse en el servidor. Las observaciones de GitHub no demuestran su estado en cPanel.
- El paquete de prueba de acceso usa una entrada pública separada de `installer.php`; no implica que se haya integrado o validado el instalador completo.

Antes de aplicar la transición, revisar referencias, compatibilidad, permisos y pruebas de las rutas existentes; preservar los datos, configuraciones y claves. Las pruebas y operaciones de instalación requieren sus autorizaciones aplicables. No crear una APP_KEY nueva para sustituir una existente sin evaluar su impacto.

## Referencias y diferencias históricas

`AGENTS.md` contiene referencias anteriores a `home/crm/installer/` y `shared/.env`. Se conservan como antecedentes del estado anterior; para la organización objetivo prevalece la decisión posterior recogida aquí y en la directiva del 2026-12-09. Las especificaciones de instalación conservan decisiones funcionales y de seguridad que deben revisarse junto con esta estructura. La ubicación física implementada en GitHub no acredita que el instalador esté terminado ni que sus controles hayan pasado pruebas.

## Documentación de manuales, procesos y funciones

- `docs/manuales/` agrupa manuales de usuario, administración, instalación y mantenimiento. Los manuales anteriores se conservan en sus rutas actuales mientras no se autorice su traslado.
- `docs/desarrollo/arquitectura/` y `directivas/` agrupan información de desarrollo; `docs/desarrollo/funciones.md` es el índice general de funciones propias.
- `docs/desarrollo/modulos/<tema>/procesos/` documenta paso a paso el funcionamiento; `funciones/` contiene una ficha por función o método propio, con contrato, ubicación, efectos, estado y límites.
- El catálogo inicial abarca las funciones nativas del instalador de la release 0.0.2; no representa un inventario completo. Cada ficha debe reflejar el código verificado y distinguir el estado implementado del propuesto.

- `docs/desarrollo/directivas/instalador/README.md` es el índice de las directivas del instalador; cada fase cuenta con su propio Markdown y estado de implementación.

## Archivos privados de configuración y claves

La directiva vigente ubica los archivos privados en `<HOME físico del CRM>/.config/`. El paso 1 registra dinámicamente HOME y esta ruta en `<directorio público CRM>/.config/home_dir.php`; `.env` se prepara en el paso 2 y `.crypto` en el paso 3. AES-256-GCM para datos propios nuevos está aprobado con clave de 32 bytes, nonce de 12 bytes único por clave y etiqueta de 16 bytes; no se emplea IV fijo. El formato concreto del archivo, catálogo de claves, límites, rotación y recuperación siguen pendientes. Integración y verificación permanecen pendientes; no regenerar claves existentes.
