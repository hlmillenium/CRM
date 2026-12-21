# crm_install1_private_home

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_private_home(): ?string
```

Resuelve el HOME para almacenar el archivo de confirmación. Prioriza el directorio `HOME/` hermano de `WWW/` en el checkout; en hosting usa `getenv('HOME')` y, como último recurso, deduce el HOME desde `public_html` o `www`. No participa en la detección de instalación previa.
