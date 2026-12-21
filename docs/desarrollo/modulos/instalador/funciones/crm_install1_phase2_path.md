# crm_install1_phase2_path

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_phase2_path(string $scriptPath): ?string
```

Valida el sufijo de la ruta pública de instalador1 y devuelve la ruta hermana de instalador2 con barra final. Devuelve `null` si no coincide. No usa el host ni parámetros de query.
