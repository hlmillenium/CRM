# crm_install1_phase2_url

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_phase2_url(): string
```

Construye la URL HTTPS de fase 2 como `https://<host><routes.public_url_path>releases/<CRM_INSTALL1_VERSION>/instalador2/installer.php`. Requiere un `HTTP_HOST` válido, un `routes.public_url_path` confirmado con barra inicial y final (obtenido por `crm_install1_public_url_path()`), y una constante `CRM_INSTALL1_VERSION` con formato `MAJOR.MINOR.PATCH`. No usa `SCRIPT_NAME` ni `REQUEST_URI` ni fija dominio o subdirectorio. `CRM_INSTALL1_VERSION` se reemplaza en el empaquetado mediante `scripts/compilar_instalador1.php` a partir de `version.json`. Devuelve cadena vacía si no puede resolver la URL.
