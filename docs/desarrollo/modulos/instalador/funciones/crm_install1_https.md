# crm_install1_https

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_https(): bool
```

Comprueba HTTPS mediante `$_SERVER['HTTPS']` o puerto 443. No confía en encabezados reenviados. Si el servidor está detrás de un proxy, la aceptación depende de la configuración efectiva de HTTPS que exponga el servidor.
