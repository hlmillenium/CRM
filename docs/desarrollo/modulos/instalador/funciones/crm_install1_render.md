# crm_install1_render

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_render(string $message, ?string $keyName, string $csrf, ?string $error = null): void
```

Emite una respuesta HTML mínima y segura. Cuando recibe un nombre de clave presenta el formulario de confirmación y la ruta lógica bajo `HOME/crm/.config/install/`. Nunca muestra la clave ni errores internos y termina la ejecución.
