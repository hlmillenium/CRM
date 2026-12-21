# crm_install1_prepare_key_directory

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_prepare_key_directory(string $home): ?string
```

Prepara `<HOME>/crm/.config/install/` con permisos privados cuando falta. Rechaza componentes simbólicos, destinos no escribibles, `DOCUMENT_ROOT` ausente/no resoluble y directorios dentro de `DOCUMENT_ROOT`. Devuelve la ruta física o `null`; no cambia permisos de directorios preexistentes.
