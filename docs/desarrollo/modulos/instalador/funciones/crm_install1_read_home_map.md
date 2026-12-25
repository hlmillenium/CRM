# crm_install1_read_home_map

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_read_home_map(string $configDirectory): ?array
```

Lee y valida estructuralmente `<configDirectory>/home_dir.php` sin ejecutarlo. Exige archivo regular, legible, no enlace simbólico, tamaño máximo de 8192 bytes y la marca `// CRM_INSTALL_HOME_V2:<Base64>`. Decodifica el JSON y valida `format = CRM_INSTALL_HOME_V2`, `home` absoluto y existente (sin reemplazar el valor guardado por su `realpath`), `config_dir = <home>/.config` y `routes` con `document_root`, `public_root`, `public_url_path` e `installer_directory` absolutos. Compara esas cuatro rutas con `crm_install1_detect_routes()` y exige coincidencia. Devuelve el array del mapa o `null` ante formato V1, truncado, inválido o no coincidente; nunca lo completa ni lo sobrescribe por inferencia.
