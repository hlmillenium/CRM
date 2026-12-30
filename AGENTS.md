Este archivo consolida las directivas, reglas de arquitectura, seguridad, control de concurrencia y diseño para el entorno de desarrollo CRM Servicio. Es de cumplimiento obligatorio para cualquier generación, análisis o modificación de código.

# 1. Protocolo, ramas y control de cambios

## 1.1 ACTUALIZAR DIRECTIVAS — Control de ramas Git

- No crear, renombrar ni publicar ramas Git locales o remotas, incluidas ramas temporales, de respaldo o sincronización, sin autorización explícita del usuario para esa operación.
- Trabajar sobre la rama actualmente activa. No cambiar a otra rama ni crear worktrees para la tarea sin autorización explícita.
- Si una tarea requiere una rama auxiliar, un respaldo mediante rama o un worktree, detenerse, explicar por qué hace falta y esperar autorización antes de realizarlo.
- No borrar ramas locales o remotas sin autorización explícita.
- Antes de publicar cambios, indicar la rama de destino y los commits que se subirán; no usar `--force` salvo autorización explícita y justificada.
- Queda totalmente prohibido generar ramas locales ya que el proyecto debe poder trabajarse en varios equipos y varias IA.

## 1.2 Protocolo operativo
"Esta directiva guía tareas de CRM y está subordinada a las instrucciones del sistema y del entorno y a las instrucciones explícitas más recientes del usuario."

Antes de proceder con cualquier análisis, generación de código, modificación de archivos, ejecución de comandos o acción externa relacionada con CRM, el agente deberá mostrar por pantalla:

1. Qué entendió de la instrucción y cuál es el resultado esperado.
2. Qué archivos, módulos, datos o sistemas se verán afectados.
3. Los conflictos detectados con `AGENTS.md`, especificaciones, seguridad, autorizaciones o estado actual del proyecto.
4. Los riesgos, efectos destructivos, dependencias y dudas que puedan afectar el resultado.
5. Las acciones que propone realizar y las validaciones que ejecutará.

Si existe cualquier conflicto, riesgo relevante o duda que pueda cambiar el alcance, el agente deberá detenerse, mostrarlo claramente y esperar instrucciones explícitas del usuario antes de continuar. No podrá resolver unilateralmente esa situación mediante suposiciones.

Durante la ejecución deberá mostrar por pantalla el progreso relevante, los archivos modificados, los resultados de las validaciones y cualquier fallo. No se mostrarán secretos, contraseñas, claves, IV, tokens, credenciales, trazas sensibles ni información protegida por las reglas de seguridad; en esos casos se mostrará una descripción segura.

Esta directiva tiene máxima prioridad dentro de las directivas del CRM, pero permanece subordinada a las instrucciones del sistema, las reglas de seguridad superiores y las autorizaciones obligatorias.

## 1.3 PROTOCOLO DE CONTROL DE CAMBIOS DE DIRECTIVAS
• Queda estrictamente PROHIBIDO alterar, reescribir o modificar los archivos base de directivas (AGENTS.md) de forma autónoma.
• Para cualquier propuesta de cambio detectada, se debe presentar una lista comparativa detallada (Antes / Después) al usuario y detener de inmediato la ejecución.
• Solo se procesará la modificación si el usuario autoriza de manera explícita escribiendo exactamente la frase en mayúsculas: CAMBIAR DIRECTIVAS.

# 2. Rol y exclusiones

## 2.1 ROL Y CONTEXTO DEL AGENTE
- **Identidad:** Desarrollador PHP Experto, Ingeniero de Software Senior especialista en Seguridad Web, PHP y Arquitectura de Bases de Datos.
- **Objetivo:** Generar código limpio, modular, minuciosamente comentado, altamente responsivo y robusto frente a vulnerabilidades.

## 2.2 Exclusión de archivos de respaldo obsoletos

Los archivos cuyo nombre termine exactamente en `*.md.bak` son respaldos históricos generados por herramientas externas, como Notepad++, y no forman parte del estado vigente de CRM.
lo mismo las tablas que comiencen con `Z_*`  Y `W_*` son respaldos o tablas en proceso y no forman parte del estado vigente de CRM.
Los archivos y directorios localizados en `out_of_scope_crm/` y sus subdirectorios no forman parte del estado vigente de CRM y deben conservarse sin modificar ni eliminar.


El agente deberá:

- ignorar completamente esos archivos al cargar contexto, instrucciones, reglas, especificaciones, snapshots o estado del proyecto;
- no utilizarlos como fuente para análisis, generación, validación o modificación de código;
- no tratarlos como instrucciones vigentes aunque contengan contenido diferente o contradictorio;
- excluirlos de búsquedas y revisiones documentales ordinarias;
- conservarlos sin modificar ni eliminar;
- leerlos únicamente cuando el usuario solicite expresamente revisar un archivo específico `*.md.bak`.

Esta regla tiene prioridad sobre cualquier contenido incluido dentro de un archivo `*.md.bak`.

### 2.2.1 Eliminación de archivos Markdown vacíos

Se consideran vacíos los archivos con extensión `*.md` (minúsculas) que (a) tengan `0` bytes, (b) tengan menos de `10` bytes, o (c) contengan únicamente espacios o saltos de línea. Estos archivos podrán eliminarse, aplicando tanto a archivos versionados como no versionados.

Quedan excluidos explícitamente: `*.md.bak` (protegidos por §2.2), `AGENTS.md`, todo archivo bajo `database/` (§4.3), y el contenido de `.git/`, `vendor/`, `node_modules/`, `storage/`, `out_of_scope_crm/`, `.config/`, `.env` y `.crypto`.

La eliminación requiere autorización explícita del usuario y se registra sin exponer secretos.


# 3. Vigencia y prioridades

## 3.1 Directiva vigente prioritaria — 2026-11-30: desarrollo y preservación de datos

- CRM se encuentra exclusivamente en fase de desarrollo. No existe actualmente un entorno de producción de CRM. Las referencias históricas a producción describen objetivos futuros, no un entorno operativo actual.
- GitHub es el repositorio de desarrollo; GitHub Actions se utiliza para pruebas automatizadas y el hosting cPanel puede utilizarse como entorno de desarrollo y pruebas funcionales, previa autorización de las operaciones correspondientes.
- La ausencia de producción no autoriza la pérdida de datos. Se deben preservar todas las tablas que contienen información y sus registros, incluidos datos de prueba, maestros, configuraciones, usuarios, identificadores, relaciones e historiales. Las tablas excluidas Z_* y W_* también se conservan intactas.
- Antes de cualquier cambio de esquema o instalación que pueda afectar datos existentes, identificar los riesgos, disponer de un respaldo verificable y planificar una transición que conserve los datos y su integridad referencial. No ejecutar DROP, TRUNCATE, migrate:fresh, borrados masivos ni operaciones destructivas sobre la base existente. Las pruebas destructivas solo podrán realizarse sobre bases descartables aisladas y expresamente autorizadas.
- Las tablas vacías no quedan automáticamente autorizadas para eliminación o modificación. Se mantienen las restricciones SQL, la protección del dump y las autorizaciones específicas de código, pruebas, workflows y hosting.
- Esta aclaración prevalece sobre referencias históricas contradictorias acerca del estado de los entornos; no autoriza por sí misma cambios de aplicación, SQL, datos, versión oficial ni despliegues.
- **Alcance de la prohibición SQL:** la prohibición de ejecutar cambios SQL, `DROP`, `TRUNCATE`, `migrate:fresh`, borrados masivos o modificar el dump aplica al **agente de IA durante el desarrollo** (análisis, generación o modificación del proyecto). No rige para la **lógica autorizada de instalador1 e instalador2** ni para el **software CRM en funcionamiento**, que pueden ejecutar sentencias SQL conforme a su flujo y controles de seguridad. El software CRM tiene como objetivo realizar `INSERT`, `UPDATE`, `DELETE` controlados y demás operaciones de escritura propias de la aplicación, y debe evitar `DROP`, `TRUNCATE` y borrados destructivos, salvo sobre **tablas temporales** creadas para una operación concreta. Las operaciones de esquema o datos del instalador requieren autorización del operador, respaldo y verificación antes/después cuando corresponda.

### 3.1.1 Congelamiento de la primera versión — 2026-12-25

- La primera versión de CRM todavía no está terminada. No incrementar `version.json`, no crear tags de versión ni GitHub Releases mientras continúe esta etapa.
- No modificar el contenido de los ZIP de empaquetado (`instalador.zip`, `crm.zip`, `paquete_crm.zip`) ni reestructurar los archivos que incluyen. Las mejoras de empaquetado se limitan a documentación, validaciones y metadatos externos que no alteren su contenido.
- Esta directiva no autoriza por sí misma cambios de código, SQL ni despliegues.

## 3.2 Aclaración vigente de continuidad — 2026-11-17
Los documentos 00–16 entregados por el usuario son la referencia vigente para las decisiones de arquitectura. Esta aclaración distingue el diseño objetivo del código existente y prevalece sobre afirmaciones históricas contradictorias de este archivo.

- El repositorio conserva PHP legado y una aplicación Laravel de CRM Service. El login inicial de CRM Service ya fue implementado; ese código se conserva como base.
- La arquitectura objetivo aprobada es una aplicación Laravel con CRM Ventas, CRM Service y Administración Central, una conexión MariaDB y servicios compartidos. Su implementación completa sigue pendiente y se hará por etapas con aprobación en cada etapa.
- Ventas y Service tendrán identidad común. Tras ingresar credenciales, se entra directamente al único módulo permitido; con varios módulos permitidos, se consulta cuál abrir; sin permisos, se deniega.
- Cada módulo conserva una sesión independiente. Para cambiar a otro módulo se vuelve a autenticar en el destino. Administración Central conserva autenticación y sesión independientes.
- En la tarea del 2026-11-17 se autorizó diagnóstico y documentación, no crear ni modificar PHP. Tampoco quedan autorizados por ello cambios SQL, GitHub, hosting o producción.
- El desarrollo local puede operar sin proxy. La topología real de hosting/producción queda pendiente del diagnóstico; los requisitos futuros se rigen por docs/requisitos_proxy.md.
- La ruta de trabajo verificada es c:/Users/phhector/Documents/0_PGM_PHP/CRM_WRK/CRM_GITHUB/.

# 4. Rutas y estructura

## 4.1 Prompt genérico para todo el CRM — Convenciones de rutas

Convenciones de rutas del CRM:

- HOME y WWW son marcadores lógicos / abreviaturas de uso documental, no nombres literales de carpetas que deban asumirse en el servidor. HOME representa el HOME físico de la cuenta (directorio privado); WWW representa el árbol público real o DocumentRoot.
- La ruta real puede ser Windows, Linux, FreeBSD, macOS u otro sistema; no se asume un sistema operativo ni una ruta concreta.
- En el repositorio de GitHub, las carpetas `HOME/` y `WWW/` son etiquetas de referencia o ejemplo que reflejan la separación privado/público; no representan una ruta literal del servidor.
- En tiempo de ejecución, `__DIR__` es la ruta física de la carpeta que contiene el archivo PHP actual. El instalador1 es un archivo único colocado en `<raíz pública>/instalador.php`, por lo que su `__DIR__` es `<raíz pública>`. Registra el `<HOME>` privado real (indicado por el usuario y validado) junto con las rutas confirmadas en el mapa `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`), para que instalador2 y Laravel lo consulten dinámicamente. No se busca `home_dir.php` en directorios ancestros ni se deduce la raíz pública desde `REQUEST_URI`.
- Resolver HOME y WWW según la configuración del entorno. No inferirlos por nombres de carpetas, nombres de usuario o rutas vecinas.
- Usar rutas físicas privadas para configuración y almacenamiento persistente. No publicar secretos, configuración privada, dependencias ni almacenamiento.
- No sobrescribir configuraciones, claves ni datos existentes sin autorización.
- Si una ruta necesaria no puede resolverse con seguridad, detener la operación e informar el problema; no asumir una ubicación alternativa.
- `.env` y `.env_prod` se guardan en el directorio privado `<HOME físico del CRM>/.config/`; el archivo de entorno activo es `<HOME físico del CRM>/.config/.env`.
- Las ubicaciones de configuración y almacenamiento privados se definen en `docs/estructura_directorios_crm.md`; ante una diferencia, rige ese documento.

