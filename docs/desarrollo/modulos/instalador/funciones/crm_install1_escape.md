# crm_install1_escape

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_escape(string $value): string
```

Escapa texto para salida HTML con `htmlspecialchars`, `ENT_QUOTES` y UTF-8. No transforma datos para otros contextos.
