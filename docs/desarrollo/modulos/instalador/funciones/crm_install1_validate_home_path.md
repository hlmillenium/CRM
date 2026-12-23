# crm_install1_validate_home_path

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_validate_home_path(string $postedHome, array &$diagnostics): array
```

Valida la ruta física absoluta ingresada por el usuario para el HOME privado del CRM. Registra diagnósticos de DocumentRoot, directorio del instalador y ruta pública. Rechaza rutas vacías, sin `/` inicial, con byte nulo, que sean `/`, enlaces simbólicos, que existan con un tipo distinto de directorio, cuyo directorio padre no exista o que queden dentro de `DocumentRoot`. Devuelve un arreglo con `valid`, `exists`, `path` canónica, `document_root`, `install_directory`, `script_name` y `error`. No crea el directorio ni archivos.