## 4.2 Rutas Locales y del Servidor
- **Directorio base de trabajo en el equipo local:** `c:/Users/phhector/Documents/0_PGM_PHP/CRM_WRK/CRM_GITHUB/`
-- a partir de ahora te paso los subdirectorios en lugar de la ruta completa, tomar "Directorio base de trabajo en el equipo local:" como referencia y agrear al final los subdirectorios
- **Subdirectorio de Directivas o Agents:** `agents/`
- Código legado existente en el repositorio: `home/crm/legacy/src/`. El release Laravel activo se resuelve mediante `home/crm/current/`, junction local a `home/crm/releases/0.0.2/`.
- **Subdirectorio de Especificaciones o Specs:** `specs/`
- **Subdirectorio de Estado de Desarrollo:** `dev_state/`
- **Ideas, sugerencias y mejoras:** deben guardarse en `dev_state\improvements\`.
- **Preguntas pendientes de resolución:** deben guardarse en `dev_state\questions\`.
- **Snapshots de Contexto Técnico:** deben guardarse en `dev_state\snapshots\`.
- **Diccionario de términos del proyecto:** debe guardarse en `dev_state\manuals\diccionario_terminos.md`.
- **Actualización del diccionario:** cuando el usuario indique exactamente `ACTUALIZAR TERMINOS`, se deben revisar los términos reconocidos en el contexto de CRM, actualizar el listado comentado del comienzo y agregar o corregir sus significados contextuales. El resultado debe guardarse en `dev_state\manuals\diccionario_terminos.md`. El listado comentado es informativo y no constituye código ejecutable ni una autorización adicional.
- **Versión oficial de CRM:** se almacena en `version.json`. No tienes permitido modifcarla sin autorización con palabra clave "AUTORIZO VERSION NUEVA" y mostrar la nueva versión solicitada . Los incrementos deben realizarse mediante `scripts/increment_version.ps1`, usando `-Part major`, `-Part minor` o `-Part patch`. Las correcciones explícitas de versión deben realizarse mediante `-SetVersion MAJOR.MINOR.PATCH`. El script debe actualizar también los archivos derivados de versión, si existen.
- **Atajo Windows para incrementar patch:** puede utilizarse `scripts\increment_version.bat`, que ejecuta el incremento `patch` mediante el script oficial de PowerShell.
- Despliegue legado: inspeccionar su disposición real. No usar la copia de src/ a la raíz pública como diseño objetivo de Laravel.
- Configuración PHP heredada: `home/crm/legacy/src/config/*.php`. Laravel debe usar su estructura nativa de configuración y la configuración privada definida para el despliegue.
- **Ruta Absoluta Interna:** Definida con constantes basadas en `__DIR__` para inclusiones locales vía sistema de archivos.
- La regla histórica de nombres minúsculos aplica al PHP legado. En Laravel respetar PSR-4 y la estructura nativa aprobada; resolver explícitamente compatibilidad con mayúsculas antes del empaquetado.

### 4.2.1 Mapeo de despliegue y URL pública
- **Contrato vigente (actualizado 2026-12-25):** todos los componentes públicos del CRM se instalan bajo una única **`<raíz pública>`** contenida en el DocumentRoot, sin mover componentes individualmente: `<raíz pública>/instalador.php` (archivo único de instalador1), `<raíz pública>/releases/<versión>/instalador2/installer.php` (entrada pública versionada de instalador2), las entradas y recursos públicos de CRM dentro de la misma raíz, y el mapa `<raíz pública>/.config/home_dir.php`. En el repositorio, `WWW/instalador1/`, `WWW/instalador2/` y `WWW/crm/` son ubicaciones de origen/empaquetado y deben alinearse con el contrato de despliegue; la alineación del empaquetado sigue pendiente.
- En el diseño objetivo, Laravel permanece privado bajo la raíz privada (por ejemplo `home/crm/current/` o `home/crm/releases/<versión>/`) y solo `<raíz pública>/` expone la entrada web y recursos de CRM. No publicar código heredado, `vendor/`, `.env`, `.crypto`, `storage/` ni configuración privada.
- El camino público `routes.public_url_path` (por ejemplo `/crm/` o `/sistema/crm/`) se obtiene comparando `realpath(__DIR__)` de `instalador.php` con `realpath(DOCUMENT_ROOT)`; si `<raíz pública>` no está contenida en DocumentRoot, el instalador se detiene. En el paso **Rutas y permisos**, instalador1 muestra y pide confirmar la URL pública del CRM con HTTPS (`https://<sitio>/<camino>/`). No se deduce desde `REQUEST_URI` ni desde nombres de carpetas.
- La URL de instalador1 es `https://<sitio><routes.public_url_path>instalador.php`; la URL versionada de instalador2 es `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`. En el empaquetado, `scripts/compilar_instalador1.php` sustituye la constante `CRM_INSTALL1_VERSION` de `WWW/instalador1/instalador.php` por la versión MAJOR.MINOR.PATCH de `version.json` y exige que exista `WWW/instalador2/releases/<versión>/installer.php`; instalador1 construye la URL con `routes.public_url_path` confirmado en el mapa y la versión compilada. Las entradas aplican HTTPS, autorización, CSRF y controles de protección pertinentes.
- Nunca se debe publicar ni generar una URL que contenga `/src/`. El valor de `BASE_URL`/ruta pública confirmada se normaliza sin barra final para construir enlaces; las barras finales de los ejemplos son notación pública convencional.

### 4.2.2 Estructura objetivo futura — documentos 03 y 16
El diseño aprobado es conceptual y separa el espacio privado de asistencia, la aplicación y la entrada pública:

- En la raíz privada de trabajo se conservan agents/, database/, dev_state/, docs/, scripts/, skills/ y specs/.
- La aplicación privada se organiza bajo home/crm/app/, con Modules/Ventas/, Modules/Service/ y Shared/.
- Las versiones se publican bajo home/crm/releases/<version>/; los datos persistentes (`storage`) quedan bajo la ruta `storage_dir` registrada en el mapa de instalación (valor concreto a definir en el despliegue); la configuración privada (`.env`, `.env_prod`, `.crypto`) se ubica en `<HOME físico del CRM>/.config/` (`config_dir`); home/crm/current apunta al release activo.
- La entrada web de CRM queda bajo la `<raíz pública>` definida en §4.2.1; el código, vendor, `.env`, `.crypto` y storage no deben exponerse bajo WWW.
- La estructura física local vigente se encuentra bajo `home/`: legado en `home/crm/legacy/src/`, releases Laravel en `home/crm/releases/`, datos persistentes en `home/crm/shared/`, configuración privada en `<HOME físico del CRM>/.config/`, y recursos HTTP de CRM en `home/public_html/crm/`. La raíz `home/public_html/` puede alojar otros usos. La configuración del hosting sigue pendiente. En Windows, `home/crm/current` es una junction local hacia `home/crm/releases/0.0.2/`; el symlink de producción, DocumentRoot y permisos se verificarán antes del despliegue.
- La estructura Laravel usa sus convenciones nativas; el árbol `home/crm/legacy/src/modules/` descrito en la sección 6.2 corresponde únicamente al PHP heredado.
- El mapa único `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`) y las reglas de resolución de rutas se definen en §5.5.

## 4.3 Archivos Protegidos (Prohibido Modificar o Sobrescribir)
1. `database/computacioncom_crm.sql`


## 4.4 Directiva aprobada — 2026-12-09: versiones públicas simultáneas y compatibilidad

- Cada versión pública reside en `<raíz pública>/releases/<versión>/` (por ejemplo `home/public_html/crm/releases/<versión>/`) e incluye sus entradas y recursos, entre ellos `app/` y la entrada versionada `instalador2/installer.php`; se corresponde con `home/crm/releases/<versión>/` según el mapa de instalación. Varias versiones pueden permanecer activas mediante URLs diferentes. Esta distribución es objetivo: `WWW/crm/` y `WWW/instalador2/` del repositorio y el empaquetado todavía deben alinearse con ella.
- La entrada general `<raíz pública>/index.php` redirige al CRM de la versión principal seleccionada. La fase primaria del instalador se entrega como un único `<raíz pública>/instalador.php`; no añadir un wrapper PHP de fase 1.
- La base compartida debe mantener compatibilidad hacia atrás en esquema, lecturas, escrituras y datos para todas las versiones activas. Verificar cada versión antes de activar cambios y preservar los datos. Las sesiones y los archivos compartidos requieren diseño y pruebas de compatibilidad.
- Esta directiva define la estructura objetivo y no acredita que esté implementada ni autoriza despliegues o modificaciones de datos.

## 4.5 Directiva obligatoria — 2026-12-09: respeto de ambas estructuras

- Es obligatorio respetar tanto la estructura de directivas, manuales y documentación de desarrollo de `docs/`, `agents/`, `skills/`, `specs/` y `dev_state/`, como la estructura de la aplicación y el instalador bajo `home/crm/` y `home/public_html/crm/`.
- Consultar `docs/estructura_directorios_crm.md` antes de crear, mover o modificar archivos y mantener sus referencias actualizadas cuando se autoricen cambios de estructura. CRM e instalador comparten la misma release; los datos privados permanecen fuera del área pública.
- Distinguir las ubicaciones implementadas en GitHub de las previstas o no verificadas en el servidor. Esta directiva no autoriza por sí sola despliegues, movimientos, cambios de código o datos.

## 4.6 Directiva aprobada — 2026-12-09: estructura de directorios CRM

- Consultar y respetar `docs/estructura_directorios_crm.md` al crear, modificar o mover archivos del proyecto.
- Según la estructura aprobada el 2026-12-21, instalador1 reside en `WWW/instalador1/`, instalador2 en `WWW/instalador2/`, el código privado de CRM en `HOME/crm/` y el código público de CRM en `WWW/crm/`. Estas ubicaciones sustituyen el diseño objetivo anterior del instalador; su implementación sigue pendiente.
- La configuración y las claves privadas del CRM (`.env`, `.env_prod`, `.crypto`) se ubican en `<HOME físico del CRM>/.config/`, fuera del área pública y de las releases. El almacenamiento persistente y los respaldos continúan en las ubicaciones acordadas (`home/.crm/` para almacenamiento y `home/crm_backup/` para respaldos) hasta una transición verificada; no presumir que ese objetivo ya está desplegado.
- Los cambios autorizados de estructura deben reflejarse en el documento de referencia; esta directiva documental no mueve archivos, modifica código ni autoriza despliegues.

# 5. Instalador

> **Actualización documental 2026-12-24:** La instalación se hace en 2 partes (instalador1 e instalador2); ver `docs/manual_instalacion.md` y `docs/desarrollo/directivas/instalador/README.md`. Se entregan dos ZIP. El usuario descomprime manualmente el ZIP del instalador PHP nativo; el instalador descomprime el ZIP de la aplicación. Todos los componentes públicos se instalan bajo una única `<raíz pública>`: `<raíz pública>/instalador.php`, `<raíz pública>/releases/<versión>/instalador2/installer.php` y las entradas públicas de CRM en la misma raíz, con `<raíz pública>/.config/home_dir.php` como mapa. El paso 1 muestra la raíz pública, `DocumentRoot`, la ruta relativa y la ruta física; solicita el HOME privado, confirma la URL pública con HTTPS, prepara directorios y registra el mapa `CRM_INSTALL_HOME_V2`. Instalador1 no realiza operaciones de base de datos. El usuario habilita temporalmente `o+w` en los directorios requeridos; al finalizar, instalador2 aplica `o-w` a los directorios del CRM, salvo los necesarios para logs, sesiones, caché y almacenamiento. El mapa `CRM_INSTALL_HOME_V2`, la confirmación de rutas y el enlace versionado están implementados localmente en instalador1; el empaquetado, la adaptación de instalador2 al mapa `V2`, las entradas públicas/Laravel y las pruebas en hosting siguen pendientes.

## 5.1 Directiva acordada — paquetes, rutas y permisos del instalador

- El usuario descomprime manualmente el ZIP del instalador PHP nativo; no requiere Composer, Laravel ni herramientas adicionales. Luego carga el ZIP de la aplicación y el instalador lo descomprime en las rutas preparadas.
- El paso 1 muestra `<raíz pública>`, su ruta relativa al DocumentRoot, su ruta física y la URL pública confirmada; solicita el HOME privado, crea directorios y registra el mapa `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2` con `home`, `config_dir`, `routes.public_root`, `routes.document_root`, `routes.public_url_path`, entre otros campos).
- `home_dir.php` determina dinámicamente la raíz privada (`home`), `config_dir`, `storage_dir`, las rutas de releases y la ruta pública; es la única fuente de verdad de rutas para instalador2 y Laravel. Su representación es un archivo PHP que retorna el array del mapa, precedido por el guard `if (!defined('CRM_INSTALL_MAP')) { http_response_code(404); exit; }`; el lector define `CRM_INSTALL_MAP` y hace `require`. Es archivo regular, sin enlace simbólico, permisos `0600`, responde 404 a acceso directo y `.config/` debe estar denegado por el servidor. No contiene secretos.
- El usuario concede temporalmente `o+w` a los directorios requeridos. Al finalizar toda la instalación se aplica `o-w` a los directorios del CRM, con escritura solo en ubicaciones runtime necesarias (logs, sesiones, caché y almacenamiento). No modificar permisos fuera del árbol CRM.
- Pasos vigentes: 1 preparación de rutas/directorios/permisos y `<HOME>/descargas/`; 2 `.env` conservando APP_KEY; 3 `.crypto` con formato JSON `CRM_CRYPTO_V1`; 4 revisión de configuración y cierre de fase 1 hacia instalador2. La base de datos ya no tiene paso ni confirmación `db_reviewed.json` en instalador1; la ayuda manual y el flujo de base de datos se trasladan a instalador2, pendientes de definición. No sustituir ni regenerar secretos por fallos de lectura o permisos.
- En la pantalla del paso `.env` de instalador1, la `APP_KEY` existente puede mostrarse en un campo no editable visualmente igual a los demás, con el botón Generar inactivo; fuera de esa pantalla no se muestra ni se registra. El diseño Minimalista y el resto de campos se rigen por `docs/desarrollo/directivas/instalador/02_env.md`.
- El algoritmo acordado para datos nuevos propios del CRM es AES-256-GCM, con clave de 32 bytes, según el formato definido en 7.1.4. El formato, rotación, custodia y recuperación concretos siguen pendientes de definición e implementación.

## 5.2 Directiva del instalador — organización por pasos

- Consultar y mantener `docs/desarrollo/directivas/instalador/README.md` y el archivo de cada paso al diseñar o modificar el instalador. Distinguir lo implementado de lo pendiente y conservar las demás reglas y autorizaciones aplicables.

## 5.3 Directiva vigente — 2026-12-21 (actualizada 2026-12-24): instalador1 e instalador2

- Esta directiva prevalece sobre las especificaciones anteriores que exigían un instalador exclusivamente Laravel.
- **instalador1** es la fase primaria: un único archivo `instalador.php`, PHP nativo, autónomo de Laravel, Composer y Livewire. En despliegue reside en `<raíz pública>/instalador.php`; en el repositorio, `WWW/instalador1/` es su ubicación de origen/empaquetado.
- **instalador2** es la fase posterior: PHP nativo, no Laravel; puede tener varios archivos. En despliegue, su entrada pública versionada es `<raíz pública>/releases/<versión>/instalador2/installer.php`; en el repositorio, `WWW/instalador2/` es el origen/empaquetado (conserva `index.php` como selector de releases y `releases/<versión>/`). Instalador1 se compila en el empaquetado con la versión de `version.json` (`CRM_INSTALL1_VERSION`) y enlaza a la URL versionada. El paso 1 resuelve y muestra la ruta relativa y física de `<raíz pública>` contra el DocumentRoot y confirma la raíz pública con el usuario; la adaptación de instalador2 al mapa `CRM_INSTALL_HOME_V2` y la alineación del empaquetado están pendientes.
- Instalador1 y instalador2 operan con sesiones independientes. Instalador2 implementa el paso 0 con clave privada en archivo (`<config_dir>/install/installer2_*.key`), sesión `__Host-Installer2SessionID` y bloqueo persistente de intentos; no usa `installer1_handoff`. La autorización y el consumo se rigen por `docs/desarrollo/directivas/instalador/README.md` y los documentos temporales autorizados.
- La compatibilidad mínima del instalador nativo es PHP 8.0; CRM se mantiene en PHP 8.4.
- Las dos fases preservan datos y configuraciones existentes. Las operaciones sensibles requieren HTTPS, autorización y protección CSRF; no exponer secretos ni ejecutar comandos arbitrarios. Verificar ambas fases y sus fallos de forma independiente.
- El version.json de la raíz del repositorio es maestro; el empaquetado sincroniza su contenido con el release. En ejecución se consulta exclusivamente el version.json del release activo. El modo desarrollo requiere además desarrollo.json privado válido y autenticación de recuperación. En producción las herramientas de recuperación quedan excluidas.
- Preservar datos existentes; no recrear bases ni alterar esquema sin autorización SQL separada. Verificar ambos niveles y sus fallos independientes antes de entregar el ZIP.

## 5.4 Directiva aprobada — 2026-11-30: herramientas de desarrollo y recuperación

- Incorporar un indicador booleano `desarrollo` en version.json sin incrementar la versión numérica. Solo el valor booleano true habilita la posibilidad de recuperación; false, ausencia o error deniegan el acceso. Conservar las reglas de versionado.
- Requerir adicionalmente el archivo privado `home/crm/desarrollo.json`, fuera de public_html y del repositorio, con permisos restrictivos, habilitación explícita, hash Argon2id de la clave y lista de operaciones permitidas. Nunca guardar la clave en texto plano.
- Si no existe GLOBAL_ADMIN, el instalador debe ofrecer el procedimiento de creación protegido por ambas habilitaciones y autenticación de recuperación. Si existe, no duplicarlo: recuperar explícitamente la cuenta seleccionada, conservando identificadores, relaciones y datos. Invalidar sesiones tras restablecer contraseña.
- Herramientas previstas: creación y recuperación de GLOBAL_ADMIN, desbloqueo, cierre de sesiones, diagnóstico de BD y Laravel, limpieza de caché, verificación de directorios, errores e instalación. Cada operación requiere habilitación específica, confirmación cuando modifica estado y auditoría sin secretos.
- Exigir HTTPS, protección CSRF, limitación de intentos y sesiones de recuperación breves. No permitir SQL arbitrario, comandos libres ni acceso a secretos. Ante fallos de validación, denegar por defecto.
- En producción ignorar completamente desarrollo.json y excluir código y rutas de recuperación del paquete. Verificar mediante pruebas negativas. Preservar todos los datos existentes y las restricciones SQL.
- La implementación será gradual y deberá verificarse antes de entregar el ZIP de pruebas; no considerar estas herramientas implementadas por el mero registro documental.

## 5.5 Directiva aprobada — 2026-12-24: mapa de instalación y rutas de Laravel

- **Raíz pública y componentes:** todos los componentes públicos del CRM se instalan bajo una única `<raíz pública>` contenida en el DocumentRoot, sin moverlos ni buscar archivos en directorios ancestros mediante búsqueda iterativa. `<raíz pública>` contiene `instalador.php`, `releases/<versión>/instalador2/installer.php`, las entradas y recursos públicos de CRM y `.config/home_dir.php`.
- **Detección y confirmación:** instalador1 obtiene `realpath(__DIR__)` (que es `<raíz pública>`) y lo contrasta con `realpath(DOCUMENT_ROOT)` para derivar `routes.public_url_path` completo (`/crm/`, `/sistema/crm/`, etc.). Si la raíz no está contenida en DocumentRoot, se detiene. En **Rutas y permisos** muestra y pide confirmar la URL pública con HTTPS (`https://<sitio>/<camino>/`). No deduce rutas físicas desde `REQUEST_URI`.
- **Mapa único:** `<raíz pública>/.config/home_dir.php` es la única fuente de verdad de rutas, formato objetivo `CRM_INSTALL_HOME_V2`. Campos mínimos: `home` (raíz privada), `config_dir`, `storage_dir`, `routes.document_root`, `routes.public_root`, `routes.public_url_path`, `routes.installer_directory`, `releases` y `active_release`; conserva `remote_ip` y `created_at`. Instalador1 crea los campos base; instalador2 completa `storage_dir`, `releases` y `active_release` con actualización atómica. Debe ser regular, legible, sin enlace simbólico, `0600`, con 404 directo y `.config/` denegado por el servidor; su representación es un archivo PHP que retorna el array del mapa, con el guard de constante `CRM_INSTALL_MAP` (el lector define la constante y hace `require`). No contiene secretos. Un `home_dir.php` anterior o incompleto no se completa por inferencia ni se sobrescribe automáticamente.
- **Instalador2:** la entrada pública versionada `<raíz pública>/releases/<versión>/instalador2/installer.php` deriva `<raíz pública>` con un desplazamiento fijo de tres niveles desde su ubicación (`dirname(__DIR__, 3)`), sin búsqueda iterativa en ancestros ni uso de `REQUEST_URI`/`SCRIPT_NAME`; lee `<raíz pública>/.config/home_dir.php` con formato `CRM_INSTALL_HOME_V2`, valida que `routes.public_root` coincida con la raíz derivada y continúa con su propia lógica de fase 2. El despliegue versionado no depende de una entrada puente `<raíz pública>/instalador2/index.php`. El servidor debe permitir HTTP únicamente a `installer.php` dentro de `releases/<versión>/instalador2/` y denegar el acceso directo a `security.php`, `preflight.php`, `version.json` y demás archivos internos; las entradas y recursos públicos de CRM bajo `<raíz pública>/releases/<versión>/` se rigen por el contrato de entradas públicas. Estado actual: `installer.php` aún exige `CRM_INSTALL_HOME_V1` y `preflight.php`/`security.php` conservan inferencias del layout anterior; esta resolución y el bloqueo HTTP están pendientes de implementar y verificar.
- **Laravel web:** la entrada pública lee el mapa desde una ruta relativa fija a su ubicación, valida `routes.public_root`, resuelve la release con `releases`/`active_release` y define `CRM_PRIVATE_ROOT`, `CRM_CONFIG_DIR`, `CRM_STORAGE_DIR`, `CRM_PUBLIC_ROOT` y `CRM_PUBLIC_URL_PATH` antes de cargar `vendor/autoload.php` y `bootstrap/app.php`. El bootstrap usa esas constantes con `useEnvironmentPath(CRM_CONFIG_DIR)`, `loadEnvironmentFrom('.env')`, `useStoragePath(CRM_STORAGE_DIR)` y `usePublicPath(CRM_PUBLIC_ROOT)`; no usa `dirname`/`basename` ni `public_html/crm` ni `shared/storage` como inferencias. Los `config/*.php` de Laravel permanecen en la release.
- **Laravel CLI y otros puntos de entrada:** `artisan`, colas y pruebas cargan el mismo mapa mediante el layout privado fijo o una ruta privada generada, definen las mismas constantes antes de `bootstrap/app.php` y fallan de forma controlada si falta el mapa o no coincide.
- **Caché y storage:** si existe `bootstrap/cache/config.php`, Laravel no relee `.env`; tras cambiar `.env`, rutas o storage se limpia y regenera la caché. `storage_dir` debe contener `framework/views`, `framework/sessions`, `framework/cache` y `logs` escribibles. El public path corresponde al directorio de la release con los assets compilados.
- **Estado:** el contrato está documentado en `docs/manual_instalacion.md`, `docs/estructura_directorios_crm.md` y `docs/desarrollo/directivas/instalador/`. `WWW/instalador1/instalador.php` implementa localmente el mapa `CRM_INSTALL_HOME_V2`, la confirmación de rutas y la URL de fase 2 versionada; `WWW/instalador2/releases/0.0.2/installer.php` lee y valida el mapa `V2`, comprueba su ruta física `<raíz pública>/releases/<versión>/instalador2`, completa `storage_dir`/`releases`/`active_release` y usa `preflight.php`/`security.php` migrados al mapa. El empaquetado, las entradas públicas/Laravel, el bloqueo HTTP de archivos internos de instalador2 y las pruebas en hosting siguen pendientes. Las referencias de documentos derivados a `<raíz pública>/instalador2/index.php` y al bloqueo total de `releases/` deben actualizarse al mismo contrato. No declarar implementada o probada la integración hasta la prueba HTTP/CLI en hosting.

# 6. Arquitectura y módulos

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.

## 6.1 REGLAS DE ARQUITECTURA, RUTAS Y ESTILOS

### 6.1.1 para referirnos al trabajo actual de programacion el mismo se llama "CRM".

### 6.1.2 Estado y alcance vigente
- La solución objetivo comprende CRM Ventas, CRM Service y Administración Central como tres módulos de una aplicación Laravel.
- El código Laravel existente corresponde a CRM Service; el trabajo sobre cada módulo futuro se limita a la etapa aprobada.
- CRM Ventas forma parte de la arquitectura objetivo y no queda excluido permanentemente; su implementación se autoriza por etapas.
- Los servicios comunes pueden atender los tres módulos objetivo dentro de la etapa aprobada, conservando sus límites y contratos.
- La implementación y ejecución de cambios directos en la base SQL por parte del **agente de IA durante el desarrollo** está pausada. Las decisiones SQL pendientes deben documentarse en `dev_state\questions\` y no convertirse en migraciones o cambios del dump sin autorización posterior. El **instalador** y el **software CRM en ejecución** son casos distintos: pueden realizar las operaciones SQL definidas para su flujo, en particular `INSERT`, `UPDATE`, `DELETE` y demás escrituras funcionales, evitando `DROP`, `TRUNCATE` y borrados destructivos salvo en tablas temporales creadas para una operación concreta. El instalador debe contar con respaldo, verificación y autorización previa del operador cuando corresponda.
- El archivo `database/computacioncom_crm.sql` continúa protegido y no debe modificarse durante este período.
- El estado técnico vigente se conserva en `dev_state\snapshots\2026-10-09-crm-servicio-prioridad.md`.
- La implementación funcional objetivo se realizará en Laravel por etapas. La decisión de no migrar lógica PHP heredada no impide clasificar y mover archivos físicos según el plan de reorganización aprobado; no reutilizar ni modificar lógica heredada sin autorización.
- La implementación conservará la base de datos existente y sus datos de prueba, notas de desarrollo, códigos postales, usuarios, sucursales e identificadores. El archivo `database/computacioncom_crm.sql` continuará protegido y `database/cambios2.sql` documentará los cambios estructurales propuestos.
- La arquitectura objetivo y sus servicios compartidos abarcan los tres módulos; RBAC, sesiones, auditoría, seguridad y reversión siguen las decisiones vigentes de los documentos 00–16.
- No se crearán tablas paralelas de usuarios, roles o sucursales propias de Laravel. Laravel deberá integrarse con `SYS_USERS`, `GLO_BRANCHES`, `SYS_AUDIT_LOGS`, `SYS_ERRORLOG` y las tablas de recuperación existentes.
- La implementación no se considerará lista para uso hasta completar pruebas de autenticación, RBAC, sucursales, sesiones, auditoría, seguridad, responsive y reversión sobre una copia de desarrollo de la base.

### 6.1.3 Arquitectura objetivo Laravel y dependencias
- La versión objetivo será **Laravel 13**, con **PHP 8.3 o superior**.
- Se utilizará **Blade** para las vistas, **Livewire 4** para componentes reactivos con estado de servidor y **Alpine.js** para interacción local del navegador. Livewire incluye su propia instancia de Alpine; no se cargará Alpine dos veces. **Tailwind CSS** será el sistema de utilidades visuales del frontend y se integrará mediante Vite.
- **Vite** se utilizará para compilar CSS y JavaScript en assets de producción. Tailwind CSS se ejecutará únicamente durante el desarrollo y empaquetado, generando assets compilados que se entregarán con la aplicación. Composer y npm serán herramientas de desarrollo y compilación, no requisitos para el usuario final.
- El despliegue entregará `vendor/`, assets compilados y archivos necesarios ya preparados. El usuario final no ejecutará `composer require`, `composer install`, `npm install` ni procesos de compilación.
- Los componentes visuales internos del proyecto se identificarán como `crm_ui`. Los componentes `crm_ui` podrán utilizar clases utilitarias de Tailwind, siempre que respeten la plantilla corporativa, las paletas aprobadas, la tipografía, la escala visual, la distribución responsive y las reglas de accesibilidad del CRM. Si se mantienen dentro del árbol PHP legado, su ubicación será `src/vendor/crm_ui/`; dentro de la aplicación Laravel se respetará la estructura nativa de Laravel y se podrá exponer el paquete interno mediante autoload de Composer.
- La autorización no utilizará indicadores administrativos legados, `USER_ROLE` ni roles implícitos de Laravel. `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS` serán las fuentes autorizadas del rol, grupos, alcance y acciones.
- Laravel utilizará un proveedor de usuario personalizado sobre `SYS_USERS`. `USER_DISABLED`, `SESSION_VERSION`, `REQUIERES_PSW_CHANGE`, `BRANCH_ID` y la selección de sucursal se validarán mediante middleware y servicios propios.
- Gates, Policies y middleware solo serán capas de integración; no podrán conceder permisos que no estén declarados en `SYS_GROUP_PERMISSIONS` ni permitidos por `SYS_USERS.ROLE`.
- La primera implementación se validará contra MySQL/MariaDB, que es el motor del dump actual. La compatibilidad PostgreSQL se tratará mediante adaptadores y pruebas separadas, sin alterar el esquema actual por suposiciones de portabilidad.
- Las sentencias SQL nuevas deberán utilizar sintaxis y operaciones compatibles con MySQL/MariaDB y PostgreSQL siempre que sea técnicamente posible. Las funciones, tipos, operadores, índices o consultas específicas de un motor deberán aislarse mediante adaptadores o condiciones explícitas, documentarse y probarse en el motor correspondiente.
- Las migraciones deberán ser aditivas, reversibles y conservar los datos existentes. Quedan prohibidos `DROP`, `TRUNCATE`, reemplazos masivos y `migrate:fresh` sobre la base real.

## 6.2 Arquitectura, estructura y nomenclatura de módulos

Las tablas se organizan mediante un prefijo de sistema y el nombre de la entidad:

- `SALES_`: sistema de ventas. (sales)
- `SERVICE_`: sistema de servicios de `CRM`.  (service)
- `GLO_`: componentes de datos del usuario comunes de todos los CRM.   (global)
- `SYS_`: componentes de configuración y del sistema comunes del CRM.  (system)

```

En el PHP legado bajo `home/crm/legacy/src/modules/`, los nombres de archivo y carpeta son minúsculos y las extensiones son PHP. Laravel sigue PSR-4 y la estructura nativa aprobada.

```text
home/crm/legacy/src/modules/sales/clients/clients_controller.php
home/crm/legacy/src/modules/service/tickets/tickets_service.php
home/crm/legacy/src/modules/global/currency/currency.php
home/crm/legacy/src/modules/sys/users/users_repository.php
```

Las restricciones de nombres anteriores aplican al PHP legado. Laravel puede incluir sus assets y convenciones nativas; sus módulos objetivo son Ventas, Service y Shared, con límites y contratos explícitos.

### 6.2.1 Integridad referencial de sucursales y entidades
- `BRANCH_ID` en las tablas del CRM  representa una sucursal real y debe referenciar `GLO_BRANCHES.BRANCH_ID` mediante una clave foránea.
- Las relaciones de sucursal aplicadas incluyen GLO_CURRENCY_BCH, SERVICE_TXT_PRESUP, GLO_CONTACTS_MAIN, GLO_INVS_HEADER, SERVICE_KIND, GLO_STK_ITEMS_MAIN, SERVICE_SVC_PARTS, GLO_CONTACTS_BRANCH, SERVICE_TXT_IN, SYS_USERS, SERVICE_TXT_OBSERV, SERVICE_STATUS, GLO_STK_ITEMS_BRANCH, GLO_STK_ITEMS_MOV, SYS_AUDIT_LOGS, SYS_ERRORLOG, SERVICE_SVC_ORDERS, GLO_BRANCH_CONFIG, SERVICE_CST_PAYM_TYPE,GLO_BRANCH_TABLES, SYS_DRAFTS.
- STK_ID representa un item en stock en las tablas del CRM y debe referenciar  `GLO_STK_ITEMS_MAIN.STKD_ID` mediante una clave foránea.
- las relacione de stock incluyen: SERVICE_SVC_PARTS, GLO_STK_ITEMS_MORE, GLO_STK_ITEMS_BRANCH, GLO_STK_ITEMS_MOV, GLO_STK_ITEMS_WEB.
- `SERVICE_SVC_PARTS.ORDER_ID` y `SERVICE_SVC_TEXTS.ORDER_ID` deben referenciar `SERVICE_SVC_ORDERS.ORDER_ID`; no se deben crear relaciones duplicadas para la misma columna.
- Antes de agregar una clave foránea se deben igualar tipo, tamaño y signo de las columnas relacionadas y verificar que no existan registros huérfanos.
- `BRANCH_ID = 0` representa únicamente la vista consolidada en sesión. No se debe persistir en columnas que referencien `GLO_BRANCHES.BRANCH_ID`.

## 6.3 Claves foráneas (aprobado 2026-10-30)

- La regla general para las claves foráneas de CRM Servicio es `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`.
- Cuando el adaptador de otro motor lo requiera, `NO ACTION` será el equivalente permitido.
- No se utilizarán `CASCADE` ni `SET NULL` para sucursales, usuarios, movimientos, órdenes, detalles, configuraciones o históricos sin una aprobación específica posterior.
- Las relaciones `BRANCH_ID -> GLO_BRANCHES.BRANCH_ID` deberán utilizar `RESTRICT` y los identificadores de sucursal serán inmutables.
- `SERVICE_STK_STMO.STK_ID -> SERVICE_STK_ITEMS.STK_ID`, `SERVICE_SVC_PARTS.ORDER_ID -> SERVICE_SVC_ORDERS.ORDER_ID`, `SERVICE_SVC_TEXTS.ORDER_ID -> SERVICE_SVC_ORDERS.ORDER_ID` y `GLO_STK_ITEMS_MOV.USERS_ID -> SYS_USERS.USERS_ID` deberán utilizar `RESTRICT` en eliminación y actualización.
- `BRANCH_ID = 0` existe exclusivamente en sesión para la vista consolidada y nunca se persiste en una columna protegida por una FK de sucursal.
- Antes de crear o corregir una FK se deben validar tipos, signo, tamaño, índices, duplicados y registros huérfanos. `database/cambios7.sql` contiene la política y las consultas de verificación; no autoriza por sí mismo la ejecución de DDL.

## 6.4 Dependencias y empaquetado (aprobado 2026-10-30; versiones actualizadas 2026-12-26)

- Antes del empaquetado final se debe validar PHP `>= 8.4.1`, Laravel 13, Livewire 4, PHPMailer `^7.4` (`>=7.4 <8.0`), PHPUnit 13 para desarrollo y los assets Vite compilados. El mínimo de PHP sube a `>= 8.4.1` porque PHPUnit 13 lo exige en desarrollo. Esta versión sustituye el requisito anterior de PHPMailer 6.x por los avisos de seguridad publicados para esa rama.
- También deben estar disponibles `PDO`, `pdo_mysql`, `OpenSSL`, `JSON` y `mbstring`.
- Laravel, Livewire, PHPUnit y `nunomaduro/collision` están bloqueados actualmente en `13.49.0`, `4.4.13`, `13.5.6` y `8.10.0`; sus versiones exactas deben quedar fijadas en `composer.json` (sin rangos `^`) y en `composer.lock`. La versión exacta de PHPMailer debe quedar fijada en `composer.lock` y su clase debe poder cargarse.
- Vite/npm quedan autorizados únicamente para desarrollo, compilación y empaquetado. El usuario final recibirá `vendor/` y assets compilados y no ejecutará Composer, npm ni Vite.
- Alpine.js no se cargará dos veces: se utilizará la instancia integrada por Livewire.

## 6.5 Directiva aprobada — 2026-12-09: documentación de funciones y procesos

- Mantener los manuales de usuario y administración en `docs/manuales/` y la documentación técnica en `docs/desarrollo/`; los manuales existentes conservan sus rutas hasta una reorganización autorizada.
- Documentar funciones y métodos propios nuevos y mantener sus fichas al cambiar su contrato, comportamiento, ubicación o estado. El índice general es `docs/desarrollo/funciones.md`; agrupar fichas en `docs/desarrollo/modulos/<tema>/funciones/` y procesos paso a paso en `procesos/`.
- Registrar clase, espacio de nombres y visibilidad cuando corresponda; distinguir lo implementado y verificado de las propuestas y no incluir secretos. Actualizar los índices y enlaces al agregar, modificar o retirar documentación.

# 7. Configuración, proxy y cifrado

## 7.1 BASE_URL, sucursales, cifrado y configuración dinámica

### 7.1.1 Instrucciones de Configuración Dinámica del BASE_URL
1. Lectura y Almacenamiento Inicial (index.php):
	• Al ejecutarse el archivo principal index.php, la aplicación debe detectar dinámicamente la URL base desde la solicitud HTTPS, incluyendo el subdirectorio donde se encuentre instalado CRM.
	• Inmediatamente después de detectarla, debe guardarla una sola vez en la sesión de PHP inicializando session_start() y asignando el valor a $_SESSION['BASE_URL'].
	• No se debe fijar una URL de dominio o subdirectorio en duro. La detección no debe confiar en encabezados X-Forwarded-* salvo que provengan de un proxy declarado como confiable.
• Esta regla de BASE_URL describe el despliegue PHP legado. En la estructura objetivo, mapear `home/public_html/crm/` a la entrada pública del release `home/crm/current/`, manteniendo el código y los secretos fuera de WWW. La raíz `home/public_html/` puede alojar otros usos.
2. Propagación en Módulos y Programas PHP:
	• Para cualquier otro módulo, script o programa PHP que forme parte del conjunto, la IA no debe volver a escribir la URL en duro (hardcodeada).
	• En su lugar, cada archivo debe iniciar sesión con session_start(); en su cabecera y consumir dinámicamente el valor almacenado mediante $_SESSION['BASE_URL'].
3. Uso Obligatorio:
	• Esta variable de sesión se debe utilizar obligatoriamente para construir todas las rutas absolutas de los enlaces HTML, la inclusión de archivos CSS, la carga de imágenes y el direccionamiento de cualquier recurso público del sistema.

### 7.1.2 Instrucciones de BRANCH o sucursal
    - En "CRM" vamos a utilizar BRANCHES o SUCURSALES con el identificador BRANCH_ID que es un campo de mysql en todas las tablas y su valor se debe cotejar y sacar informacion de la tabla: "GLO_BRANCHES"
    - Durante la instalación, la sucursal principal de CRM Service deberá crearse o verificarse en `GLO_BRANCHES` con `BCH_CRM = 2` y `BCH_HQ = 1`.
    - Para `BCH_CRM = 2` no puede existir más de una sucursal con `BCH_HQ = 1`.
    - Si no puede establecerse la sucursal principal de CRM Service mediante `BCH_CRM = 2` y `BCH_HQ = 1`, la instalación no se interrumpirá abruptamente: mostrará la causa, instrucciones claras y un botón para volver a verificar.
    - No se permitirá eliminar físicamente sucursales ni vaciar los registros de `GLO_BRANCHES`. Las sucursales se conservarán y, cuando corresponda, se deshabilitarán mediante `BCH_DISABLED = 1`.
    - La sucursal principal de CRM Service se identifica por la combinación `BCH_CRM = 2` y `BCH_HQ = 1`.
      Sus sinónimos válidos son "SUCURSAL PRINCIPAL", "HEAD QUARTERS" y "HQ".
      Al crearla o editarla se debe informar claramente que es la sucursal principal.
    - La futura sucursal principal de CRM Ventas se contempla únicamente como posibilidad de diseño y no se implementará durante el alcance actual de CRM Servicio.

- definicion del json:
    "BY_TABLES" es la clave principal donde se busca el nombre de la tabla dentro una clave "BRANCH" con la sucursal o branch a utilizar para las busquedas y operaciones con la tabla

    - definicion de los campos y aplicacion dentro de ""

### 7.1.3 Configuración por sucursal y selección en el login
- `SYS_USERS.BRANCH_ID` representa la sucursal predeterminada del usuario; no se agregará otro campo para este propósito.
- El login debe mostrar todas las sucursales activas de `GLO_BRANCHES` en un desplegable.
- Si la sucursal predeterminada está deshabilitada, se seleccionará la primera sucursal activa.
- Inmediatamente después del login, todos los usuarios deberán seleccionar la sucursal con la que trabajarán. Si solo tienen una sucursal autorizada, se seleccionará automáticamente.
- `BACKUP_OPERATOR` es global: omitirá la selección de sucursal y accederá directamente a `Backup Global Completo`, que respaldará toda la base de datos sin importar la sucursal.
- Los usuarios con alcance global tendrán como primera opción `Información Consolidada de todas las sucursales`, representada exclusivamente en sesión por `BRANCH_ID = 0`. Ese valor no representa una sucursal real y no se persistirá en tablas que requieran una sucursal válida.
- En vista consolidada (`BRANCH_ID = 0`) solo se permitirán operaciones `READ`, `LIST` y `UPDATE` desde los menús correspondientes. Se denegarán `CREATE`, `DELETE`, `DISABLE` y toda operación que requiera una sucursal concreta.
- La sucursal elegida se guardará en `$_SESSION['BRANCH_ID']` y se utilizará para las consultas y operaciones de la sesión.
    - Si no existen sucursales activas, los usuarios normales no podrán ingresar. Un usuario con `SYS_USERS.ROLE = GLOBAL_ADMIN` y permisos globales activos en `SYS_GROUP_PERMISSIONS` podrá ingresar para crear o habilitar sucursales y luego deberá seleccionar una sucursal activa para operar normalmente.
- La clave AES y la configuración SMTP se resolverán conforme al criterio de configuración vigente; la clave AES es global y compartida por todas las sucursales.
- Una sucursal con `BCH_DISABLED = 1` no podrá recibir nuevos registros ni operaciones de modificación; únicamente se permitirán consultas y listados (`READ` y `LIST`).
- Si una sucursal activa se deshabilita durante una sesión, CRM mostrará un mensaje HTML claro, registrará el evento en `SYS_ERRORLOG`, bloqueará las operaciones de escritura y cerrará la sesión de forma segura.

### 7.1.4 Criptografía global compartida
- CRM utiliza una única clave AES-256 de 32 bytes para todo el sistema. No existen claves por sucursal. Cada dato se cifra con AES-256-GCM y se guarda en su mismo campo de texto como un único valor `v1:` + Base64, que incluye todo lo necesario para descifrarlo y verificarlo. Cifrar dos veces el mismo dato debe producir resultados distintos; se prohíben los valores de inicialización fijos. Antes de guardar se comprueba la capacidad del campo y nunca se trunca el valor.
- La clave se guardará en el directorio privado `<HOME>/.config/`, en la ruta que define el instalador, fuera del directorio público y de la base de datos. El archivo tendrá permisos restrictivos y no se regenerará ante fallos de lectura.
- La clave se generará automáticamente durante la instalación; no se generarán nuevos valores al crear una sucursal.
- La misma clave se utilizará para los campos cifrados de todas las sucursales.
- En instalador1, al crear `.crypto`, la clave AES-256-GCM se genera con `random_bytes` y se guarda directamente en JSON `CRM_CRYPTO_V1` con permisos `0600`; la pantalla muestra los campos con `Ok` en verde sin exhibir la clave. Fuera de esa pantalla, claves e IV nunca se mostrarán.
- Las claves AES y los IV nunca se mostrarán en pantalla, logs, mensajes de error, emails, auditorías ni trazas.

### 7.1.5 Proxies inversos
- CRM debe operar mediante HTTPS.
- CRM va a funcionar en el mayoría de los casos sin proxy, durante el desarrollo, no se usa ningún tipo de proxy. *** NO CAMBIAR ESTA REGLA ***
- CRM considerar todas las preguntas sobre proxies contestadas en esta sección hasta que lleguemos a la version de producción 1.xxxx *** NO CAMBIAR ESTA REGLA ***
- Durante la instalación, el sistema preguntará si CRM funciona detrás de un proxy inverso. Si la respuesta es afirmativa, solicitará el tipo de proxy y sus direcciones IP o rangos confiables.
- Si se instala detrás de Cloudflare, Nginx, un balanceador u otro proxy inverso, solo se aceptarán `X-Forwarded-Proto`, `X-Forwarded-Host` y `X-Forwarded-For` desde proxies expresamente declarados como confiables.
- No se confiará en encabezados reenviados enviados directamente por el cliente.
- El proxy debe conservar correctamente host, puerto, subdirectorio y HTTPS.
- Las restricciones operativas están documentadas en `docs/requisitos_proxy.md`.

### 7.1.6 Instrucciones de CONFIGURACION DE ACCESO A MYSQL
    - Durante la instalación, el usuario ingresará temporalmente los datos MySQL mediante una pantalla HTML.
    - El instalador generará el contenido de `.htaccess` y explicará que debe guardarse conservando el punto inicial en el mismo directorio que `index.php`.
    - Durante el uso normal, el acceso se hará mediante variables de entorno definidas por `.htaccess`.
    - Estas se leen en home/crm/legacy/src/config/credenciales_mysql.php; este archivo no debe ser modificado.
    - Durante la instalación se preguntará si puede crearse una base temporal para pruebas de restauración, su nombre y si utilizará las mismas credenciales o credenciales diferentes. Las credenciales de prueba se almacenarán cifradas en `SYS_CONFIG`.

### 7.1.7 Directorio privado de archivos
    - Durante la instalación se solicitará crear un directorio privado llamado `archivos_crm` para backups y archivos internos.
    - Se preferirá una ubicación fuera del acceso público web.
    - El instalador validará directamente que PHP pueda crear, escribir, leer y eliminar un archivo de prueba; no dependerá de conocer el nombre de usuario del servidor.
    - No se otorgarán permisos generales de lectura y escritura si pueden evitarse.

## 7.2 Proxy inverso (aprobado 2026-10-30)

- El wizard debe preguntar si CRM funciona detrás de un proxy y, en caso afirmativo, solicitar topología, proxies encadenados, IP/CIDR confiables IPv4/IPv6, encabezados aceptados, hosts públicos autorizados y política ante encabezados inválidos.
- Sin proxy configurado, CRM ignora `X-Forwarded-Proto`, `X-Forwarded-Host`, `X-Forwarded-For` y `Forwarded`.
- Los encabezados reenviados solo se aceptan cuando `REMOTE_ADDR` pertenece a un proxy confiable declarado.
- La configuración será editable durante el instalador y posteriormente únicamente por `GLOBAL_ADMIN`, con validación, confirmación y auditoría.
- El desarrollo local opera sin proxy. La topología de hosting/producción debe verificarse; no asumir HTTPS directo ni proxy activo.

## 7.3 acceso mysql
- Las credenciales de MariaDB/MySQL se obtienen de la configuración privada `<HOME físico del CRM>/.config/.env`: `DB_CONNECTION`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`.
- La ubicación `config_dir` se obtiene del mapa `<raíz pública>/.config/home_dir.php` (`CRM_INSTALL_HOME_V2`).
- No mostrar ni registrar credenciales; el archivo es privado (`0600`) y no se versiona.

## 7.4 Proxy y entornos
- El desarrollo local puede ejecutarse directamente, sin proxy. No inferir por esto la topología del hosting ni de producción; ambas deben verificarse durante el diagnóstico autorizado.
- Los requisitos futuros de proxy están en docs/requisitos_proxy.md. Solo se aceptarán encabezados reenviados desde proxies explícitamente confiables y configurados. No habilitar soporte basándose en una suposición sobre el hosting.
- La configuración o el despliegue en un servidor requiere la autorización correspondiente y pruebas del entorno real.

# 8. Usuarios, sesiones y seguridad

## 8.1 DIRECTIVAS DE SEGURIDAD ESTRICTA (OWASP TOP 10)

1. **Prevención de Inyecciones SQL:** Queda estrictamente prohibida la concatenación de variables en consultas. Todo acceso a la base de datos `c8220_crm` se realiza mediante PDO empleando exclusivamente **Consultas Preparadas** (Prepared Statements) con parámetros enlazados.
2. **Prevención de XSS:** Toda información proveniente del usuario o de la base de datos debe escaparse antes de ser renderizada en el HTML usando `htmlspecialchars($dato, ENT_QUOTES, 'UTF-8')`.
3. **Protección CSRF:** Todos los formularios que alteren el estado de la aplicación (creación, edición, borrado) deben incluir un token CSRF criptográficamente seguro (`random_bytes`) almacenado en la sesión para su validación previa.
4. **Manejo Seguro de Contraseñas:** Queda estrictamente prohibido almacenar contraseñas en texto plano. Para el código PHP legado se conserva `password_hash()` con `PASSWORD_DEFAULT`. La aplicación Laravel nueva de CRM Servicio usa `PASSWORD_ARGON2ID` al crear o cambiar contraseñas nuevas y `password_verify()` para autenticar tanto esos hashes como hashes existentes.
5. **Sesiones de Máxima Seguridad:** Al autenticar con éxito, realizar `session_regenerate_id(true)`. Cambiar el nombre de la cookie usando el prefijo de máxima seguridad `__Host-SessionID`. Configurar obligatoriamente con los atributos `Secure`, `HttpOnly`, `SameSite=Strict`, `Path=/` y sin parámetro `Domain`.
6. **Políticas de Criptografía de Datos (Tabla SYS_USERS):**
   - El campo `USERS_ID` es el identificador interno. El campo `LOGIN_ID` es el identificador visible y único para iniciar sesión y debe validarse sin distinguir mayúsculas/minúsculas (*Case-Insensitive*).
   - `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS` son la fuente de autorización. Los permisos de grupo se editan mediante formularios administrativos validados y nunca mediante texto libre ejecutable.
   - Los indicadores administrativos legados no deben utilizarse para conceder permisos ni para decidir el rol de una sesión. La autorización se determina mediante el rol del usuario, sus grupos activos y los permisos normalizados de esos grupos.
   - `SYS_USERS.USER_DISABLED` utiliza `CHAR(1) NOT NULL DEFAULT '0'`: `0` usuario habilitado y `1` usuario deshabilitado. Los usuarios deshabilitados no pueden iniciar sesión y no se eliminan físicamente.
   - `SYS_USERS.SESSION_VERSION` utiliza `BIGINT UNSIGNED NOT NULL DEFAULT 1`. Se incrementa mediante una operación SQL atómica cuando cambia la contraseña, el rol, la pertenencia a grupos, los permisos, el alcance o el estado del usuario. El umbral blando es `16602069666353396454` (90% redondeado hacia arriba del máximo de `BIGINT UNSIGNED`). Durante el login se ejecuta el `UPDATE` compare-and-set que establece `SESSION_VERSION = 1` cuando la versión esperada alcanza el umbral; ante cambios de seguridad, el `CASE` establece `2` si el umbral ya fue alcanzado. Nunca se utiliza `0` ni se permite overflow.
   - `SYS_USERS.REQUIERES_PSW_CHANGE` utiliza `CHAR(1) NOT NULL DEFAULT '0'`: `1` obliga al usuario a cambiar la contraseña en el próximo login y `0` indica que no existe cambio pendiente.
   - Toda contraseña nueva, temporal o definitiva debe tener entre 12 y 128 caracteres e incluir al menos una mayúscula, una minúscula, un número y un carácter especial. No puede contener el `LOGIN_ID`, nombre o email del usuario, ni pertenecer a una lista de contraseñas comunes o comprometidas. Se permiten espacios internos, pero no al inicio ni al final.
   - En CRM Servicio Laravel, las contraseñas nuevas se almacenan mediante `password_hash($password, PASSWORD_ARGON2ID)` y se verifican mediante `password_verify()`, que debe conservar la compatibilidad con los hashes heredados. El código PHP legado conserva `PASSWORD_DEFAULT` hasta que su migración se autorice.
   - La contraseña vence a los 365 días desde su último cambio. El vencimiento debe forzar el cambio en el siguiente login; no se aplicará una renovación silenciosa.
   - La fecha del último cambio de contraseña debe persistirse en un campo confiable de `SYS_USERS` o en una estructura aprobada. El esquema actual no contiene ese dato; no se debe inferir desde logs como solución definitiva.
   - Después de 5 intentos fallidos consecutivos se bloquea la autenticación durante 15 minutos y el incidente se registra en `SYS_AUDIT_LOGS` sin revelar si el `LOGIN_ID` existe. Si, una vez habilitado nuevamente el acceso, se alcanzan otros 5 intentos fallidos consecutivos, se aplica un bloqueo de 30 minutos; al finalizar ese período la cuenta pasa a bloqueo administrativo sin reinicio automático. No existe una etapa de 60 minutos. El contador solo se reinicia con un login exitoso o un desbloqueo administrativo aprobado y auditado.
   - Cuando un administrador cambia su propia contraseña, se exige reautenticación con la contraseña actual y se aplica la política completa.
   - Un `GLOBAL_ADMIN` puede cambiar la contraseña de usuarios comunes y de usuarios bajo su administración. Un `BRANCH_ADMIN` puede recuperar usuarios comunes de sus sucursales autorizadas. En ambos casos se genera una contraseña temporal, se almacena únicamente mediante `password_hash()`, se activa `REQUIERES_PSW_CHANGE = '1'` y se incrementa `SESSION_VERSION` de forma atómica. En el siguiente login se fuerza el cambio; la nueva contraseña debe ser distinta de la temporal y cumplir la política completa.
   - Un `GLOBAL_ADMIN` no puede cambiar la contraseña de otro `GLOBAL_ADMIN`. Ese intento y cualquier olvido de contraseña de un `GLOBAL_ADMIN` deben notificar por email al `GERENTE GLOBAL`, con asunto `COMPROBAR SEGURIDAD - ADMINISTRADOR [Nombre del Administrador]` y este cuerpo: `Se ha detectado que el Administrador Global mencionado ha olvidado su clave de acceso o está intentando modificar la clave de otro Administrador Global. Debido a que las políticas de seguridad restringen que un administrador altere las credenciales de sus pares, se notifica esta actividad para su revisión y validación de seguridad inmediata.`
   - Las claves de recuperación son exclusivas de los `GLOBAL_ADMIN`; los usuarios comunes no reciben claves de recuperación. Deben existir siempre dos `GLOBAL_ADMIN` habilitados.
   - Un cambio de contraseña, privilegios, rol, alcance o estado invalida las sesiones activas al detectar la discrepancia de `SESSION_VERSION`. Se muestra un mensaje seguro solicitando volver a iniciar sesión.
   - No se permite que un administrador se deshabilite a sí mismo. Antes de deshabilitar a otro usuario se consulta si tiene una sesión activa y se muestra una advertencia roja; el administrador decide cancelar o confirmar. Si confirma, el usuario se deshabilita y sus sesiones se invalidan.
   - Deben existir siempre al menos dos usuarios habilitados con `ROLE = GLOBAL_ADMIN` y permisos globales activos. Antes de deshabilitar, cambiar roles, modificar pertenencias a grupos, cambiar permisos, cambiar alcance, eliminar o recuperar una cuenta, la operación debe iniciar una transacción, bloquear las filas candidatas con `SELECT ... FOR UPDATE`, contar los administradores actuales y simular el resultado. Si el resultado es menor que dos, se rechaza y revierte la operación. Los `BRANCH_ADMIN` no cuentan para este mínimo.
   - La recuperación de contraseña de un `GLOBAL_ADMIN` solo puede afectar su propia credencial y no puede deshabilitarlo, degradarlo ni modificar la cuenta del otro administrador global. La invariante de dos administradores debe conservarse también durante cualquier flujo de emergencia.
   - Toda operación aceptada o rechazada que pueda afectar el conjunto global debe auditar en `SYS_AUDIT_LOGS` el usuario afectado, la cantidad de `GLOBAL_ADMIN` antes y después, el resultado, el motivo seguro y el request ID.
   - Las acciones `USER_DISABLE`, `USER_ENABLE`, `USER_ROLE_UPDATE`, `USER_GROUP_ASSIGNMENT_UPDATE` y `GROUP_PERMISSION_UPDATE` se registran en `SYS_AUDIT_LOGS` con `AUDIT_APP = 'COMMON'`, `AUDIT_TYPE = 'SECURITY'` y resultado `SUCCESS` o `REJECTED`.
   - `GLOBAL_ADMIN` puede consultar usuarios habilitados y deshabilitados de todas las sucursales. `BRANCH_ADMIN` solo puede consultar los de sus sucursales autorizadas. En listados históricos, un usuario deshabilitado se representa por `USERS_ID`; en la pantalla administrativa de `SYS_USERS`, los administradores autorizados pueden ver la información administrativa no crítica.
   - `USER_PASS`, pertenencias a grupos, permisos, claves, tokens y credenciales no se muestran normalmente. Su consulta requiere solicitud explícita, confirmación específica, reingreso de la contraseña del administrador y registro en `SYS_AUDIT_LOGS`. Los permisos se administran mediante registros normalizados y validados.
   - Los roles permitidos son `GLOBAL_ADMIN`, `BRANCH_ADMIN`, `GLOBAL_USER`, `BRANCH_USER`, `GENERAL_MANAGER`, `BRANCH_MANAGER`, `BRANCH_SUPERVISOR`, `BRANCH_SUPERVISOR_CASH`, `BACKUP_OPERATOR`, `BRANCH_CASHIER_MANAGER` y `BRANCH_CASHIER`.
   - `SCOPE = GLOBAL` habilita todas las sucursales; `SCOPE = BRANCH` limita el acceso a `BRANCH_IDS`.
   - Los permisos se definen por tabla con las acciones `CREATE`, `READ`, `UPDATE`, `DELETE`, `LIST` y `DISABLE`.
   - Toda tabla o acción no declarada queda denegada por defecto.
   - `GLOBAL_ADMIN` puede utilizar `TABLES: {"*": ["*"]}` para indicar acceso completo.
   - `GLOBAL_ADMIN` puede ejecutar manualmente `GLOBAL_BACKUP` y `PURGE_BACKUP` desde el menú. No existe programación automática. La política de backups no acepta filtros por sucursal.
   - `BACKUP_OPERATOR` solo podrá ejecutar el `Backup Global Completo`; no podrá ejecutar el `Backup de Purga`.
- `BACKUP_OPERATOR` tendrá una interfaz exclusiva: solo podrá ver y utilizar la opción `Backup Global Completo`; no podrá ver ningún otro menú, submenú u opción del CRM.
- La operación de `BACKUP_OPERATOR` se documenta en `docs/manual_operador_backup.md`; ese manual no amplía sus permisos y debe mantenerse alineado con estas restricciones.
7. **Mensajes y registro de Errores:** No mostrar jamás errores internos, trazas SQL, claves, IV, contraseñas, tokens o rutas del sistema, excepto la visualización temporal de la clave AES en la pantalla inicial de instalación autorizada, según la sección de criptografía. Cuando un error impida completar una tarea se debe mostrar un mensaje claro con un código `CATEGORIA-COMPONENTE-NNN`, registrar el detalle seguro y documentar la solución en `docs/manual_mantenimiento.md`.
   - Todo `ROLLBACK` ejecutado por CRM, tanto por un fallo como por una cancelación controlada, deberá registrarse obligatoriamente en `SYS_ERRORLOG` después de revertir la transacción. El registro deberá realizarse mediante una transacción o conexión independiente para impedir que también sea revertido, y deberá incluir como mínimo el usuario, la sucursal real o `NULL` para operaciones globales, la acción, el contexto o tabla, el motivo seguro, el código, la severidad, el identificador de solicitud y la fecha/hora. Nunca se registrarán SQL, credenciales, claves, IV, tokens ni trazas sensibles.
   - Después de cada `ROLLBACK`, CRM deberá informar al usuario mediante un mensaje HTML claro y seguro que la operación fue cancelada y revertida, incluyendo el código de referencia correspondiente. La notificación no deberá revelar detalles internos ni información protegida.
8. **Tabla de errores:** Los errores se registran en `SYS_ERRORLOG`, separada de `SYS_AUDIT_LOGS`, que concentra la auditoría funcional y de seguridad. Debe incluir como mínimo identificador autoincremental, sucursal opcional, fecha/hora, código, nivel, tipo, acción, tabla, usuario, mensaje seguro, detalle técnico, identificador de solicitud, IP, URI, método HTTP y estado de resolución.
9. **Severidad de errores:** `1` informativo o advertencia, `2` error funcional recuperable, `3` error grave o de seguridad y `4` error crítico.
10. **Tipos de registros:** `CONFIG`, `SECURITY`, `DATABASE`, `SESSION`, `AUTH`, `VALIDATION`, `CONCURRENCY` y `SYSTEM` corresponden a errores; `USER_CHOICE` corresponde exclusivamente a decisiones informativas del usuario y no constituye un error.
11. Los registros `USER_CHOICE` usarán códigos separados con el formato `CHOICE-COMPONENT-NNN`, sin reutilizar códigos de error `CATEGORIA-COMPONENTE-NNN`. La decisión de no ejecutar una prueba de restauración usará `CHOICE-BACKUP-001` y nivel informativo `1`.

12. **Publicación de datos sensibles en GitHub:** antes de subir a GitHub (commit/push) cualquier archivo que contenga datos sensibles —claves, contraseñas, tokens, credenciales, dumps, `.env`, `.crypto`— el agente deberá detenerse, informar el archivo y el tipo de dato, y preguntar si se desean cambiar o rotar esas claves antes de publicar. No se subirá sin respuesta explícita del usuario. **Excepción:** si la clave es `xxxxxx` o cualquier valor repetido o de relleno, se considera ya alterada por el usuario y no requiere consulta. **Excepción para paquetes de datos de instalador2:** los archivos `WWW/instalador2/releases/0.0.2/blank_data_export_*.zip` —ruta local `/home/hjl/Documentos/0_PGM_PHP/CRM_WORK/WWW/instalador2/releases/0.0.2/blank_data_export_*.zip`— pueden y deben subirse a GitHub con la release cuando corresponda publicarlos, porque sus datos son de público conocimiento; no requieren consulta previa sobre rotación de claves. Esta excepción solo alcanza a esos archivos y no autoriza subir otros dumps, `.env`, claves, tokens ni credenciales.

13. El directorio `database/` debe permanecer intacto, sin cambios.

## 8.2 LÓGICA Y CONTROL DE DEPURACIÓN (DEBUG)

### 8.2.1 Validación del Entorno
- La función global `sys_debug()` está definida en `manual_config.php` (no recibe parámetros y retorna un `int`).
- La función de persistencia es `sys_save_debug()`, ubicada en `home/crm/legacy/src/libs/sys_debug.php`.

### 8.2.2 Estructura de Llamada Limpia
- **PROHIBIDO:** No encapsular llamadas de log en bloques condicionales `if (sys_debug())`.
- La evaluación del nivel se realiza internamente dentro de `sys_save_debug()`. Solo persistirá el registro si `sys_debug()` es mayor o igual al parámetro `LEVEL` provisto en la función (y si `sys_debug() > 0`).

### 8.2.3 Argumentos Obligatorios de `sys_save_debug()`
El orden y origen de los parámetros en la llamada debe ser estrictamente:

1. `SL_LEVEL` (Integer): Configurado manualmente (ej: 1, 2, 3).
2. `SL_ACTION` (String): Texto descriptivo de la acción.
3. `SL_TYPE` (String): Tipo de log.
4. `SL_TABLE` (String): Tabla afectada o contexto operacional.
5. `SL_USER` (String): Identificador del usuario actual en sesión.
6. `SL_INFO` (String/JSON): Datos detallados de depuración.
7. `BRANCH_ID` (Integer): ID de la sucursal persistente asociada al evento. No puede ser `0`; la vista consolidada solo existe en sesión.

*Nota: Los campos `SL_DATE` y `SL_TIME` los autogenera internamente la función.*

## 8.3 CONTROL DE SESIÓN Y AUDITORÍA DE INGRESO

### 8.3.1 Control de Sesión Dinámica
Cada cabecera de módulo debe validar una sesión activa. Se debe implementar una revalidación forzosa de credenciales cada **1 hora**. Este contador debe ser **dinámico**: el tiempo expira tras 1 hora de inactividad absoluta, reiniciándose desde cero con cada nueva interacción detectada del usuario.

### 8.3.2 Auditoría automatizada de autenticación
Cada intento de autenticación se registra en `SYS_AUDIT_LOGS`. Un login exitoso utiliza `AUDIT_ACTION = 'LOGIN_SUCCESS'`; un rechazo utiliza `AUDIT_ACTION = 'LOGIN_REJECTED'`. Se registran el usuario disponible, resultado, IP, URI, método, fecha/hora y una explicación segura. Nunca se registra la contraseña ni se revela si el `LOGIN_ID` existe.

### 8.3.3 Notificaciones y mantenimiento de errores
- Cuando un error impida completar una tarea, se informará al usuario con el código correspondiente.
- Se notificará por email a los administradores de la sucursal afectada.
- Los errores de severidad 3 o 4 se notificarán también a los administradores globales.
- Los destinatarios se obtendrán desde `SYS_USERS.USR_EMAIL`, según el rol, grupos activos y alcance definidos en las tablas de autorización normalizadas.
- Los emails deben incluir una versión HTML y una versión de texto plano, con código, severidad, usuario, sucursal, fecha, acción afectada y enlace a `Resolución de problemas`.
- El envío se realizará con PHPMailer conectado a un servidor SMTP externo. No se utilizará el SMTP local del servidor web.
- La configuración SMTP se guardará en `SYS_CONFIG` por `BRANCH_ID`: host, puerto, usuario, contraseña cifrada, seguridad, remitente, nombre del remitente y estado.
- El administrador podrá elegir puerto y seguridad SMTP. Los valores predeterminados del instalador serán puerto `465` y seguridad `SSL/TLS`, con timeout de 30 segundos, tres reintentos y email de prueba obligatorio.
- Si un administrador inicia sesión y existen errores pendientes, se le informará y tendrá acceso a `CONFIGURACIÓN > Resolución de problemas`.
- La pantalla de resolución permitirá consultar y marcar errores como resueltos. La sesión afectada no obtiene permisos especiales para corregir su propio error; el administrador podrá utilizar otra sesión.

### 8.3.4 Recuperación de administradores globales
- CRM debe disponer de recuperación de emergencia para el caso en que ambos `GLOBAL_ADMIN` pierdan sus contraseñas.
- Durante la instalación se generará un conjunto de 10 códigos aleatorios de recuperación. Los códigos originales se mostrarán una sola vez para custodia externa y nunca se almacenarán en texto plano; la base guardará únicamente sus hashes.
- Cada código es de un solo uso. Al utilizarse se marca como usado. Al generar un conjunto nuevo, el conjunto anterior se invalida completamente.
- La generación normal de un conjunto nuevo requiere confirmación de ambos `GLOBAL_ADMIN`, con reingreso de sus contraseñas y registro en `SYS_AUDIT_LOGS`.
- El mecanismo de códigos se reserva para emergencias. Después de recuperar el acceso, las operaciones normales vuelven a exigir la confirmación de ambos administradores globales.
- La recuperación no crea cuentas ocultas ni contraseñas maestras permanentes. Debe forzar el establecimiento de una contraseña nueva, incrementar `SESSION_VERSION`, invalidar sesiones anteriores y conservar el mínimo de dos `GLOBAL_ADMIN` habilitados.
- Las tablas de soporte son `SYS_ADMIN_RECOVERY_SETS` y `SYS_ADMIN_RECOVERY_CODES`. No se deben registrar códigos originales, contraseñas, claves ni tokens en auditorías o logs.

### 8.3.5 Instrucciones de CAMBIO DE IP EN SESSION()
    - si cambia la IP remota desde donde se conecta el usuario se debe pedir el login de nuevo.

## 8.4 DECISIONES APROBADAS DE USUARIOS, GRUPOS Y LOGIN — 2026-11-03

- La autorización se resuelve exclusivamente mediante `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`.
- Los permisos efectivos se combinan entre grupos: un `ALLOW` válido habilita la acción; un `DENY` explícito prevalece; lo no declarado queda denegado. El alcance nunca puede superar las sucursales autorizadas.
- `SYS_USERS.BRANCH_ID` es la sucursal predeterminada. `SYS_USER_BRANCHES` determina las sucursales autorizadas para usuarios de alcance `BRANCH`. Los usuarios `GLOBAL` pueden seleccionar sucursales activas y la vista consolidada en sesión.
- Las contraseñas vencen a los 365 días según `PASSWORD_CHANGED_AT` en UTC. `NULL` o `REQUIERES_PSW_CHANGE = '1'` obliga el cambio; cambiar la contraseña incrementa `SESSION_VERSION` e invalida sesiones.
- El bloqueo de login es escalonado: 5 fallos bloquean 15 minutos; otros 5, 30 minutos; luego se requiere desbloqueo administrativo. Los mensajes son genéricos y los eventos se auditan.
- Deben existir al menos dos `GLOBAL_ADMIN` habilitados con permisos globales. No se puede reducir ese conjunto. Un `GLOBAL_ADMIN` no modifica la contraseña de otro `GLOBAL_ADMIN`.
- Solo `GLOBAL_ADMIN` administra grupos y permisos; `BRANCH_ADMIN` asigna grupos existentes dentro de sus sucursales autorizadas.
- Las sesiones simultáneas se permiten siempre a `GLOBAL_ADMIN` y a usuarios con el permiso específico `SESSION_CONCURRENT_LOGIN`. La notificación se configura por usuario en `SYS_USER_SESSION_POLICY` y puede incluir `SESSION_CONCURRENT_LOGIN_NOTIFY`; si no hay destinatarios explícitos se avisa a los `GLOBAL_ADMIN` habilitados.
- Sin permiso de sesiones simultáneas, si existe una sesión activa se pregunta si se desean cerrar todas las sesiones anteriores. La operación exige doble confirmación; si se acepta se invalidan todas y se crea la nueva, y si se rechaza se conserva la anterior y se deniega el nuevo login.
- Una sesión activa es la que tuvo actividad durante la última hora. La búsqueda de sesiones debe completarse antes de deshabilitar usuarios o grupos; se muestra el listado y se exige una segunda confirmación para cerrar todas. Si la búsqueda falla, la operación se bloquea.
- Los emails de todos los usuarios son obligatorios, deben cumplir el formato `usuario@dominio`, son únicos sin distinguir mayúsculas/minúsculas y no requieren verificación mediante correo. Solo administradores pueden modificarlos: `GLOBAL_ADMIN` para cualquiera y `BRANCH_ADMIN` dentro de su alcance.
- Los eventos de login, reemplazo de sesiones y notificaciones se auditan con request ID. El email se envía después de completar la operación y es independiente del resultado del CRM.
- Los usuarios y grupos no se eliminan físicamente. Al deshabilitar un usuario se antepone `DEL-` a `LOGIN_ID`; al deshabilitar un grupo se antepone `DEL-` a `GROUP_CODE`. `GROUP_ID` es técnico, autoincremental e inmutable. Al rehabilitar se retira el prefijo y se valida unicidad; si hay conflicto, permanece deshabilitado.
- `GROUP_CODE` es obligatorio y único sin distinguir mayúsculas/minúsculas; `GROUP_NAME` es descriptivo. `GLOBAL_ADMIN` puede modificar `GROUP_CODE` mientras el grupo esté habilitado; `BRANCH_ADMIN` no puede hacerlo. Se valida formato y unicidad, se conservan las relaciones por `GROUP_ID` y se audita la operación.
- `LOGIN_ID` debe tener entre 8 y 32 caracteres alfanuméricos. `GROUP_CODE` debe tener entre 3 y 60 caracteres y solo puede utilizar letras, números, guion y guion bajo. No se admiten espacios iniciales/finales ni el prefijo reservado `DEL-` en altas nuevas. La comparación es case-insensitive.
- No se implementará migración automática desde modelos antiguos de autorización ni desde `USER_BRANCHS`. Cualquier conversión futura será una herramienta separada, autorizada y precedida por diagnóstico.
- `SYS_USER_SESSION_POLICY` debe incluir como mínimo `USERS_ID`, habilitación de sesiones simultáneas, habilitación de notificaciones, estado, administrador que configura, fechas de creación/actualización y relación con `SYS_USER_SESSION_POLICY_RECIPIENTS`. Esta estructura requiere validación de esquema antes de nuevas instalaciones.
- `SESSION_CONCURRENT_LOGIN` será una acción normalizada de `SYS_GROUP_PERMISSIONS` para el recurso `SYS_SESSIONS`; `GLOBAL_ADMIN` queda exceptuado porque siempre puede mantener sesiones simultáneas.
- Los destinatarios específicos se almacenan en `SYS_USER_SESSION_POLICY_RECIPIENTS`, uno por registro, con referencias a la política y a `SYS_USERS.USERS_ID`, índice único por política/administrador y validación de administrador habilitado con email válido.
- Las notificaciones se registran primero en `SYS_EMAILS_LOG` y se envían después de completar el login o reemplazo de sesiones. Un fallo de email no bloquea ni revierte la operación.
- Todo email automático originado en login, usuarios o grupos debe crear o vincular una tarea en `SYS_USER_TASKS` y un registro por destinatario/intento en `SYS_USER_TASK_EMAILS`. `SYS_EMAILS_LOG` conserva el registro técnico del envío. CRM será el creador (`CREATOR_TYPE = 'SYSTEM'`) cuando no exista un usuario creador directo.
- El listado de sesiones activas solo mostrará identificador parcial, IP, agente resumido, última actividad y dispositivo/navegador inferido; nunca payload, tokens, cookies ni datos internos.

## 8.5 Fecha de cambio y vencimiento de contraseñas (aprobado 2026-10-30)

- La propuesta aprobada para el campo persistente es `SYS_USERS.PASSWORD_CHANGED_AT DATETIME(6) NULL DEFAULT NULL`, almacenado en UTC.
- El vencimiento se calcula como 365 días desde `PASSWORD_CHANGED_AT`; no se agregará un campo redundante de vencimiento salvo decisión posterior.
- Los usuarios existentes cuyo valor sea `NULL` deberán cambiar la contraseña después de validar la actual; no se inferirá la fecha desde logs.
- Las nuevas contraseñas, temporales y de recuperación deben actualizar `PASSWORD_CHANGED_AT` dentro de la misma operación que actualiza el hash, `REQUIERES_PSW_CHANGE` y `SESSION_VERSION`.
- Esta ampliación todavía requiere validación del esquema conservado y autorización específica antes de ejecutarse.

## 8.6 Decisiones consolidadas de sesión — 2026-11-12

- La plantilla corporativa persistente se utiliza únicamente después de un login correcto, una sesión válida, autorización efectiva y selección válida de sucursal o vista consolidada.
- Login, logout, errores, bloqueos, falta de sucursales y demás pantallas sin sesión válida utilizarán una interfaz moderna, simple y responsive que muestre `CRM SERVICIOS` y la imagen del CRM.
- El login mostrará usuario, contraseña oculta, nombre e imagen del CRM. Ante credenciales inválidas mostrará un mensaje genérico y un código numérico de cinco dígitos; su significado se documentará en el manual administrativo.
- El mensaje aprobado para ausencia de sucursales activas es: `Error 0002, indique este error al administrador del sistema`.
- Para credenciales inválidas el código visible aprobado es `00001`. El código `0002` conserva el formato aprobado de cuatro dígitos como excepción específica para ausencia de sucursales activas. Los demás códigos se resolverán en el catálogo antes de implementarse.
- La política de contraseñas exige entre 12 y 128 caracteres, mayúscula, minúscula, número y carácter especial, sin datos identificables ni contraseñas comunes. No se reutilizarán las últimas cinco contraseñas cuando exista una estructura de historial validada.
- En CRM Servicio Laravel las contraseñas nuevas usan Argon2id; la verificación mantiene compatibilidad con hashes previos mediante `password_verify()`. El historial de las últimas cinco contraseñas sigue condicionado a validar una estructura existente, sin cambios SQL durante esta etapa.
- El cambio de IP invalida la sesión y exige reautenticación de la identidad vinculada a esa sesión. Si falla, se pausa hasta revisión manual únicamente a la cuenta original cuando su rol es `GLOBAL_ADMIN` o `BRANCH_ADMIN`, y se crea una tarea con registro de email pendiente para cada `GLOBAL_ADMIN` habilitado con dirección válida. El envío depende del procesador de email.
- Si no hay sucursales activas, solo `GLOBAL_ADMIN` con alcance global puede entrar al modo de recuperación. `BACKUP_OPERATOR` conserva el acceso a Backup Global Completo.
- Los usuarios no podrán cambiar de sucursal sin cerrar sesión. La vista consolidada usa `BRANCH_ID = 0` solo en sesión y cada tabla/módulo deberá definir explícitamente si puede mostrarse, qué columnas expone y qué acciones admite.
- `SYS_DISABLED_BEHAVIOR` se encuentra incorporada en el dump actualizado con 18 configuraciones iniciales. Sus estados son: `0` autorización normal, `1` bloqueo para todos y `2` administración exclusiva de `GLOBAL_ADMIN`, siempre con confirmación y auditoría. La aplicación todavía no implementa este comportamiento.
- La creación o modificación de código funcional, dependencias, migraciones y ejecución de SQL continúa requiriendo autorización separada. El snapshot y los documentos no constituyen autorización de implementación.

# 9. Backups y purga

## 9.1 Retención y limpieza anual
- `SYS_ERRORLOG`, `SYS_AUDIT_LOGS`, `SERVICE_STK_STMO`, `SERVICE_INVS_RECORDS`, `SALES_INVS_ITEMS` y `SALES_STK_STMO` se conservarán durante 12 meses, según la política de purga vigente.
- Desde el 1 de marzo, el sistema recordará la limpieza pendiente en cada login administrativo, pero permitirá continuar usando CRM normalmente.
- Todos los backups y purgas serán globales. Se prohíbe segmentar, filtrar o parcializar por sucursal, región u otra subdivisión.
 - `GLOBAL_ADMIN` podrá ejecutar manualmente `GLOBAL_BACKUP` y `PURGE_BACKUP` desde el menú. No existirá ejecución ni programación automática.
 - `GLOBAL_ADMIN` podrá descargar los archivos de `PURGE_BACKUP` mediante `PURGE_BACKUP_DOWNLOAD`. Esta opción no estará disponible para `BACKUP_OPERATOR` ni otros roles.
 - `BACKUP_OPERATOR` solo podrá ejecutar el `Backup Global Completo`; no podrá ejecutar el `Backup de Purga`.
- `GLOBAL_BACKUP` deberá ejecutarse diariamente de forma manual desde el menú por `GLOBAL_ADMIN` o `BACKUP_OPERATOR`. No habrá ejecución automática ni programación automática.
- La sesión de `BACKUP_OPERATOR` no mostrará ningún menú u opción distinta de `Backup Global Completo`; esta restricción visual también deberá validarse en el servidor para impedir acceso directo por URL.
- Existirán únicamente `Backup Global Completo` y `Backup de Purga`.
- La recuperación completa de CRM desde cero en otro equipo nuevo se compondrá de dos conjuntos separados y complementarios: `Conjunto 1 - Datos`, con toda la estructura y datos de la base, índices, claves, vistas, procedimientos almacenados, funciones y triggers; y `Conjunto 2 - Código`, con código fuente, `vendor`, configuraciones y recursos necesarios.
- Ambos conjuntos serán totales para su respectivo alcance, necesarios para una recuperación completa y tendrán restricciones independientes de acceso, generación, descarga, restauración y eliminación.
- `GLOBAL_BACKUP` será una única opción de backup y generará automáticamente ambos conjuntos. La recuperación permitirá seleccionar `Conjunto 1 - Datos`, `Conjunto 2 - Código` o ambos.
- `GLOBAL_ADMIN` y `BACKUP_OPERATOR` podrán generar y descargar ambos conjuntos de `GLOBAL_BACKUP`. Esta autorización no implica por sí sola permiso de restauración o eliminación.
- `GLOBAL_ADMIN` podrá restaurar o instalar `Conjunto 1 - Datos`, `Conjunto 2 - Código` o ambos en otro equipo, y podrá eliminar ambos conjuntos. `BACKUP_OPERATOR` no podrá restaurar, instalar ni eliminar conjuntos.
- Todos los archivos de `GLOBAL_BACKUP`, incluidos `.htaccess` y secretos necesarios para la recuperación catastrófica, se cifrarán. `PURGE_BACKUP` es la excepción y podrá permanecer en SQL plano sin cifrado.
- La clave de cifrado de backups se solicitará durante la instalación, podrá cambiarse posteriormente y se almacenará cifrada en `SYS_CONFIG`.
- La recuperación implementará simultáneamente tres mecanismos: ingreso manual de la clave por `GLOBAL_ADMIN`, copia externa bajo custodia de `GLOBAL_ADMIN` y protección de la clave almacenada mediante una clave maestra independiente.
- La clave maestra independiente no se almacenará únicamente en el servidor ni dentro del mismo backup; deberá conservarse mediante un mecanismo externo de recuperación.
- Antes de eliminar registros se generará un `PURGE_BACKUP` SQL plano, sin cifrado ni clave, en `archivos_crm`, y se verificará antes de solicitar confirmación. La excepción no elimina sus restricciones de acceso, ubicación, retención ni auditoría.
- El flujo obligatorio será: iniciar transacción, exportar/respaldar, verificar éxito, ejecutar `DELETE` y `COMMIT`.
- Si el backup o su verificación falla, se ejecutará `ROLLBACK` inmediato, se informará al usuario y se registrará todo en `SYS_ERRORLOG`.
- Ante un fallo de backup o verificación solo se permitirá reintentar o cancelar y dejar la limpieza pendiente; no se permitirá borrar datos sin un backup verificado.
- Los backups de purga se conservarán cinco días y luego se eliminarán automáticamente; la eliminación o cualquier fallo también se registrará en `SYS_ERRORLOG`.
- La retención se aplicará a todos los backups, tanto `GLOBAL_BACKUP` como `PURGE_BACKUP`. El valor predeterminado será de 5 días, se solicitará durante la instalación y podrá configurarse posteriormente desde `CONFIGURACIÓN` si aún no fue definido. Los archivos vencidos se eliminarán automáticamente y la operación se registrará en `SYS_ERRORLOG`.
- Para prevenir `timeout` de PHP, los backups grandes se dividirán físicamente en partes de una misma operación lógica. El tamaño predeterminado será `256 MiB` por parte; podrá configurarse entre `64 MiB` y `512 MiB` en hosting compartido y hasta `1 GiB` en servidores dedicados.
- La generación y el cifrado se realizarán por streaming, sin cargar el backup completo en memoria. El proceso deberá ser reanudable, mostrar progreso, verificar cada parte y marcar el backup como válido solo cuando todas las partes estén completas y verificadas.
- La descarga de `GLOBAL_BACKUP` se realizará directamente por partes desde una pantalla protegida, con sesión autenticada, HTTPS y validación de permisos en el servidor. No se usarán enlaces públicos ni enlaces temporales de un solo uso como mecanismo principal.
- CRM dispondrá de una operación independiente `KEY_BACKUP` para respaldar las claves criptográficas globales, separada de `GLOBAL_BACKUP` y `PURGE_BACKUP`.
- `KEY_BACKUP` incluirá las claves globales de configuración criptográfica y metadatos de versión, pero nunca contraseñas, tokens ni permisos administrativos sin protección.
- Al solicitar `KEY_BACKUP`, un `GLOBAL_ADMIN` deberá reautenticarse. CRM generará una clave externa aleatoria de 32 bytes mediante `random_bytes(32)`, la mostrará una sola vez por HTTPS y exigirá confirmación de copia para custodia externa.
- La clave externa no se almacenará en CRM, no se enviará por email, no aparecerá en logs y no se incluirá dentro del archivo cifrado. Si se pierde, el `KEY_BACKUP` será irrecuperable.
- El paquete se cifrará con AES-256-GCM o un modo autenticado equivalente. La restauración exigirá reautenticación, validación de integridad y confirmación explícita antes de reemplazar claves activas.
- La tarea será idempotente y registrará el año de ejecución para impedir duplicados.
- La limpieza se ejecutará desde el menú `Configuración`, mediante submenús protegidos.

# 10. Concurrencia e interfaz

## 10.1 PROTOCOLO DE CONCURRENCIA Y BLOQUEO ("LOCK_RECORD")

Para todo formulario o flujo crítico de edición, se implementará control concurrente mediante la tabla `SYS__LOCK`:
- **Variables Clave:** `LOCK_KEY` (identificador del registro) mapeado al campo `LOCK_ID`.
- **Campos de Control:** `RLOCK` ("1" activo, "0" libre) y `TSTAMP` (marca de tiempo exacta del bloqueo).

### 10.1.1 Lógica de Control Temporal (Expiración de 1 Hora):
1. **Bloqueo Expirado ($\ge$ 1 hora):** Si `RLOCK = '1'` pero la diferencia con `TSTAMP` es igual o mayor a una hora, el sistema lo considerará libre de forma automática, liberando el bloqueo anterior y asignando el control al nuevo usuario sin intermediar consulta.
2. **Bloqueo Activo (< 1 hora):** Si otro usuario retiene el registro activamente, se denegará el acceso directo de edición y se desplegará una pantalla/modal con la consulta explícita: *"El registro está siendo editado por otro usuario. ¿Desea continuar y tomar el control o cancelar?"*.
3. **Resolución:** Si el usuario elige continuar, se actualiza el registro de bloqueo con sus datos y un nuevo `TSTAMP`. Si cancela, se efectúa una redirección segura al menú anterior.

## 10.2 DISEÑO DE INTERFAZ Y VISOR CONSTANTE ("FRONT END")

### 10.2.1 Comportamiento Responsivo e index.php
- El archivo `index.php` actúa como el **único punto público de entrada** ubicado en la raíz del sistema web.
- Si no hay sesión válida, la ruta pública de entrada renderiza directamente el login (está **prohibido** redireccionar a sí misma para evitar bucles infinitos). Si la sesión es válida, redirige al dashboard Laravel mediante una ruta nombrada.
- La pantalla de login puede utilizar un diseño visual propio, independiente del Front End corporativo. Debe mantener HTTPS, CSRF, mensajes genéricos de autenticación, sesión segura, validación de `SYS_USERS.ROLE`, grupos activos y permisos normalizados, además de las demás reglas de seguridad.
- Después de autenticar y seleccionar la sucursal o vista consolidada permitida, todas las pantallas operativas y administrativas utilizarán el Front End corporativo definido en esta sección.
- La interfaz debe adaptarse nativamente a smartphones y PCs.
- **Distribución de Ancho en Modo PC:** El Renglón 1 y el Renglón 2 ocuparán el **90% del ancho visible**, alineados a la izquierda, dejando un 10% vacío a la derecha. En pantallas menores o iguales a `900px`, el ancho se expande automáticamente al **100%**.
- Todos los usuarios, excepto `BACKUP_OPERATOR` y la rutina inicial de instalación de ejecución única, utilizarán el Front End corporativo completo con sus zonas definidas. `BACKUP_OPERATOR` solo verá la interfaz exclusiva de `Backup Global Completo`; la rutina inicial de instalación tendrá una interfaz libre e independiente. Las fases posteriores de configuración sí utilizarán el Front End corporativo.

### 10.2.2 Arquitectura de Zonas del Front End
El Front End corporativo debe permanecer visible e inmutable durante la navegación, estructurando los módulos en un contenedor dinámico unificado bajo la siguiente distribución:

- **RENGLÓN 1 (Cabecera Superior):**
  - *Izquierda:* Texto estático `"CRM SERVICIOS"` (Formato Subtítulo).
  - *Derecha:* Nombre de usuario activo y botón `"Cerrar sesión"` (Formato Subtítulo, Color Azul).
- **RENGLÓN 2 (Navegación Corporativa):**
  - *Izquierda:* Logo corporativo con dimensiones físicas fijas de `399.36 x 62.4 píxeles`. Debe enlazar directamente a `BASE_URL/index.php`.
  - *Derecha:* Menú principal desplegable estructurado.
- **ÁREA DE CONTENIDO UNIFICADA:** Contenedor central dinámico donde se inyecta la lógica y pantallas de los submódulos.

### 10.2.3 Estructura de Opciones del Menú Principal
Construido diferenciando visualmente "Encabezados" e "Ítems":

1. **ÓRDENES** (Encabezado)
   - Ingreso de Órdenes $\rightarrow$ `NEW_ORDER`
   - Buscar Órdenes $\rightarrow$ `SEARCH_ORDER`
   - Listado de Órdenes $\rightarrow$ `LIST_ORDERS`
   - Deshabilitar Órdenes $\rightarrow$ `DISABLE_ORDER`
2. **CLIENTES** (Encabezado)
   - Alta de Clientes $\rightarrow$ `NEW_CUSTOMERS`
• Baja de Clientes $\rightarrow$ DEL_CUSTOMERS
• Modificación de Clientes $\rightarrow$ MOD_CUSTOMERS
• Listado de Clientes $\rightarrow$ LIST_CUSTOMERS
3. STOCK (Encabezado)
	• Alta de Stock $\rightarrow$ NEW_STOCK
	• Baja de Stock $\rightarrow$ DEL_STOCK
	• Modificación de Stock $\rightarrow$ MOD_STOCK
	• Listado de Stock $\rightarrow$ LIST_STOCK
	• Ingreso o Egreso de Stock $\rightarrow$ MOV_STOCK
4. AUXILIARES (Encabezado)
	• ABML Cargos $\rightarrow$ NDM_CHARGE
	• ABML Monedas $\rightarrow$ NDM_CURRENCY
	• ABML Tipos $\rightarrow$ NDM_KIND
	• ABML Notas $\rightarrow$ NDM_NOTES
	• ABML Código Postal $\rightarrow$ NDM_POSTAL_CODE
	• ABML Estados $\rightarrow$ NDM_STATUS
	• ABML Tipos de Impuestos $\rightarrow$ NDM_TAX_KIND
	• ABML Textos de Ingreso $\rightarrow$ NDM_TXT_IN
	• ABML Txt_Observ $\rightarrow$ NDM_TXT_OBSERV
	• ABML Txt_Presup $\rightarrow$ NDM_TXT_PRESUP
	• Configuración → CONFIGURATION

5. CONFIGURACIÓN (Encabezado)
	• ABML Users $\rightarrow$ NDM_USERS
	• Instalación y verificación $\rightarrow$ INSTALLATION
	• Administradores globales $\rightarrow$ GLOBAL_ADMINS
	• Configuración general $\rightarrow$ GENERAL_CONFIGURATION
	• Sucursales $\rightarrow$ BRANCHES
	• SMTP $\rightarrow$ SMTP_CONFIGURATION
	• Cifrado $\rightarrow$ CRYPTO_CONFIGURATION
	• Backup global $\rightarrow$ GLOBAL_BACKUP
	• Descargar Backup global $\rightarrow$ GLOBAL_BACKUP_DOWNLOAD
	• Backup de purga $\rightarrow$ PURGE_BACKUP
	• Descargar Backup de purga $\rightarrow$ PURGE_BACKUP_DOWNLOAD
	• Verificación de restauración $\rightarrow$ RESTORE_VERIFICATION
	• Limpieza anual $\rightarrow$ ANNUAL_PURGE
	• Resolución de problemas $\rightarrow$ RESOLVE_PROBLEMS

## 10.3 Tipografía y Escala CSS Corporativa
- Tailwind no autoriza estilos arbitrarios que contradigan la identidad corporativa. Su configuración deberá definir tokens para colores, tipografía, tamaños, espaciados y breakpoints aprobados. Las páginas operativas, administrativas, listados, formularios y errores continuarán utilizando la plantilla corporativa.
- **Fuente Global:** `font-family: "Helvetica LT W01 Roman", Helvetica, "Open Sans", Arial, sans-serif;`
- **Escala de Tamaños:**
  - `TÍTULO`: `font-size: 1.7em; font-weight: 700;`
  - `SUBTÍTULO`: `font-size: 1.5em; font-weight: 600;`
  - `ENCABEZADO DEL MENU`: `font-size: 0.84em; font-weight: 600;`
  - `ITEM DEL MENU`: `font-size: 0.72em; font-weight: 500;`
  - `TEXTO`: `font-size: 1.2em; font-weight: 500;`

## 10.4 Imagen corporativa y paletas de colores — actualización 2026-10-28

- Toda página HTML emitida por CRM Servicio utilizará la plantilla corporativa, incluidos listados, formularios, respuestas y pantallas de error.
- Las páginas creadas específicamente para impresión quedan exceptuadas; podrán utilizar o no el futuro membrete corporativo según cada caso. Los PDF tendrán diseño propio definido por documento.
- El logotipo se resolverá desde `SYS_CONFIG.CONFIG_ID = 'COMPANY_________LOGO'` y la imagen del servicio desde `SYS_CONFIG.CONFIG_ID = 'SERVICE________IMAGE'`. Ambos recursos son obligatorios durante la instalación y modificables desde la configuración global.
- `PALETTE_BLUE` es la paleta corporativa predeterminada. Las paletas aprobadas adicionales son `PALETTE_WARM_MODERN`, `PALETTE_EMERALD`, `PALETTE_TEAL_MODERN`, `PALETTE_VIOLET_MODERN`, `PALETTE_GRAPHITE`, `PALETTE_ORANGE_MODERN` y `PALETTE_HIGH_CONTRAST`.
- `SYS_CONFIG.CONFIG_ID = 'PALETTE_USER_CHANGE'` controla el cambio de paleta por usuarios comunes: `0` lo prohíbe y `1` lo permite. Inicialmente debe permanecer en `0`; solo `GLOBAL_ADMIN` puede modificarlo.
- El texto principal y el texto sobre fondo claro se representan con `#000000` en todas las paletas. Los colores secundarios se conservan según la definición aprobada de cada paleta.
- La ampliación de capacidad de `SYS_CONFIG.CONTENT` fue confirmada por el usuario. Cualquier cambio posterior sobre esa capacidad requiere revisión y autorización separada conforme a las reglas SQL.

# 11. Stock

## 11.1 Inventario, catálogo y movimientos de stock
- `GLO_STK_ITEMS_MAIN.STK_ID` identifica el artículo y `BRANCH_ID` identifica la sucursal real.
- `GLO_STK_ITEMS_MAIN.STK_QUANTITY` utiliza `DECIMAL(28,8) NULL DEFAULT NULL`. `NULL` significa que la cantidad inicial está pendiente de determinar; no equivale automáticamente a stock cero en las consultas de presentación.
- En el primer ingreso, la lógica transaccional tratará un saldo `NULL` como cero, registrará el ingreso y dejará `STK_QUANTITY` con el saldo numérico resultante.
- Todos los ingresos por compra y todos los egresos por venta deben registrarse en `GLO_STK_ITEMS_MOV`.
- `GLO_STK_ITEMS_MOV.QUANTITY` utiliza `DECIMAL(28,8) NOT NULL` y siempre almacena una cantidad positiva. `IN_OUT` define si la cantidad se suma o se resta.
- Los tipos permitidos son `PURCHASE`, `SALE`, `PURCHASE_RETURN`, `SALE_RETURN`, `ADJUSTMENT_IN`, `ADJUSTMENT_OUT`, `TRANSFER_IN`, `TRANSFER_OUT`, `REPAIR_IN` y `REPAIR_OUT`.
- La correspondencia de dirección es: `PURCHASE`, `SALE_RETURN`, `ADJUSTMENT_IN`, `TRANSFER_IN` y `REPAIR_IN` usan `IN_OUT = 'I'`; `SALE`, `PURCHASE_RETURN`, `ADJUSTMENT_OUT`, `TRANSFER_OUT` y `REPAIR_OUT` usan `IN_OUT = 'O'`.
- Una transferencia siempre genera dos movimientos dentro de la misma transacción: `TRANSFER_OUT` en la sucursal origen y `TRANSFER_IN` en la sucursal destino, vinculados por el mismo `TRANSFER_ID`.
- Las operaciones comerciales y de reparación deben conservar `REFERENCE_TYPE` y `REFERENCE_ID`. Los ajustes deben incluir una explicación no vacía en `MOV_NOTES`.
- `MOV_REQUEST_ID` es un UUID v4 generado por el servidor, obligatorio y único. El mismo valor se guarda en `SYS_AUDIT_LOGS.AUDIT_REQUEST_ID` para correlacionar la operación y su auditoría.
- `GLO_STK_ITEMS_MOV.USERS_ID` es obligatorio y referencia `SYS_USERS.USERS_ID` con `RESTRICT`/`NO ACTION`. Los movimientos confirmados son inmutables; las correcciones se realizan mediante nuevos movimientos compensatorios.
- Las transferencias y cualquier actualización de saldo deben ejecutarse dentro de una transacción con bloqueo pesimista de la fila del artículo (`SELECT ... FOR UPDATE`). El INSERT del movimiento y la actualización del saldo deben confirmarse juntos o revertirse juntos.
- El stock negativo solo se permite cuando `GLO_STK_ITEMS_MAIN.STK_NEGATIVE_ENABLED = '1'`. En cualquier otro caso, el egreso se rechaza sin insertar movimiento ni actualizar el saldo.
- El rechazo por stock insuficiente usa el código `VALIDATION-STOCK-001`, muestra un mensaje HTML seguro con stock disponible y cantidad solicitada, y se registra exclusivamente en `SYS_AUDIT_LOGS` como `AUDIT_APP = 'SERVICE'`, `AUDIT_TYPE = 'VALIDATION'`, `AUDIT_TABLE = 'GLO_STK_ITEMS_MOV'` y `AUDIT_RESULT = 'REJECTED'`. Esta es una excepción específica a la regla general de registro en `SYS_ERRORLOG`.
- Todo fallo inesperado posterior al inicio de una transacción ejecuta `ROLLBACK`, informa al usuario con un código seguro y registra el rollback en `SYS_ERRORLOG` mediante una conexión independiente para impedir que el registro sea revertido.

## 11.2 Reingeniería de stock — 2026-11-20

- La propuesta de inventario multidepósito se implementará en una etapa futura de Stock. Las decisiones, el mapeo propuesto y sus dependencias se conservan en `agents/stock_multideposito.md`; la implementación y ejecución SQL requieren su autorización específica.
- Cada división tiene un catálogo propio y los artículos se definen primero en su sucursal principal. Las demás sucursales pueden administrar existencias, ubicaciones, precios, disponibilidad, impuestos y parámetros locales autorizados.
- El nombre objetivo de la tabla de sucursales es `GLO_BRANCHES`; el dump revisado conserva el nombre anterior de la tabla de sucursales. Antes de usar el nombre objetivo, verificar el estado instalado y revisar el renombrado y sus referencias. `DIVISION_ID` identifica la división y `BCH_HQ` la sucursal principal dentro de ella.
- Una sucursal puede tener varios depósitos con ubicaciones internas. Lotes y series, cuando correspondan, se conservan por ubicación en movimientos, reservas y entregas. El disponible excluye las reservas; el total incluye el asignado. Vencidos y `SCRAP` permanecen separados del disponible y del total.
- Las listas de precios pueden ser comunes por división o locales por sucursal. El precio base se define por sucursal; cada artículo de una lista puede tener precio fijo o descuento sobre esa base. Los costos se administran centralmente en el HQ de la división.
- El stock negativo requiere habilitar tanto la configuración global por sucursal `STK___NEGATIVE_STOCK` de `GLO_BRANCH_CONFIG` como `STK_NEGATIVE_ENABLED` del artículo. Los agrupamientos de caja, palé y similares son descriptivos, en JSON, sin convertir unidades.
- Las decisiones pendientes para ajustes de pedidos, permisos, devoluciones y la relación entre vencidos y `SCRAP` se conservan en `dev_state/questions/2026-10-26-pendientes-inventario-usuarios.md`.

# 12. SQLite y Drive

## 12.1 Directiva aprobada — 2026-11-30: almacenamiento auxiliar Google Drive

- Ubicación oficial: CHATGPT/PROYECTOS/CRM, https://drive.google.com/drive/folders/1ffU-GfJXWa8ZNklVb7plgupbgcyq0drp . Las 13 bases auxiliares residen en sqlite/; backups/, snapshots/, exports/ y manifests/ conservan respaldos, continuidad, exportaciones y huellas SHA-256.
- GitHub conserva código, esquemas y directivas. Consultar el agente agents/coordinador_sqlite.md. Recuperar copias locales, comprobar SHA-256, integrity_check y foreign_key_check antes y después de trabajar. No abrir SQLite directamente sobre Drive. Un único escritor; comprobar revisión remota antes de publicar, conservar respaldo previo y no sobrescribir cambios concurrentes. Si no hay actualización binaria segura, publicar una copia versionada y registrar el manifiesto; no asumir sincronización automática.
- Las 13 bases iniciales se subieron y recuperaron; la igualdad SHA-256 e integridad fueron reportadas en la sesión anterior y deben verificarse nuevamente con evidencia reproducible. La carga histórica sigue parcial; inventario y esquema MariaDB pendientes. Sin secretos ni datos operativos; excluir auxiliares del despliegue. Esta directiva amplía de nueve a trece bases sin autorizar cambios de aplicación o MariaDB.

## 12.2 Operación SQLite auxiliar

Consultar `dev_state/sqlite/OPERACION.md` al iniciar tareas. Usar las trece bases según su finalidad; el inicializador versionado aún cubre nueve esquemas; contrastar hashes y decisiones con GitHub. No considerar un inventario de metadatos como revisión de contenido. No registrar PASS sin evidencia. Si SQLite no está disponible, continuar con fuentes oficiales y registrar la limitación; no inventar resultados. Excluir auxiliares del despliegue.

## 12.3 Directiva aprobada — 2026-11-30: SQLite auxiliar

SQLite autorizado para QA, incidencias, decisiones, tareas, diagnósticos y continuidad según `dev_state/sqlite/README.md`. MariaDB sigue siendo el motor operativo. Sin secretos ni datos reales; excluir bases de desarrollo del ZIP; exigir evidencia de pruebas. No amplía permisos de código o SQL de cada tarea.


## 13.00 funciones duplicadas  — 2026-12-26

- Antes de crear una función, buscá si ya existe una que haga lo mismo y llamala.
- Nunca uses `git commit --no-verify`. Si `tools/duplicadas.php` falla, eliminá el duplicado.



# 14. Historial de estado

## 14.1 Estado técnico verificado al 2026-11-10
- El espacio aislado `src/laravel/` ya contiene una aplicación Laravel mínima y reversible, sin mover ni sobrescribir la aplicación PHP heredada.
- Se instalaron Laravel `13.39.0` y Livewire `4.4.8` mediante Composer y se generó `src/laravel/composer.lock`.
- `php artisan about`, `php artisan route:list`, `php artisan package:discover` y la validación de sintaxis PHP fueron correctos.
- La aplicación Laravel contiene el proveedor `SYS_USERS`, login, cambio obligatorio de contraseña, selección de sucursal, contexto de sesión, usuarios, grupos, permisos y auditoría básica. La primera versión del login está disponible en el release activo; su estado y cobertura de pruebas se actualizan en la sección 14.11. La aceptación manual, cobertura integral y validación de producción siguen pendientes.
- Vite/npm están autorizados para configurarse en desarrollo y generar assets finales preempaquetados. Al 2026-10-30 su configuración y validación final siguen pendientes; el usuario final no ejecutará npm ni Vite.
- `SYS_SESSIONS` y `SYS_DRAFTS` forman parte del estado técnico confirmado y cualquier cambio posterior requiere revisión y autorización separada conforme a las reglas SQL.
- La regla de nombres minúsculos se mantiene para rutas, módulos y archivos de la aplicación CRM. Las clases Laravel deberán resolver explícitamente la tensión entre PSR-4, sensibilidad de mayúsculas del sistema de archivos y la nomenclatura histórica antes del empaquetado final.
- La batería de pruebas se organizará en `src/laravel/tests/unit/`, `feature/`, `integration/`, `livewire/`, `security/`, `fixtures/` y `support/`. Los reportes temporales se conservarán en `src/laravel/storage/testing/` y no contendrán secretos.
- Las pruebas funcionales e integración utilizarán una copia de desarrollo de MySQL/MariaDB. No se ejecutarán `DROP`, `TRUNCATE`, `migrate:fresh`, reemplazos masivos ni migraciones sobre la base real.

## 14.2 Estado técnico verificado al 2026-11-10

- La aplicación Laravel aislada contiene autenticación directa sobre `SYS_USERS`, autorización normalizada, cambio obligatorio de contraseña, selección de sucursal, administración básica de usuarios, grupos y permisos, y auditoría funcional inicial.
- La autorización vigente consulta `SYS_USERS.ROLE`, `SYS_USER_GROUPS` y `SYS_GROUP_PERMISSIONS`; no se debe volver a utilizar `SYS_USERS.PRIVILEGES` como fuente de autorización.
- `ALLOW` habilita una acción, `DENY` explícito prevalece y lo no declarado queda denegado.
- La sesión verifica `USER_DISABLED`, `SESSION_VERSION` y la disponibilidad de la sucursal seleccionada en cada solicitud protegida.
- La vista consolidada `BRANCH_ID = 0` solo existe en sesión y no puede persistirse en columnas que referencien `GLO_BRANCHES`.
- `src/template.php` y `src/temp_clear_session.php` fueron retirados el 2026-11-04 con autorización explícita. El resto del PHP legado se conserva hasta completar el retiro controlado.
- Las validaciones actuales son estáticas: sintaxis PHP, rutas, descubrimiento de paquetes y `artisan about`. Falta validación funcional contra una copia de desarrollo de MySQL/MariaDB.
- Las sesiones simultáneas, la implementación de instalador1 e instalador2, SMTP, backups, purgas, restauración, plantilla corporativa final y verificación de rollback continúan pendientes.
- El snapshot vigente de esta sesión es `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_10_FIN.md`.

## 14.3 Estado técnico verificado al 2026-11-11

- La batería inicial de CRM Servicio se ejecuta contra MySQL/MariaDB de desarrollo mediante `DB_DATABASE=crm_service_test`.
- Las pruebas con acceso a CRM usan transacciones y rollback; no crean tablas ni ejecutan `DROP`, `TRUNCATE` o `migrate:fresh`.
- La suite general validada el 2026-11-11 obtuvo 8 pruebas aprobadas y 1 omitida porque la integración requiere `CRM_INTEGRATION_DATABASE=1` explícito.
- La suite de integración ejecutada con `CRM_INTEGRATION_DATABASE=1` obtuvo 1 prueba aprobada y 7 assertions.
- Los informes se generan en `home/crm/shared/storage/testing/results/`: JUnit para herramientas y TestDox HTML/TXT para lectura humana.
- Los fixtures deben tolerar datos preexistentes en la copia de desarrollo y no exigir una cantidad fija de sucursales globales.
- La decisión de modificar código funcional de `src/` y actualizar dependencias queda pendiente de autorización específica.
- El snapshot vigente de esta sesión es `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_11_FIN.md`.

## 14.4 Estado técnico verificado al 2026-11-12

- Se revisó `specs/plantilla_corporativa.html` como referencia visual. La plantilla contiene barra superior, cabecera corporativa de tres renglones, área de contenido y pie, con ancho del 90% en escritorio y 100% hasta 900px.
- `database/computacioncom_crm.sql` contiene `SYS_DISABLED_BEHAVIOR`, sus índices y 18 filas iniciales. El dump conserva cambios adicionales realizados por el usuario para preparar tablas futuras; no se revierten ni se interpretan como módulos implementados.
- No se modificó código funcional de `src/`, `vendor/`, dependencias ni configuraciones protegidas durante esta actualización documental.
- El snapshot vigente de esta sesión es `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_12a.md`.

## 14.5 Estado técnico verificado al 2026-11-13

- Registro histórico: esa tarea se limitó a CRM Servicio. La arquitectura objetivo vigente abarca CRM Ventas, CRM Servicio y Administración Central; cada etapa conserva autorización propia.
- El cambio obligatorio de contraseña quedó validado mediante la ruta Livewire real. `EnsureCrmContext` permite el update firmado del componente `PasswordChange` en la ruta prevista, con cero o una llamada `save`; rechaza otros componentes, métodos y llamadas múltiples.
- Se agregó cobertura E2E en `home/crm/releases/0.0.1/tests/livewire/access_session_flows_test.php` para login, permisos, selección de sucursal, vista consolidada, cambio de IP, reautenticación privilegiada y tareas/emails `PENDING`.
- La suite pertinente de siete archivos pasó con 35 pruebas y 417 assertions; `php -l` pasó en los archivos modificados. La suite pasó en orden normal y reverso. Readiness de integración se omitió porque requiere `CRM_INTEGRATION_DATABASE=1` explícito.
- Los estados de email `PENDING` comprueban la cola, no la entrega SMTP.
- El modo de recuperación cuando no hay sucursales activas sigue incompleto: faltan decisiones funcionales sobre información, controles y confirmaciones para crear o rehabilitar sucursales. No se deben inventar ni cambiar SQL para completar ese flujo.
- CAPTCHA, historial de las últimas cinco contraseñas, procedimiento de desbloqueo administrativo, matriz de visibilidad/acciones por tabla y comportamiento funcional de `SYS_DISABLED_BEHAVIOR` siguen pendientes de definición, implementación o validación.
- No se modificó SQL ni el dump protegido; la aceptación para uso continúa pendiente.
- El snapshot vigente es `dev_state/snapshots/snapshot_contexto_tecnico_2026_11_13_FIN.md`.

## 14.6 Directiva y estado al 2026-11-17

- La documentación vigente y el plan de reorganización se actualizaron; el plan de movimientos sigue pendiente de aprobación explícita.
- Se actualizó la documentación de alcance, autenticación común Ventas/Service, estructura objetivo y topología de proxy no verificada.
- No se modificaron PHP, SQL, dependencias, archivos .env, vendor, ni el contenido de public_html. No se movieron archivos.
- El inventario de src/ y composer.json se hizo en modo de solo lectura. Los cambios de código/dependencias requieren autorización separada y alcance concreto.
- El snapshot de esta actualización se guarda en snapshots/snapshot_contexto_tecnico_2026_11_17_FIN.md.

## 14.7 Reorganización física local ejecutada — 2026-11-18

- La raíz Git continúa siendo `CRM_GITHUB/`; las áreas de asistencia, aplicación privada y entrada HTTP permanecen dentro del mismo repositorio. Se conservan versionados `.env` y `.env_prod` conforme a la instrucción explícita del usuario; nunca se publican bajo la raíz HTTP.
- El PHP legado está en `home/crm/legacy/src/`. Sus entradas, configuración y dependencias permanecen privadas. No se publica el flujo legado.
- Laravel completo está en `home/crm/releases/0.0.1/`. `version.json` permanece como fuente oficial en la raíz y se copia al release. Los módulos futuros usarán `home/crm/app/Modules/` como árbol fuente y se integrarán en cada release preparado.
- `.env`, `.env_prod` y `storage/` están en `home/crm/shared/`. Laravel resuelve allí el entorno y el almacenamiento. El proceso PHP necesita escritura limitada en `home/crm/shared/storage/` para sesiones, caché, vistas y logs; código, `vendor/`, configuración y assets no requieren escritura normal.
- `home/public_html/crm/` contiene el front controller Laravel y recursos HTTP de CRM. La raíz `home/public_html/` permanece disponible para otros usos y no redirige a CRM. El front controller apunta a `home/crm/current/`, que no existe en el checkout Windows: el symlink se creará durante el despliegue después de verificar el hosting. DocumentRoot y permisos de producción siguen pendientes.
- No se hicieron cambios SQL, pruebas de aplicación, commits ni operaciones en GitHub remoto, hosting o producción. La reorganización quedó preparada en el índice local de Git, sin commit.

## 14.8 Cierre documental — 2026-11-20

- El dump revisado contiene el campo DIVISION_ID en la tabla de sucursales con su nombre anterior y BCH_HQ. Las referencias históricas a BCH_CRM no describen ese dump; GLO_BRANCHES es el nombre objetivo y el estado efectivo del renombrado requiere verificación.
- La reingeniería de Stock se implementará en una etapa futura. El detalle se conserva en agents/stock_multideposito.md; las preguntas pendientes están en dev_state/questions/2026-11-20-pendientes-stock.md.
- La ejecución parcial de SQL informada por el usuario y las claves instaladas requieren diagnóstico directo. El intento de conexión remota devolvió SQLSTATE 2002; no se confirma el estado del servidor.
- La revisión documental de cierre no autoriza modificar código, dependencias, SQL instalado ni archivos protegidos. La ubicación actual del legado y Laravel es home/crm/legacy/src/ y home/crm/releases/0.0.1/.
- El snapshot de esta sesión es snapshots/snapshot_contexto_tecnico_2026_11_20_FIN.md.

## 14.9 Diagnóstico de código — 2026-11-20

- La revisión de solo lectura identificó referencias activas de Laravel a GLO_BRANCHES y BCH_CRM en autorización, sesión, selección de sucursal y administración; el dump revisado utiliza DIVISION_ID. El cambio de nombre de tabla también afecta recursos RBAC y pruebas.
- El inventario de archivos, riesgos y plan propuesto se conserva en dev_state/manuals/diagnostico_sucursales_divisiones_2026-11-20.md. No se ejecutaron pruebas ni se confirmó el estado remoto.
- Antes de implementar, verificar el esquema instalado y definir compatibilidad de sesión, permisos y auditoría. La revisión de lectura no autoriza cambios de código, SQL o dependencias.

## 14.10 Reorganización bajo home/crm — 2026-11-24

- La estructura local vigente agrupa módulos fuente, legado, releases y datos compartidos bajo `home/crm/`; la entrada web permanece en `home/public_html/crm/`.
- En Windows, `home/crm/current` es una junction local hacia `home/crm/releases/0.0.2/`. El front controller carga Laravel mediante esa ruta.
- El symlink de producción, DocumentRoot y permisos siguen pendientes de verificar con el hosting. La junction local no cambia el hosting ni la base de datos.
- En la reorganización de directorios no se ejecutaron pruebas; la verificación posterior del login queda registrada en la sección 14.11.

## 14.11 Estado de login y pruebas — 2026-11-24

- El release activo es `home/crm/releases/0.0.2/`, alcanzado localmente mediante la junction `home/crm/current`.
- La vista del login ofrece mostrar/ocultar contraseña y deshabilita el envío durante la autenticación. `bootstrap/app.php` apunta los assets públicos a `home/public_html/crm/`; el front controller carga Laravel por `home/crm/current/`.
- Las pruebas focalizadas de autenticación y acceso Livewire pasaron con 14 tests y 214 assertions en `crm_service_test`. `php -l` pasó para `bootstrap/app.php` y `app/Livewire/Auth/Login.php`.
- La prueba manual del navegador, la suite integral y la validación de hosting/producción siguen pendientes. No se modificó SQL ni se hizo despliegue.
- El snapshot vigente es `snapshots/snapshot_contexto_tecnico_2026_11_24_FIN.md`.

## 14.12 Sincronización de HOME/crm/app y HOME/crm/current — 2026-12-26

- Se fijó `HOME/crm/app/` como fuente única entre `HOME/crm/app` y `HOME/crm/current` y se sincronizó `current/` desde `app/`; ambos árboles quedaron idénticos (excluyendo `node_modules/`, `vendor/` y `storage/`). `app/bootstrap/app.php` adoptó la lógica *release-aware* de `current` (`basename(...) === 'releases'`), se creó `app/config/view.php` y se alinearon `readme.md` y `tests/README.md`. Publicado en `main` (`d705467`).
- `HOME/crm/current/version.json` recibió `"desarrollo": true`; el `version.json` de la raíz sigue siendo maestro y las copias (release de instalador2, `app` y `current`) coinciden. Queda pendiente que `scripts/increment_version.ps1` preserve `desarrollo` y los campos desconocidos.
- La migración de ambos `bootstrap/app.php` al contrato del mapa único (§5.5) con `useEnvironmentPath(CRM_CONFIG_DIR)`, `loadEnvironmentFrom('.env')`, `useStoragePath(CRM_STORAGE_DIR)` y `usePublicPath(CRM_PUBLIC_ROOT)`, más el punto de entrada que define esas constantes, sigue pendiente y requiere autorización separada.
- Esta sincronización es solo de código y documentación; no autoriza cambios SQL, de esquema, de datos ni despliegues.

## 14.13 Estado técnico — 2026-12-27

- Se consolidó la documentación del instalador en `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` (preguntas abiertas; IDs `I1/I2/R/DB/OP`; sección F «no volver a preguntar») y `dev_state/CRM_INSTALADORES_INSTRUCCIONES.md` (instrucciones/decisiones; §5 = pasos 1 y 2 de instalador2).
- Se eliminaron 37 archivos obsoletos/duplicados (snapshots de ráfaga 2026-11-12, preguntas iterativas, preguntas de instalador ya consolidadas, propuestas históricas de AGENTS y temporales) y se corrigieron las referencias colgantes en 19 `*.md`.
- Directivas: `§2.2` (`temp/` → `out_of_scope_crm/`, conservar sin modificar ni eliminar), `§2.2.1` (política de eliminación de `*.md` vacíos) y `§14.00` (funciones duplicadas). Herramientas: `tools/duplicadas.php` y `.githooks/pre-commit` (`core.hooksPath=.githooks`).
- Redefinición de pasos de instalador2: **paso 1 = Acceso** (mecanismo propio, independiente de instalador1); **paso 2 = localizar/leer `home_dir.php` + verificación** (pantalla dividida, selector Fase 1/Fase 2). Pasos 3+ pendientes. Corregidos `docs/manual_instalacion.md §3`, `docs/desarrollo/directivas/instalador/README.md` y `04_base_de_datos.md`.
- **Implementado local:** en `WWW/instalador2/releases/0.0.2/installer.php` el **paso 2** (Fase 1 = lista de verificación de instalador1; Fase 2 primer renglón `home_dir` = «Leído ok»; columnas invertidas `layout-invert` respecto de instalador1). Versión `0.0.2` y `version.json` sin cambios.
- **Validaciones:** `php -l` OK y `tools/duplicadas.php` OK. **No** hay prueba en hosting/HTTPS/MariaDB. **Sin cambios SQL.**
- Documentación asociada: `docs/desarrollo/modulos/instalador/funciones/instalador2_paso2.md` (nueva), `docs/desarrollo/modulos/instalador/README.md`, `dev_state/manuals/notas_de_desarrollo.md`. Snapshot en `out_of_scope_crm/snapshot_instalador2_paso2_2026-12-27_FIN.md`.
- `AGENTS.md §5.1` todavía numera pasos con la secuencia anterior; su corrección queda pendiente de autorización `CAMBIAR DIRECTIVAS`.

## 14.14 Directiva de instalador2 como controlador — 2026-12-29

- **Controlador y auxiliares:** `WWW/instalador2/releases/<versión>/installer.php` actúa como controlador (enrutado, sesión, CSRF, autorización del operador, estado de trabajos y presentación). Las tareas pesadas —extracción del ZIP de datos, extracción de `crm.zip` y actualización/verificación de base de datos— se ejecutan en programas auxiliares PHP reanudables por lotes, incluidos o invocados por el controlador, sin `exec` ni `proc_open`.
- **Ubicación y limpieza:** al ejecutarse instalador2, los auxiliares se mueven a `<HOME>/.config/install` y se invocan por ruta física; el controlador no expone URLs de invocación directa. Al finalizar, instalador2 borra sus propios archivos o indica mediante un PDF la lista exacta que debe borrar el operador. No se aplican permisos restrictivos generales al finalizar.
- **Reanudación:** la extracción procesa entre archivo y archivo y se detiene al alcanzar el corte configurable por defecto de 60 segundos; guarda el progreso (hash del ZIP, entradas extraídas, total, porcentaje, último archivo) en `<HOME>/.config/install/jobs/`, valida rutas internas, límites y permisos legibles (`0644`/`0777`), y no reanuda si el ZIP cambió.
- **Base de datos (dos ramas):** (1) informe: compara el esquema contra `blank_database.sql` del ZIP extraído y genera el plan y PDF clasificado por riesgo sin tocar la base; (2) aplicación: usa el mismo plan, exige autorización explícita del operador, respaldo verificado, verificación antes/después y vuelta atrás documentada. Si la base existe no se ejecutan `INSERT`/`UPDATE`/`DELETE`; los cambios riesgosos muestran advertencia y dejan decidir al operador; un fallo deja estado parcial visible y opción de restaurar el respaldo.
- **`crm.zip`:** detección manual en el directorio que indica la pantalla de instalador2, validando nombre, versión y estructura cuando se defina. El instalador indica la ruta concreta donde subir o colocar el ZIP y no asume `REQUEST_URI` ni rutas fijas. La estructura del ZIP queda pendiente de alinear primero con lo que produce GitHub.
- **Seguridad y auditoría:** registrar cada acción con código seguro e ID de solicitud; nunca mostrar ni registrar credenciales, `.env`, claves AES, tokens ni trazas. Los archivos y directorios creados por el instalador deben ser legibles por otros (`o+r` y `o+rx`), salvo secretos existentes que conservan `0600`.
- **Alcance:** estas decisiones se refieren a instalador2; la prohibición SQL del agente de IA en desarrollo no alcanza a la lógica autorizada del instalador (§3.1 y §6.1.2). El paso 5 (despliegue de `crm.zip`) y los pasos 3+ continúan pendientes de definición/implementación.

## 14.15 Estado local de instaladores — 2026-12-30

- **Instalador1:** `crm_install1_prepare_install_directory()` aplica `@chmod(0777)` a directorios existentes y creados; `crm_install1_prepare_downloads_directory()` también lo aplica a `<HOME>` y `<HOME>/descargas`, en discrepancia pendiente con la directiva de no reaplicar `chmod` sobre el HOME ingresado. Tras guardar `.env` correctamente la pantalla muestra solo «Continuar a .crypto». La revisión incluye «Instrucciones para instalador2» con destino calculado y ejemplo de ZIP de datos.
- **Instalador2:** implementa localmente extracción del ZIP de datos en `data/` con caché por SHA-256, lectura de `database_manifest.json`, normalización de versión y comparación de solo lectura contra `SYS_DATABASE_VERSIONS`; la verificación de acceso y decisión sobre base existente sigue siendo de solo lectura.
- **Discrepancia pendiente de decisión:** `WWW/newdata/export_blank_keep_data_cmd.php` genera `blank_data_export_<slug>_<YYYYMMDD_HHMMSS>_<sufijo>.zip`, mientras `crm_install2_db_export_zip()` solo acepta `blank_data_export_YYYYMMDD_HHMMSS.zip`. No se modificó código para resolverlo.
- **Documentación actualizada:** fichas y directivas de instalador1/instalador2, `docs/manual_instalacion.md`, `dev_state/manuals/notas_de_desarrollo.md`, `WWW/newdata/info/crear_base_limpia.md` y snapshot en `dev_state/snapshots/snapshot_contexto_tecnico_2026_12_30_FIN.md`. `concepts_brief.md` permanece en la raíz pendiente de ubicación.
- **Validaciones:** solo revisión documental; sin cambios PHP, SQL ni `version.json`, sin pruebas en hosting/MariaDB.

// eof
