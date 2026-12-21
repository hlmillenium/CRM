# Manual de instalación de CRM

> **Estado documental:** este manual refleja el diseño acordado del instalador al 2026-12-20. El bootstrap autónomo, el segundo instalador, el empaquetado y las pruebas integrales siguen pendientes. La documentación no acredita que el proceso esté implementado ni que las rutas o permisos estén disponibles en un hosting.

## 1. Modelo de instalación vigente

La instalación se realiza en dos niveles, conforme a las [directivas del instalador](desarrollo/directivas/instalador/README.md):

1. **Paso 1 — bootstrap PHP nativo:** el usuario coloca un único `installer.php` en la ubicación pública elegida. El archivo es autónomo, compatible con PHP 8.0 o superior y no carga Laravel ni llama inicialmente a `preflight.php` u otros archivos PHP. Comprueba los requisitos iniciales, selecciona paquetes, determina las rutas y prepara los directorios.
2. **Pasos 2 a 10 — segundo instalador:** luego de validar y extraer `instalador.zip` en la release privada, el bootstrap transfiere el control al instalador incluido allí. Este distribuye `crm.zip` y guía la configuración posterior.

El paso 1 no requiere conexión inicial a MariaDB y no crea bases, modifica usuarios ni altera esquemas. Cualquier operación SQL queda sujeta a autorización SQL específica y a las reglas de preservación de datos. No se debe ejecutar `migrate:fresh`, `DROP`, `TRUNCATE` ni reemplazos masivos sobre una base existente.

## 2. Paso 1: bootstrap, localización y preparación

La descripción detallada está en [Paso 1 · Bootstrap, localización y preparación de directorios](desarrollo/directivas/instalador/01_localizacion_privada.md).

### 1a. Comprobaciones y paquetes

El bootstrap comprueba PHP (mínimo previsto 8.0), `ZipArchive`, transporte HTTP mediante cURL o `allow_url_fopen`, espacio y conectividad saliente a GitHub. Consulta un Release fijado o `latest` en el repositorio privado y verifica que `instalador.zip`, `crm.zip` y `checksums.txt` pertenezcan a la misma versión. Si PHP no puede descargar los archivos, ofrece recibirlos manualmente junto a `installer.php`.

El diseño permite un fine-grained token con acceso de lectura al repositorio. Su valor nunca debe aparecer en pantalla, documentación, logs o mensajes.

### 1b. Rutas y versión

- `INSTALL_DIR` se obtiene con `__DIR__`.
- `REQUEST_URI` se lee de `$_SERVER['REQUEST_URI']` sin query string.
- `DOCROOT` se deduce al comparar el tramo público de la solicitud con el final de `INSTALL_DIR`. Si no coincide, el proceso se detiene con un error corregible; no se inventa una ruta alternativa.
- `HOME` se detecta desde un prefijo `/home/<usuario>` en `INSTALL_DIR`. Si no se puede deducir, el instalador solicita la ruta absoluta completa.
- `VERSION` proviene del Release seleccionado. Si la URL identifica una versión, debe coincidir; el formato permitido es `MAJOR.MINOR.PATCH`.

Para la versión de ejemplo `0.0.2`, el mapeo objetivo es:

| Uso | Ruta objetivo |
| --- | --- |
| Release privada | `<HOME>/crm/releases/0.0.2/` |
| Entrada y recursos públicos | `<DOCROOT>/crm/0.0.2/` |
| Descargas de esta ejecución | `<HOME>/crm/descargas/<fecha_hora>/` |

`HOME` no se calcula a partir de `DOCROOT` ni de `REQUEST_URI`. Por ejemplo, conocer `/var/www/html/crm` y `/crm` no basta para deducir `/home/<usuario>`; si no aparece en `INSTALL_DIR`, se solicita el HOME absoluto. La configuración del hosting debe confirmar cómo se relacionan el DocumentRoot y la URL pública.

### 1c. Directorios, permisos y traspaso

El bootstrap intenta crear las rutas requeridas y realiza operaciones reales de lectura, escritura y acceso con el usuario efectivo de PHP. No supone que este sea el propietario de la cuenta CRM. Si falla, enumera cada ruta y operación afectada e indica una instrucción Linux segura; no ejecuta `chown` o `chmod`, no usa `0777` y deriva al proveedor si no puede determinar el usuario, grupo o ACL adecuados. «Revisar y aprobar» vuelve a ejecutar los chequeos y solo permite continuar cuando todos pasan.

