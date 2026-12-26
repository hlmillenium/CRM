# crm_install1_read_home_map

**Estado:** implementada localmente; no validada en hosting.
**Archivo:** `WWW/instalador1/instalador.php`.
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_read_home_map(string $configDirectory): ?array
```

Lee y valida estructuralmente `<configDirectory>/home_dir.php` sin exponerlo por HTTP. Exige archivo regular, legible, no enlace simbólico y tamaño máximo de 8192 bytes; define la constante `CRM_INSTALL_MAP` y hace `require` del archivo dentro de un `try/catch` (nunca `require_once`, que devolvería `true` en la segunda lectura), y valida que devuelva un array con `format = CRM_INSTALL_HOME_V2`, `home` absoluto y existente (sin reemplazar el valor guardado por su `realpath`), `config_dir = <home>/.config` y `routes` con `document_root`, `public_root`, `public_url_path` e `installer_directory` absolutos. Compara esas cuatro rutas con `crm_install1_detect_routes()` y exige coincidencia. Devuelve el array del mapa o `null` ante formato V1, truncado, inválido o no coincidente; nunca lo completa ni lo sobrescribe por inferencia.
