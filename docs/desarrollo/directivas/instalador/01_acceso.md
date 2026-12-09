# Paso 1 · Comprobación de acceso al instalador

## Objetivo

Comprobar que quien inicia el instalador tiene acceso a la carpeta privada del CRM en el servidor.

## Secuencia

1. El instalador genera un código aleatorio de acceso.
2. Guarda el código en un archivo dentro de:

   `HOME/.crm/instalador/acceso/`

3. La pantalla indica la ubicación y el nombre del archivo.
4. El usuario abre el archivo desde el administrador de archivos de cPanel y copia el código.
5. El usuario pega el código en la pantalla del instalador.
6. El instalador valida el código ingresado.
7. Si es correcto, muestra «Acceso validado» y habilita el botón «Continuar» para pasar al paso 2.
8. Si es incorrecto, informa el error y permite reintentar dentro del límite establecido.

## Protección

- El código se genera con un mecanismo criptográfico seguro.
- El archivo se guarda fuera de `public_html`, con permisos restrictivos, y su contenido no se muestra en la página web.
- La comprobación se realiza mediante HTTPS.
- El formulario utiliza protección CSRF.
- Se limitan los intentos y se protege la sesión validada.
- El código y su contenido no se registran en logs.
- Tras la validación, el código deja de ser válido.

El usuario lee y copia el código del archivo privado. El registro utilizado para la validación puede conservar un hash del código, sin guardar allí el valor original.

## Estado

El flujo definitivo está pendiente de integración y pruebas. Existe una prueba separada que debe revisarse antes de incorporarla al instalador; la prueba anterior usa otra ruta y no fue modificada por esta directiva.

## Paso siguiente

Una vez validado el acceso, continuar con [02 · Verificación del entorno](02_verificacion_entorno.md).

[Volver al índice](README.md)
