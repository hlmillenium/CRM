# crm_install1_status_checks

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_status_checks(?string $home): array
```

Construye la lista ordenada de elementos de la pantalla de estado de instalador1 con su resultado (`OK`, `FALTA` o `PENDIENTE`): requisitos PHP, directorio `__DIR__/.config/`, directorio HOME privado ingresado y sus subdirectorios `.config` y `.config/install` (o pendientes si no hay HOME), carpeta de descargas pendiente, archivo `home_dir.php`, y archivos pendientes `.env` y `.crypto`. Comprueba existencia, tipo real y escritura sin crear ni modificar archivos; la comprobación de `home_dir.php` valida la marca mediante `crm_install1_read_home_file()`.
