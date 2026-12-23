# crm_install1_render

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_render(
    string $message,
    ?string $keyName,
    string $csrf,
    ?string $error = null,
    array $checks = [],
    ?array $homeForm = null,
    array $diagnostics = [],
    ?array $homeInstructions = null
): void
```

Emite una respuesta HTML segura y termina la ejecución. Presenta las comprobaciones en una tabla de requisitos con su resultado: `OK` en verde, `FALTA` en rojo y `PENDIENTE` en tono ámbar, sin controles interactivos. Si recibe diagnósticos, agrega una tabla de operación/resultado con los fallos en rojo antes del mensaje de error. Escapa rutas y resultados antes de renderizarlos. Si recibe un nombre de clave, presenta el formulario de confirmación e indica su ubicación bajo `HOME/.config/install/`; si recibe `homeForm`, presenta el formulario CSRF para ingresar la ruta HOME privada del CRM literal; si recibe `homeInstructions`, presenta la ruta, las instrucciones desplegables para terminal Linux (`mkdir -p` y `chmod 777`) y cPanel, y el formulario CSRF con el botón «Comprobar home y crear archivo de configuración del mismo».
