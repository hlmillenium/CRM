# Estructura de directorios del CRM

> **Actualización documental 2026-12-10:** La organización solicitada para GitHub usa `HOME/crm/app/`, `WWW/crm/app/` y `LEGACY/`. La ruta privada prevista para `.env` es `<raíz privada CRM>/.crm/config/.env`. La localización privada es el nuevo paso 1; acceso, `.env` y `.crypto` pasan a los pasos 2, 3 y 4. Las referencias posteriores a rutas o números anteriores son históricas. Las adaptaciones de código y pruebas siguen pendientes.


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

## Estructura objetivo acordada para el sistema

```text
home/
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
└── public_html/
    └── crm/
        ├── index.php             Redirige a la versión principal
        ├── installer.php         Redirige al instalador principal
        ├── 0.0.2/                Recursos públicos de 0.0.2
        │   ├── index.php         Entrada a release privada 0.0.2
        │   ├── installer.php     Entrada a instalador privado 0.0.2
        │   ├── assets/
        │   ├── build/
        │   ├── images/
        │   └── ...               CSS, JS y recursos de esa versión
        └── 0.0.3/                Ejemplo de otra versión pública
            ├── index.php         Entrada a release privada 0.0.3
            ├── installer.php     Entrada a instalador privado 0.0.3
            ├── assets/
            ├── build/
            ├── images/
            └── ...               CSS, JS y recursos de esa versión
```

CRM e instalador se entregan juntos con un mismo número de versión; cada versión pública corresponde a su release privada y dispone de sus propios recursos. Varias versiones pueden estar activas simultáneamente mediante URLs diferentes. Las entradas generales `index.php` e `installer.php` redirigen al CRM y al instalador de una única versión principal seleccionada, desde una fuente común de selección por definir. `current/`, si se utiliza, puede identificar la versión principal y no debe impedir el acceso directo a las demás versiones. El bootstrap del instalador conserva los ZIP descargados y sus checksums bajo `crm/descargas/<fecha_hora>/`; el usuario puede borrarlos manualmente para liberar espacio. La configuración privada y el almacenamiento persistente se prevén en `.crm/`; los respaldos tienen su propio lugar en `crm_backup/`. No forman parte de una release y no se publican en `public_html`.

El instalador de primer nivel conserva su independencia de Laravel y Composer; compartir una release no implica depender de ellos. No editar normalmente `vendor/`: contiene Laravel y dependencias PHP. `app/`, `routes/`, `resources/`, `config/` y `bootstrap/` son partes del proyecto Laravel que pueden requerir cambios. Los recursos compilados de interfaz pueden generarse con npm/Vite y no necesariamente están en `vendor/`.

## Compatibilidad de la base de datos

Las versiones simultáneas que compartan una base deben mantener compatibilidad hacia atrás: revisar lecturas, escrituras y datos compartidos; evitar cambios de esquema incompatibles con versiones activas y verificar cada versión contra el esquema actualizado antes de activarla. La compatibilidad de sesiones y archivos compartidos también debe diseñarse y probarse. Las modificaciones en la base requieren su autorización aplicable.

## Estado verificado y transición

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

La ubicación acordada es `home/.crm/.env` para APP_KEY y configuración, y `home/.crm/.crypto` para las demás claves criptográficas del CRM. Son dos archivos distintos al mismo nivel. El catálogo de claves de `.crypto` y su formato siguen pendientes; no se deben regenerar claves existentes. Estas rutas aún requieren integración y verificación.
