# Paso 3 · Archivo .env y APP_KEY

> **Vigencia 2026-12-10:** Es el paso 3. El nombre del archivo se conserva para mantener enlaces existentes. Las rutas y referencias antiguas que aparecen debajo son antecedentes; consultar [índice vigente](README.md) y [localización privada](01_localizacion_privada.md). `.env` se prevé en `<raíz privada CRM>/.crm/config/.env`; la ubicación exacta de `.crypto` queda pendiente de definición. No se acredita implementación.


## Objetivo

Preparar `HOME/.crm/.env`, donde se guardará la configuración del entorno y la `APP_KEY` de Laravel. La ubicación está acordada; el código actual todavía debe adaptarse para cargarla.

## Secuencia

1. Después de validar el acceso del paso 1, comprobar PHP, extensiones necesarias, directorios, permisos y disponibilidad de generación aleatoria segura. Si una comprobación imprescindible falla, explicar el problema y permitir volver a verificar.
2. Comprobar el acceso a `HOME/.crm/` y buscar una configuración y clave ya existentes, incluidas las ubicaciones anteriores que puedan estar en uso, como `HOME/crm/shared/.env`.
3. Si existe una APP_KEY válida, conservarla. Si hay varias claves distintas, o una clave existente no se puede validar, detenerse e informar sin sustituir ninguna.
4. Solo para una instalación nueva y cuando se haya comprobado que no existe una clave que deba conservarse, generar una APP_KEY adecuada a la configuración del cifrado de Laravel.
5. Preparar o completar el archivo sin borrar ajustes existentes ni exponer claves. Registrar únicamente los valores que ya estén disponibles; completar URL y conexión de base de datos en las fases correspondientes.
6. Verificar lectura y formato de la clave y que Laravel pueda usar la configuración efectiva. Comprobar caché de configuración cuando corresponda.
7. Mostrar el estado sin revelar la clave y habilitar la continuación al paso 3 si las verificaciones necesarias son satisfactorias.

## Protección y continuidad

- Mantener `.env` fuera de `public_html` y de las releases, con permisos restrictivos adecuados al usuario de PHP.
- No mostrar ni registrar la clave; conservar una copia verificable de configuración antes de una transición o cambio que pudiera afectar una instalación existente.
- No sustituir ni regenerar una clave existente por un error de lectura o de permisos. Las demás claves del CRM se tratan en `.crypto`.
- El instalador inicial funciona sin Laravel ni una conexión inicial a MariaDB; una comprobación real de arranque Laravel puede realizarse una vez disponibles sus dependencias y debe reportarse por separado.

## Estado

Definición acordada; generación, integración de la ruta y pruebas pendientes. El diagnóstico preliminar existente todavía consulta la ubicación anterior.

[Volver al índice](README.md) · [Paso 3](03_crypto.md)
