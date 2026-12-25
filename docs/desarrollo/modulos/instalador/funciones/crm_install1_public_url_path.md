# crm_install1_public_url_path

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_public_url_path(): ?string
```

Devuelve `routes.public_url_path` del mapa `CRM_INSTALL_HOME_V2` validado en `__DIR__/.config/`; si no existe o no es válido, usa `crm_install1_detect_routes()` y devuelve su `public_url_path` cuando la detección fue correcta. Devuelve `null` si no puede resolverse el camino público. Se usa para construir `APP_URL` y la URL versionada de fase 2 sin fijar dominio ni subdirectorio.
