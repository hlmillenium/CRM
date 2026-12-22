# 10 · Verificación final y cierre

> **Vigencia 2026-12-19:** Es el paso 9. El nombre del archivo se conserva para mantener enlaces existentes. Las rutas y referencias antiguas que aparecen debajo son antecedentes; consultar [índice vigente](README.md) y [preparación inicial](01_acceso.md). `.env` se prevé en `<HOME físico del CRM>/.config/.env`; la ubicación exacta de `.crypto` queda pendiente de definición. No se acredita implementación.


Comprobar los resultados de las fases aplicables, presentar un resumen sin secretos y controlar el cierre del instalador. Verificar que los pasos sensibles queden protegidos y que no se puedan repetir de forma no autorizada. Registrar resultados de pruebas y limitaciones con evidencia.

**Estado:** pendiente de integración y validación. No declarar concluida la instalación por el solo hecho de que el diagnóstico preliminar o la prueba de acceso muestren OK.

**Pendiente obligatorio de permisos:** durante la instalación, instalador1 puede dejar temporalmente con permisos `0777` los directorios que necesita crear y escribir (`<directorio del instalador>/.config`, `<HOME ingresado>/.config` y `<HOME ingresado>/.config/install`). La ruta `<HOME ingresado>` es la raíz CRM literal indicada por el usuario; no se agrega otro subdirectorio `crm`. Al finalizar la instalación completa, instalador2 debe retirar el permiso `o+w` de esos directorios, aplicar permisos restrictivos compatibles con la operación normal, conservar escritura solo en ubicaciones runtime necesarias y verificar cada resultado. No declarar la instalación finalizada si esa limpieza o su verificación falla.

[Volver al índice](README.md)
