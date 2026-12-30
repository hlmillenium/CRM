# Estado de configuración y verificación en instalador1

> **Vigencia 2026-12-23:** Este documento registra decisiones y estado de implementación de instalador1. Distingue lo implementado localmente de lo pendiente; no acredita pruebas en hosting.

## Pantalla de estado

La pantalla de estado de `WWW/instalador1/instalador.php` muestra una tabla **Requisito / Resultado** sin checkbox ni controles interactivos. Los estados visuales son:

- `OK` en verde: requisito cumplido o artefacto existente y válido.
- `FALTA` en rojo: requisito o artefacto requerido que no existe o no es escribible.
- `PENDIENTE` en ámbar: configuración aún no implementada. Estos elementos indican qué falta y permiten determinar la siguiente pantalla del instalador.

Elementos mostrados actualmente:

- Requisitos PHP: PHP 8.0 o superior, extensión ZipArchive, transporte HTTP (cURL o `allow_url_fopen`), sesiones PHP, `random_bytes()`, funciones JSON, funciones Base64, `hash_equals()` y HTTPS efectivo.
- Directorios: `__DIR__/.config/` del instalador; `<HOME ingresado>/` (creado manualmente por el usuario); `<HOME ingresado>/.config/`; `<HOME ingresado>/.config/install/`; y `<HOME>/descargas/` (implementado localmente; se crea en el paso previo a `.env` y se asegura al mostrar el paso `.env`). El subdirectorio `<HOME>/descargas/<fecha_hora>/` se creará al subir los archivos, no al crear la configuración.
- Archivos: `__DIR__/.config/home_dir.php` (implementado localmente con formato `CRM_INSTALL_HOME_V2` y mapa de rutas `home`, `config_dir`, `routes.document_root`, `routes.public_root`, `routes.public_url_path`, `routes.installer_directory`; instalador2 completa `storage_dir`, `releases` y `active_release` mediante helper atómico local, pendiente de invocar en el flujo); `.env` en `<HOME>/.config/.env` (implementado localmente); `.crypto` en `<HOME>/.config/.crypto` (implementado localmente). El mapa es la fuente de verdad para esas rutas; véase el [contrato de rutas](../../../manual_instalacion.md).

## Paso .env · Estado y ajustes aprobados (2026-12-23)

Implementado localmente en `WWW/instalador1/instalador.php`:

- Pantalla dividida: formulario de datos de `.env` a la izquierda y tabla de estado de la instalación a la derecha.
- Creación/edición de `<HOME físico del CRM>/.config/.env` con CSRF, conservación de `APP_KEY` y `DB_PASSWORD` existentes, generación de `APP_KEY` cuando falta, preservación de ajustes desconocidos y permisos `0600`.

Implementado localmente:

- Diseño **Fondo C · Minimalista**: fondo negro, sin cajas ni sombras, solo líneas finas grises; tabla de estado con color semántico.
- `APP_NAME` por defecto `CRM`.
- `APP_ENV` como desplegable con opciones explicadas.
- `APP_KEY` con botón **Generar** activo solo si no hay clave definida; si existe, mostrarla no editable en campo normal.
- `APP_DEBUG` como desplegable Activo/Desactivado.
- `APP_URL` derivada dinámicamente del servidor y terminada en `/index.php`, apuntando al ingreso versionado.
- `DB_CONNECTION` como desplegable con valores fijos.
- `DB_PASSWORD` oculta con repetición y validación de coincidencia.
- `SESSION_DRIVER` desplegable `database`/`file` con ajuste de campos; `SESSION_TABLE` fijo en `SYS_SESSIONS` y no editable en modo `database`.
- Tras guardar `.env` correctamente (2026-12-29), la respuesta muestra solo **«Continuar a .crypto»**; al recargar sin POST reaparece el formulario con los valores guardados.

Pendiente: crear/ajustar la entrada general `WWW/crm/index.php` como redirección al ingreso versionado y validar el flujo en hosting.

La rama de sesión con `handoff` vigente también reconstruye la tabla completa con el HOME registrado; no debe mostrar solo los controles iniciales.

## `handoff` de sesión

`$_SESSION['installer1_handoff']` es una marca temporal de sesión con `mode` (`clean` o `existing_confirmed`) y `created_at`. Instalador1 la conserva para sus flujos internos; la fase 2 ya no la emite ni la lee desde el 2026-12-24. La autorización de instalador2 usa su propia clave privada y sesión `__Host-Installer2SessionID`. El `handoff` vigente no reemplaza la comprobación de estado ni la clave de confirmación cuando existe configuración previa.

