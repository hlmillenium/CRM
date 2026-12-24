# Paso 3 · Archivo .crypto y claves del CRM

> **Vigencia 2026-12-23:** Es el paso 3. El nombre histórico del archivo se conserva para mantener enlaces. La configuración privada se ubica en `<HOME físico del CRM>/.config/`, registrada dinámicamente en el paso 1. El formato JSON `CRM_CRYPTO_V1` está implementado localmente en instalador1.

## Objetivo y decisión de cifrado

Preparar `<HOME físico del CRM>/.config/.crypto` para una clave del CRM independiente de la `APP_KEY` de Laravel, que se almacena en `<HOME físico del CRM>/.config/.env`.

Para datos propios nuevos del CRM se acordó:

- AES-256-GCM.
- Clave de 32 bytes generada con aleatoriedad criptográficamente segura.
- Nonce de 12 bytes único por cada operación con la misma clave.
- Etiqueta de autenticación de 16 bytes.
- Rechazar el descifrado si falla la autenticación; no entregar datos parciales o no autenticados.
- No usar un IV fijo para GCM.

La representación versionada debe conservar, como mínimo, versión/formato, identificador de clave, nonce, etiqueta de autenticación y texto cifrado. Los límites de uso por clave, rotación y forma de serializar el contenido siguen pendientes de especificación e implementación.

## Datos existentes y preservación

El usuario indicó que no existen datos previamente cifrados que requieran compatibilidad. Si durante la instalación se encuentran archivos o claves existentes, conservarlos y detenerse ante fallos de lectura, valores ambiguos o conflictos; nunca regenerar una clave automáticamente.

## Protección y recuperación

Mantener `.crypto` fuera de `public_html` y de las releases, con permisos restrictivos para el usuario PHP. No mostrar ni registrar secretos. Antes de generar una clave, definir el formato concreto del archivo, su respaldo protegido fuera del servidor, custodia, restauración y autorización de acceso. También debe identificarse qué datos concretos del CRM usarán este cifrado.

Para este almacenamiento local no se incorpora RSA ni ML-KEM como requisito. La `APP_KEY` de Laravel conserva su mecanismo propio.

## Diagnóstico de entorno reportado

El usuario informó que el 2026-12-09 ejecutó un diagnóstico PHP independiente en el servidor del CRM. La evidencia reportada muestra PHP 8.5.13 y resultados satisfactorios para OpenSSL, aleatoriedad, AES-256-GCM, cifrado/descifrado y rechazo de datos modificados. Esa ejecución no verifica la integración del instalador, almacenamiento persistente de claves ni recuperación. La captura de evidencia se conserva por el usuario.

## Formato aprobado y estado — 2026-12-23

Formato JSON definitivo en `<HOME físico del CRM>/.config/.crypto`:

```json
{
  "format": "CRM_CRYPTO_V1",
  "algorithm": "AES-256-GCM",
  "active_key_id": "<8 hex aleatorios>",
  "keys": {
    "<id>": "base64:<32 bytes>"
  }
}
```

- El identificador inicial de clave es aleatorio corto (8 caracteres hexadecimales).
- Pantalla de instalador1 dividida con diseño Fondo C Minimalista: izquierda con títulos de campos y derecha con estado. Si `.crypto` existe y es válido, cada campo muestra **Ok** en verde; si falta, muestra el botón **Crear Crypto y Guardar**.
- El botón **Crear Crypto y Guardar** genera la clave AES-256-GCM, guarda directamente `.crypto` con permisos `0600`, redirige al menú de revisión de configuración y allí `.crypto` figura como **Ok** en verde. La clave no se muestra. Esta decisión es una excepción a la visualización temporal editable de AGENTS §7.1.4 y queda pendiente de alineación documental expresa.
- Si el archivo existe, siempre se conserva; si es inválido, ilegible o ambiguo, se detiene sin sobrescribir ni regenerar.
- Se agregaron comprobaciones obligatorias de OpenSSL y AES-256-GCM en los requisitos PHP.
- Implementado localmente en `WWW/instalador1/instalador.php`; pruebas funcionales en hosting pendientes.
- Límites de uso, rotación, custodia, recuperación, respaldo y datos concretos que usarán este cifrado siguen pendientes de definición.

[Volver al índice](README.md)
