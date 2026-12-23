# crm_install1_prepare_install_directory

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_prepare_install_directory(string $directory, array &$diagnostics): bool
```

Comprueba o crea un directorio de instalación sin aceptar enlaces simbólicos. Si no existe, intenta crearlo con `mkdir($directory, 0777)` y verifica que quede como directorio. Luego comprueba la escritura efectiva con `is_writable()` y registra las operaciones en `$diagnostics`. No intenta aplicar `chmod` sobre directorios existentes ni sobre los creados. Devuelve `true` únicamente cuando el directorio existe y PHP puede escribir en él.