Después de validar directorios, coloca los tres assets en el directorio privado de descargas, comprueba sus SHA-256 con `checksums.txt`, extrae `instalador.zip` en la release correspondiente y le transfiere el control al segundo instalador. Conserva los tres archivos tanto en éxito como en error e informa su ubicación para que el usuario pueda borrarlos manualmente. Protege el flujo contra ejecuciones repetidas y se autoelimina al concluir si PHP tiene permiso; de lo contrario muestra la acción manual.

La estructura por versión es un objetivo aprobado, no una configuración verificada en hosting. La identidad efectiva de PHP, las ACL y el acceso a `HOME` deben comprobarse en el entorno.

## 3. Pasos del segundo instalador

El segundo instalador recorre esta secuencia. Los requisitos de cada fase se mantienen en los archivos enlazados:

| Paso | Fase | Referencia |
| --- | --- | --- |
| 2 | Acceso al instalador | [01_acceso.md](desarrollo/directivas/instalador/01_acceso.md) |
| 3 | Archivo `.env` y `APP_KEY` | [02_env.md](desarrollo/directivas/instalador/02_env.md) |
| 4 | Claves propias y `.crypto` | [03_crypto.md](desarrollo/directivas/instalador/03_crypto.md) |
| 5 | Base de datos | [04_base_de_datos.md](desarrollo/directivas/instalador/04_base_de_datos.md) |
| 6 | División y sucursal | [05_division_y_sucursal.md](desarrollo/directivas/instalador/05_division_y_sucursal.md) |
| 7 | Configuración general | [07_configuracion_general.md](desarrollo/directivas/instalador/07_configuracion_general.md) |
| 8 | Usuarios y permisos | [08_usuarios_y_permisos.md](desarrollo/directivas/instalador/08_usuarios_y_permisos.md) |
| 9 | Notificaciones y respaldo | [09_notificaciones_y_respaldo.md](desarrollo/directivas/instalador/09_notificaciones_y_respaldo.md) |
| 10 | Verificación final y cierre | [10_verificacion_y_cierre.md](desarrollo/directivas/instalador/10_verificacion_y_cierre.md) |

El paso de base de datos debe conservar los datos existentes. El instalador no recrea una base ni aplica cambios de esquema sin la autorización correspondiente. Las claves y configuraciones existentes se conservan: un fallo de lectura no autoriza reemplazarlas ni regenerarlas.

La ubicación privada prevista para `.env`, `.crypto` y `storage` debe conciliarse con las directivas vigentes y verificarse antes de considerarla implementada. No se deben inferir rutas finales en el servidor a partir de este diseño.

## 4. URL pública y ubicación privada

La URL pública depende de la ubicación real de la entrada y del `BASE_URL` configurado. En una URL general, las entradas pueden dirigir a una versión seleccionada mediante un mecanismo común aún por definir. Las versiones públicas versionadas deben corresponder a releases privadas con la misma versión.

Nunca se publica `vendor/`, `.env`, `storage/` ni el código privado. No se generan URL que incluyan `/src/`. La estructura objetivo y el estado implementado deben verificarse por separado; en particular, el mapeo del hosting, el DocumentRoot, las reglas de reescritura y los permisos no se dan por confirmados.

## 5. Seguridad y preservación

- Las operaciones sensibles requieren HTTPS, autorización y protección CSRF.
- No mostrar secretos, contraseñas, claves, IV, tokens, credenciales ni trazas sensibles.
- No ejecutar comandos arbitrarios ni SQL recibido del usuario.
- No sobrescribir configuraciones privadas ni regenerar secretos existentes ante errores de lectura.
- No modificar el dump protegido ni ejecutar cambios SQL sin autorización específica.
- Distinguir siempre el diseño documentado de la implementación y de los resultados efectivamente verificados.

## 6. Estado conocido

Al 2026-12-20, el bootstrap autónomo, las descargas desde GitHub, la validación SHA-256, el modo manual, el segundo instalador, GitHub Actions y las pruebas del flujo completo siguen pendientes. Tampoco están verificados en hosting el usuario/grupo efectivo de PHP, su acceso a `HOME`, las ACL ni la configuración de cPanel. El estado de continuidad de esa fecha está registrado en el snapshot local correspondiente.
