# crm_install1_prepare_install_directory

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_prepare_install_directory(string $directory, array &$diagnostics): bool
```

Comprueba o crea un directorio de instalación sin aceptar enlaces simbólicos. Si el directorio ya existe aplica `@chmod($directory, 0777)`; si no existe, intenta crearlo con `mkdir($directory, 0777)`, aplica `@chmod($directory, 0777)` cuando la creación tuvo éxito y verifica que quede como directorio. Luego comprueba la escritura efectiva con `is_writable()` y registra las operaciones en `$diagnostics`. Los permisos `0777` son temporales durante la instalación y el cierre posterior debe retirar `o+w`. Devuelve `true` únicamente cuando el directorio existe y PHP puede escribir en él.

**Actualización 2026-12-29:** el código local aplica `chmod 0777` tanto a directorios existentes como a los creados; la indirecta `crm_install1_prepare_downloads_directory()` aplica la misma operación a `<HOME>` y `<HOME>/descargas`, en discrepancia con la directiva de no reaplicar `chmod` sobre el HOME ingresado (véase [verificación y cierre](../../../directivas/instalador/10_verificacion_y_cierre.md)). Queda pendiente decidir si se corrige el código o la directiva.
