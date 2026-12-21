# crm_install1_has_existing_state

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_has_existing_state(string $configDirectory): bool
```

Busca primero `home_dir.php` y después cualquier entrada en el directorio `.config/` junto al instalador1 (`__DIR__/.config/`). No lee archivos. Si no puede inspeccionar la ruta, devuelve `true` para detenerse de forma segura.
