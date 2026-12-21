# crm_install1_issue_confirmation

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_issue_confirmation(string $directory): ?array
```

Genera 32 bytes aleatorios, escribe la representación hexadecimal en un archivo `confirm_YYYYMMDD_HHMMSS_<sufijo>.key` creado de forma exclusiva y aplica permisos `0600`. Devuelve nombre y ruta física o `null`. El llamador no muestra el contenido.
