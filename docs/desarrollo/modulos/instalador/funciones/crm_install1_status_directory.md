# crm_install1_status_directory

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_status_directory(string $path, bool $mustBeWritable = true): string
```

Evalúa el estado de un directorio para la pantalla de estado. Devuelve `OK` si la ruta existe, es un directorio real, no es un enlace simbólico y, cuando `$mustBeWritable` es verdadero, PHP puede escribir en él. Devuelve `FALTA` en caso contrario. No crea ni modifica directorios.