## Inventario de artefactos de configuración

El inventario de configuración incluye todos los archivos creados por el instalador, por ejemplo:

- `home_dir.php`.
- `.env`.
- `.crypto` y archivos de claves de configuración.
- Descargas y cualquier otro archivo o directorio de configuración que se agregue por pasos.

Quedan excluidos los **archivos de claves de acceso**, como `confirm_*.key` y el archivo de verificación del Paso 2. La condición de configuración completa se evalúa sobre todos los artefactos de configuración definidos hasta ese momento.

## Paso 1 · Clave única de confirmación

Si ya existe configuración previa, instalador1 debe mostrar la tabla completa de comprobaciones y exigir la clave única existente, incluso cuando el `handoff` de sesión siga vigente:

- La clave se guarda en `<HOME ingresado>/.config/install/confirm_YYYYMMDD_HHMMSS_<8 hex>.key` (32 bytes en hexadecimal, permisos `0600`, un solo uso).
- Se muestra la ubicación lógica, nunca el contenido.
- La validación exige HTTPS, CSRF, comparación de tiempo constante, límite de intentos y regeneración del ID de sesión.
- Al validar, el archivo de clave se consume y se continúa con la configuración pendiente.

**Estado:** la emisión, validación y exigencia unificada de la clave en la rama con `handoff` vigente están implementadas localmente; falta la prueba funcional en hosting.

## Paso 2 · Verificación al completar la configuración

Solo cuando todos los artefactos del inventario de configuración existen y son válidos:

1. El instalador muestra en pantalla un nombre de archivo y un contenido exacto.
2. El usuario crea manualmente ese archivo en `<HOME>/.config/install/` con ese nombre y contenido exactos.
3. El instalador valida que el archivo exista y coincida exactamente.
4. La clave mostrada es de un solo uso, vence a los 15 minutos y se consume al validarse.
5. Al validar correctamente, el instalador muestra el estado OK y continúa a instalador2.

Los archivos de claves de acceso no forman parte de la condición de configuración completa.

**Estado:** definido; pendiente de implementación.

## Flujo hasta cierre de fase 1 (implementado localmente)

- Paso previo a `.env`: retirado el 2026-12-24; instalador1 no realiza operaciones de base de datos ni crea o valida `db_reviewed.json`. La ayuda manual y el flujo de base de datos se trasladan a instalador2.
- Paso `.env` con pantalla dividida y enlace a `.crypto`.
- Paso `.crypto` con botón **Crear Crypto y Guardar**; al guardar redirige al menú de revisión.
- Menú de **Revisión de configuración** pantalla por pantalla: rutas/HOME/descargas, `.env` y `.crypto`. Incluye el recuadro **«Instrucciones para instalador2»** con el destino calculado `<raíz pública>/releases/<versión>/instalador2/`, la indicación de copiar allí `instalador2*.zip` y el ejemplo de ZIP de datos `blank_data_export_YYYYMMDD_HHMMSS.zip` (implementado localmente el 2026-12-29).
- Los auxiliares de preparación aplican `chmod 0777` temporal sobre directorios existentes y creados, incluidos `<HOME>` y `<HOME>/descargas` en `crm_install1_prepare_downloads_directory()`; el `chmod` sobre el HOME ingresado contradice la directiva de localización privada y queda pendiente de decisión.
- Botón **Cerrar fase 1 y pasar a fase 2**: exige `home_dir.php`, `.env` y `.crypto` válidos, regenera la sesión y redirige a la URL versionada `https://<sitio><routes.public_url_path>releases/<versión>/instalador2/installer.php`; ya no emite `installer1_handoff`. La versión proviene de `CRM_INSTALL1_VERSION`, inyectada en el empaquetado por `scripts/compilar_instalador1.php` desde `version.json`. El mapa `CRM_INSTALL_HOME_V2` con `routes.public_root` y `routes.public_url_path` confirmados está implementado localmente.

## Pendientes relacionados

- Ubicación definitiva resuelta para `.env` y `.crypto`: `<HOME físico del CRM>/.config/`; véase `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md`.
- Validar en hosting el paso `.crypto` (implementado localmente con formato JSON `CRM_CRYPTO_V1`, `key_id` aleatorio, botón **Crear Crypto y Guardar** y estado Ok en verde).
- Implementar el Paso 2 de verificación.
- Validar el flujo completo en hosting.

[Volver al índice](README.md) · [Localización privada](01_localizacion_privada.md) · [Validación de instalación previa](validacion_instalacion_previa.md)
