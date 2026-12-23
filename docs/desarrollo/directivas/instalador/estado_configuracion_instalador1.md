# Estado de configuración y verificación en instalador1

> **Vigencia 2026-12-22:** Este documento registra decisiones y estado de implementación de instalador1. Distingue lo implementado localmente de lo pendiente; no acredita pruebas en hosting.

## Pantalla de estado

La pantalla de estado de `WWW/instalador1/instalador.php` muestra una tabla **Requisito / Resultado** sin checkbox ni controles interactivos. Los estados visuales son:

- `OK` en verde: requisito cumplido o artefacto existente y válido.
- `FALTA` en rojo: requisito o artefacto requerido que no existe o no es escribible.
- `PENDIENTE` en ámbar: configuración aún no implementada. Estos elementos indican qué falta y permiten determinar la siguiente pantalla del instalador.

Elementos mostrados actualmente:

- Requisitos PHP: PHP 8.0 o superior, extensión ZipArchive, transporte HTTP (cURL o `allow_url_fopen`), sesiones PHP, `random_bytes()`, funciones JSON, funciones Base64, `hash_equals()` y HTTPS efectivo.
- Directorios: `__DIR__/.config/` del instalador; `<HOME ingresado>/` (creado manualmente por el usuario); `<HOME ingresado>/.config/`; `<HOME ingresado>/.config/install/`; y `<HOME>/descargas/<fecha_hora>/` (pendiente).
- Archivos: `__DIR__/.config/home_dir.php` (implementado); `.env` y `.crypto` (pendientes).

La rama de sesión con `handoff` vigente también reconstruye la tabla completa con el HOME registrado; no debe mostrar solo los controles iniciales.

## `handoff` de sesión

`$_SESSION['installer1_handoff']` es una marca temporal de sesión con `mode` (`clean` o `existing_confirmed`) y `created_at`. No es una clave ni un archivo persistente. Instalador1 la valida hasta 30 minutos; instalador2 exige ese estado y lo limita a 15 minutos. Si la sesión se cierra, se borra la cookie o expira el tiempo, deja de ser válida. El `handoff` vigente no reemplaza la comprobación de estado ni la clave de confirmación cuando existe configuración previa.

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

**Estado:** la emisión y validación de la clave existen localmente; queda pendiente unificar la exigencia de la clave en la rama con `handoff` vigente.

## Paso 2 · Verificación al completar la configuración

Solo cuando todos los artefactos del inventario de configuración existen y son válidos:

1. El instalador muestra en pantalla un nombre de archivo y un contenido exacto.
2. El usuario crea manualmente ese archivo en `<HOME>/.config/install/` con ese nombre y contenido exactos.
3. El instalador valida que el archivo exista y coincida exactamente.
4. La clave mostrada es de un solo uso, vence a los 15 minutos y se consume al validarse.
5. Al validar correctamente, el instalador muestra el estado OK y continúa a instalador2.

Los archivos de claves de acceso no forman parte de la condición de configuración completa.

**Estado:** definido; pendiente de implementación.

## Pendientes relacionados

- Resolver la ubicación definitiva de `.env` y `.crypto`; véase `dev_state/questions/2026-12-22-instalador-configuracion.md`.
- Implementar `.env`, `.crypto`, carpeta de descargas y sus comprobaciones en el inventario.
- Implementar la exigencia unificada de la clave del Paso 1 y el Paso 2.
- Validar el flujo completo en hosting.

[Volver al índice](README.md) · [Localización privada](01_localizacion_privada.md) · [Validación de instalación previa](validacion_instalacion_previa.md)
