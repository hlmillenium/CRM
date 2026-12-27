# CRM — Preguntas del instalador (consolidado)

**Estado:** documento vigente de preguntas **abiertas** de instalador1 e instalador2.
**Fecha de consolidación:** 2026-12-26.
**Regla de uso:** aquí va **solo lo abierto**; lo resuelto se registra en la sección **F** como *"no volver a preguntar"* para evitar preguntas repetidas.

**Fuentes consolidadas (absorbidas por este documento y retiradas del repositorio el 2026-12-26):**
`preguntas_pendientes_instalador.md`, `2026-11-30-instalador.md`, `2026-12-10-instalador-rutas.md`, `2026-12-12-instalador.md`, `2026-12-22-instalador-configuracion.md` y `2026-12-24-instalador-rutas-y-pendientes.md` (bajo `dev_state/questions/`), más el cuestionario `temp/instalador2_preguntas.md` (§A P-01…P-28; §D/E/F aprobadas). Su contenido vigente está en este documento; el material original ya no se conserva.

**Advertencia:** este documento no autoriza cambios de código, SQL, archivos protegidos ni despliegues. No registrar secretos.

---

## A. Instalador1 — fase 1

- **I1-01.\*** Paso 2 de verificación: ¿se implementa en instalador1 antes de transferir o forma parte de instalador2? ¿Nombre y contenido exacto del archivo de verificación? (P-03)
- **I1-02.\*** Reanudación de fase 1: ¿cómo se conserva el progreso de módulos si la sesión se pierde o el proceso se interrumpe, con qué formato y ubicación? (P-04)
- **I1-03.\*** Entrega/despliegue de `crm.zip`: ¿quién lo valida y mueve desde `<HOME>/descargas/<fecha_hora>/`? ¿Instalador2 lo busca, lo vuelve a subir el usuario o lo descarga? ¿Qué ocurre si `instalador.zip` no se extrajo? (P-05)
- **I1-04.\*** Estructura final de despliegue por versión: paths privados/públicos exactos y cómo se crea `current` (Linux/Windows/hosting) si se conserva. (P-06, parcial por §F)
- **I1-05.\*** Entrada general `<raíz pública>/index.php` / `WWW/crm/index.php`: ¿redirección estática, archivo generado o configuración privada? ¿Cómo se elige la versión principal con varias activas? (P-07, parcial por §F)
- **I1-06.\*** Borrado/retención de ZIP: ¿se muestran ubicación final y se recuerda borrado manual, o hay excepción de limpieza automática? (P-08)
- **I1-07.\*** Ruta y acceso de `desarrollo.json` en el servidor; qué operaciones de `AGENTS §5.4` son obligatorias en instalador2. (P-10)
- **I1-08.\*** `version.json`: archivo maestro efectivo y mecanismo de sincronización con releases; ¿instalador2 debe rechazar un release sin booleano `desarrollo`? (P-11)
- **I1-09.\*** Migración de `home_dir.php` **V1 → V2** sin perder `home` ni sobrescribir configuración inválida: ¿regenera instalador1 con confirmación o se admite lector de transición? (#1 24-12)
- **I1-10.\*** Contenido exacto de `releases` y `active_release`: estructura de cada entrada (`private`/`public`), quién la escribe con varias versiones simultáneas, ¿`active_release` es string de versión o ruta? (#2 24-12)
- **I1-11.\*** `storage_dir` concreto: `<private_root>/shared/storage`, `<private_root>/storage`, `home/.crm/storage` u otro. (#3 24-12)
- **I1-12.\*** Layout canónico de la release privada: `<private_root>/releases/<versión>/` con `current` como symlink/junction u otra disposición. (#4 24-12)
- **I1-13.\*** Transporte del mapa a la entrada versionada y auxiliares: ¿constante/array o cada componente lo relee, evitando validaciones contradictorias? (#5 24-12)
- **I1-14.\*** Bloqueo HTTP de archivos internos de instalador2 (`security.php`, `preflight.php`, `version.json`): `.htaccess`/regla del servidor, guarda PHP o ambas; probar en Apache/cPanel (y Nginx si aplica). (#6 24-12)
- **I1-15.\*** Esquema de URL mostrado en confirmación: en desarrollo sin HTTPS, ¿se muestra el esquema actual y se impide continuar igualmente, o se exige HTTPS desde el inicio? (#7 24-12)
- **I1-16.\*** Host en la URL confirmada: ¿incluye `HTTP_HOST` o solo el camino? Debe validarse contra lista/configuración confiable. (#8 24-12)
- **I1-17.\*** Raíz fuera del DocumentRoot (alias/reescrituras): confirmar que no se requiere soportar alias en esta etapa. (#9 24-12)
- **I1-18.\*** Denegación de `.config/`: regla concreta por tipo de servidor y verificación de que un GET directo a `.config/home_dir.php` no expone contenido. (#10 24-12)
- **I1-19.\*** Puntos de entrada Laravel que definen constantes (`index.php` público, entradas versionadas, `artisan`, colas, PHPUnit, scripts): ¿helper privado `bootstrap/paths.php` o cada entrada lee el mapa? (#11 24-12)
- **I1-20.\*** Caché de configuración: quién ejecuta `config:clear`/`config:cache` con qué permisos; ¿se permite `artisan` por CLI en hosting compartido o se requiere otro mecanismo? (#12 24-12)
- **I1-21.\*** Public path por versión: ¿`CRM_PUBLIC_ROOT` apunta a `<raíz pública>` o `<raíz pública>/<versión>/`? Debe coincidir con `assets/` y `build/`. (#13 24-12)
- **I1-22.\*** Storage compartido entre versiones: ¿todas usan el mismo `storage_dir`? ¿Limpieza de cachés de vistas/configuración en cada despliegue? (#14 24-12)
- **I1-23.\*** Migración de código con heurísticas (`HOME/crm/current|app/bootstrap/app.php`, `WWW/crm/app/index.php`, `preflight.php`, `security.php`) al mapa/constantes. Requiere autorización separada. (#15 24-12)
- **I1-24.\*** Restos históricos (`src/laravel/`, `home/public_html/crm/`, `WWW/instalador1/`, `shared/storage`, `credenciales_mysql.php`, wizard Laravel en `specs/`, `agents/`, `skills/`, manuales): ¿se dejan como historia fechada o se marcan obsoletos en una limpieza posterior? (#16 24-12)
- **I1-25.\*** Diccionario de términos: incorporar `raíz pública`, `mapa de instalación`, `instalador2 paso 0` requiere la frase `ACTUALIZAR TERMINOS`. (#17 24-12)
- **I1-26.\*** `db_reviewed.json` existente en disco: confirmar que se conserva sin borrar y documentarlo como artefacto histórico. (#18 24-12)
- **I1-27.\*** Pruebas mínimas: aprobar matriz **T-23 a T-29** y definir si corren solo en entorno descartable o también en hosting autorizado. (#19 24-12)

---

## B. Instalador2 — fase 2

- **I2-01.\*** Lista cerrada y orden de módulos de instalador2, y qué queda en instalador1/instalador2 o solo verificación. (P-01)
- **I2-02.\*** Responsabilidad sobre `.env`, `.crypto` y base de datos: ¿instalador2 solo verifica y muestra OK/FALTA/PENDIENTE, o puede crear/editar? Condiciones. (P-02)
- **I2-03.** Verificación de base de datos en instalador2: ¿se conecta a MariaDB? ¿Validaciones obligatorias (conexión, tablas, columnas, integridad referencial, orfandad, charset/collation, versión del motor)? ¿Read-only vs escritura? ¿Autorización SQL? ¿Tablas/columnas obligatorias? (P-12)
- **I2-04.** Nomenclatura sucursales/divisiones: el dump usa `DIVISION_ID`/`BCH_HQ`; la doc usa `GLO_DIVISIONS`/`GLO_BRANCHES`. ¿Esquema exacto y conciliación? (P-13)
- **I2-05.** Sucursal principal de CRM Service inexistente/ambigua: ¿instalador2 la crea o solo muestra error e instrucciones? ¿Datos mínimos? ¿Qué si `GLO_BRANCHES` está vacía? (P-14). **Conflicto:** la antigua decisión de «vaciar la tabla» choca con la preservación de datos (`AGENTS §3.1`): prevalece la preservación.
- **I2-06.** Arranque inicial de administradores: ¿cómo se crean los dos `GLOBAL_ADMIN` cuando no existe ninguno? ¿Método de autenticación del paso? ¿Si ya existe uno, se crea el segundo igual? ¿Cómo se respeta la invariante de dos sin que un `GLOBAL_ADMIN` altere al otro? (P-15)
- **I2-07.** Códigos de recuperación: `AGENTS §8.3.4` dice 10 para el conjunto; `skills/crm-installer` dice 10 por cada `GLOBAL_ADMIN`. ¿Cuál rige? ¿Cuándo se muestran? (P-16)
- **I2-08.** Catálogo exacto de `SYS_CONFIG` y `GLO_BRANCH_CONFIG` de instalador2 (valores por defecto y validaciones): recursos `COMPANY_________LOGO`/`SERVICE________IMAGE`, proxy, SMTP (destinatario de prueba sin usuarios), backup (clave, retención, tamaño de parte), `archivos_crm`. (P-17)
- **I2-09.** Base temporal para pruebas de restauración: pruebas concretas, quién autoriza, almacenamiento cifrado de credenciales, caso "no se puede crear", y registro de `CHOICE-BACKUP-001` sin conexión configurada. (P-18)
- **I2-10.** `archivos_crm`: ruta física definitiva (`HOME/archivos_crm`, `HOME/.crm/archivos_crm`, otra), quién la crea y permisos finales. (P-19)
- **I2-11.** Permisos finales exactos por directorio/archivo (`0755`/`0750`/`0700`/`0600`); cómo aplicar `o-w` en Windows/hosting sin `chmod`; qué hacer si no puede verificarse. (P-20)
- **I2-12.** Bloqueo/retiro del instalador al cerrar: autoeliminar, renombrar/deshabilitar entradas, archivo de bloqueo o borrado manual; cómo se realiza una reinstalación legítima. (P-21)
- **I2-13.** Códigos de error y auditoría del instalador2 (`CATEGORIA-COMPONENTE-NNN`); ¿`SYS_ERRORLOG`/`SYS_AUDIT_LOGS` o log privado propio? ¿Cómo se registra antes de la conexión? (P-22)
- **I2-14.** Conflictos al extraer/actualizar con instalación previa: ¿se detiene, respalda, ofrece sobreescribir o instala versión paralela? ¿Qué es conflicto y cuál es el rollback? (P-23)
- **I2-15.** Pruebas en hosting/HTTPS/proxy: quién las ejecuta, qué evidencia se exige, entorno autorizado, y si el proxy del hosting está confirmado o sigue siendo suposición. (P-24)
- **I2-16.** Cobertura de pruebas del instalador nativo: ¿automatizada (PHPUnit/scripts) o basta manual documentada? (P-25)
- **I2-17.\*** **[SUSPENDIDA]** Creación controlada de base inexistente y validación posterior contra el listado de estructura/objetos de una base existente conservada (E-05/E-06/E-08).

- **I2-18.\*** **Redefinición de la numeración de pasos (2026-12-27).** Definidos hasta ahora: paso 1 = Acceso; paso 2 = leer `home_dir.php` + verificación (pantalla dividida Fase 1/Fase 2; en Fase 2 el primer renglón es `home_dir` = «Leído ok»). Falta la **lista completa** para renumerar `manual_instalacion.md`, `directivas/instalador/README.md` y los archivos `#NN_`. `AGENTS.md §5.1` también numera pasos → requiere `CAMBIAR DIRECTIVAS`.
- **I2-19.\*** **Contenido de cada lista de verificación:** confirmar los ítems de **Fase 1** (artefactos de instalador1: `home_dir.php`, `.env`, `.crypto`, rutas/permisos) y de **Fase 2** (módulos de instalador2), y los estados (`OK`, `FALTA`, `PENDIENTE`, «Leído ok»). (P-28)

---

## C. Rutas, mapa y configuración (transversal)

Preguntas de rutas del instalador aún sin cierre pleno (varias quedaron subordinadas por §F):

- **R-01.** ¿Cómo identificar y validar `HOME` sin depender de una estructura fija y qué ocurre si no puede identificarse?
- **R-02.** ¿Cómo proteger la pantalla y las rutas privadas antes de completar el acceso del paso 2?
- **R-03.** ¿Cómo verificar que el destino es privado con enlaces simbólicos, alias o raíces web múltiples?
- **R-04.** `.crypto`: ruta y formato definitivos, respaldo y recuperación (ubicación resuelta; rotación/custodia pendientes).
- **R-05.** ¿Qué mecanismo común selecciona la versión principal y dónde se conserva la ruta privada entre solicitudes?
- **R-06.** Transición desde `shared/.env` sin sobrescribir claves/ajustes e integridad.
- **R-07.** Cambios necesarios en `scripts`, CI y documentación por rutas `HOME`/`WWW`/`LEGACY`; revisión completa pendiente.

---

## D. Base de datos (referencia cruzada)

- **DB-01.** Ver `I2-03` (verificación en instalador2).
- **DB-02.** Estado del servidor remoto: el intento de conexión previo devolvió `SQLSTATE 2002`; confirmar esquema/RBAC efectivos antes de crear o recuperar `GLOBAL_ADMIN`, y conciliar el requisito histórico de dos administradores con la creación inicial de uno. *(origen: registro 2026-11-30, consolidado)*
- **DB-03.** Confirmar nombre anterior de la tabla de sucursales/`GLO_BRANCHES`, `BCH_CRM` y alcance de `BRANCH_ID` **sin cambios SQL**.

---

## E. Operación y hosting

- **OP-01.** Confirmar topología HTTPS/proxy, permisos reales de cPanel, symlink `current` y extensiones `pdo_sqlite`/Argon2id. *(origen: registro 2026-11-30, consolidado)*
- **OP-02.** Conciliar la validación de versión entre `preflight` y `security`; revisar propiedad y permisos del archivo privado.
- **OP-03.** Evidencia reproducible de pruebas previas y cobertura CI; verificación de HTTPS/CSRF/sesiones/revocación.

---

## F. Resueltas — NO volver a preguntar

Registradas para evitar repetición. **No re-preguntar**; si algo cambia, se actualiza aquí.

- **Resuelto 2026-10-29/previo (registro consolidado):** retención 12 meses de `SYS_AUDIT_LOGS`/`SYS_ERRORLOG`; limpieza anual desde el 1 de marzo con recordatorio sin bloquear; texto de menú `Resolución de problemas`; catálogo inicial de códigos de error; SMTP principal+alternativo, puerto `465`/`SSL/TLS`, remitente por sucursal; conmutación al alternativo con registro; email de prueba antes de habilitar SMTP; limpieza anual manual desde `Configuración`; `GLOBAL_ADMIN` ejecuta `GLOBAL_BACKUP`/`PURGE_BACKUP` y `BACKUP_OPERATOR` solo `GLOBAL_BACKUP`; sin programación automática.
- **Resuelto 2026-12-23:** `.env` → `<HOME>/.config/.env`; `.crypto` → `<HOME>/.config/.crypto`; `shared/.env` queda como transición y no se mueve/sobrescribe. (2026-12-22)
- **Resuelto por §F (2026-12-24/25):** P-09 (ruta `home_dir.php`/`.config`); P-06 y P-07 (parciales); F-01 a F-12 (mapa único `CRM_INSTALL_HOME_V2`, contrato de raíz pública, entrada versionada `dirname(__DIR__, 3)`, campos del mapa, representación `return []` + guard `CRM_INSTALL_MAP`, bootstrap Laravel con constantes).
- **Resuelto:** P-26 (throttle `installer2_throttle.json`, `CRM_INSTALL2_THROTTLE_V1`); P-27 (`db_reviewed.json` retirado de ambos instaladores; archivos existentes no se borran).
- **Aprobado §D / §E / §F (2026-12-24):** paso 0 de instalador2 (D-01…D-13: clave privada en archivo, `__Host-Installer2SessionID`, vigencia 15 min, throttle 30 min, consumo; E-01…E-07: PDO obligatorio, conectividad, existencia de base, base existente; F-01…F-12).
- **Históricas (no re-preguntar sin nueva evidencia):** del registro del 2026-12-12, las preguntas 2, 6, 8 y 9 quedaron subordinadas a las decisiones posteriores; la observación PHP 8.5.13 es histórica y no acredita compatibilidad.

---

## G. Trazabilidad

- IDs `I1/I2/R/DB/OP` son de este consolidado; entre paréntesis se conserva la referencia a la fuente original (`P-xx`, `#n 24-12`, archivo).
- Las decisiones aprobadas provienen de respuestas explícitas del usuario (`§D/E/F` del cuestionario consolidado).
- Las contradicciones **no** se resolvieron por suposición: quedan listadas arriba como preguntas o conflictos.
- No se han ejecutado pruebas funcionales en hosting, HTTPS real, MariaDB ni SQL para este documento.

---

**FIN DEL DOCUMENTO** — Consolidado de preguntas del instalador.
