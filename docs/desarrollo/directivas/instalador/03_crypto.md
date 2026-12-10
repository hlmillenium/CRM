# Paso 4 · Archivo .crypto y claves del CRM

> **Vigencia 2026-12-10:** Es el paso 4. El nombre del archivo se conserva para mantener enlaces existentes. Las rutas y referencias antiguas que aparecen debajo son antecedentes; consultar [índice vigente](README.md) y [localización privada](01_localizacion_privada.md). `.env` se prevé en `<raíz privada CRM>/.crm/config/.env`; la ubicación exacta de `.crypto` queda pendiente de definición. No se acredita implementación.


## Objetivo

Preparar `HOME/.crm/.crypto` para las claves criptográficas del CRM distintas de la `APP_KEY`. La APP_KEY pertenece a `HOME/.crm/.env`.

## Criterios

- Antes de crear claves, identificar cuáles se necesitan, su finalidad, ubicación, formato y dependencias. No se considera aprobado ni implementado un listado que aún no se definió.
- Comprobar si existen claves o datos cifrados que deban conservarse; nunca reemplazarlos automáticamente.
- Mantener el archivo privado, fuera de `public_html` y de las releases, con permisos restrictivos; no registrar ni mostrar secretos.
- Generar valores con aleatoriedad criptográficamente segura cuando corresponda; verificar almacenamiento y recuperación sin revelar los valores.
- La forma concreta de protección, conservación y recuperación de cada clave se definirá antes de implementar su generación.

## IV y compatibilidad

En discusiones anteriores se propuso usar un IV distinto para cada operación de cifrado nueva, pero existe una directiva histórica que menciona un IV fijo. La decisión final, el formato y la compatibilidad de los datos existentes quedan pendientes de definición; no alterar ni descartar valores existentes.

## Estado

Separación de archivos acordada. Catálogo de claves, formato de `.crypto`, controles e implementación pendientes de definición y pruebas.

[Volver al índice](README.md)
