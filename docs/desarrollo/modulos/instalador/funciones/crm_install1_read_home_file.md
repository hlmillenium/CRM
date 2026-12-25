# crm_install1_read_home_file

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_read_home_file(string $configDirectory): ?string
```

Lee la marca versionada `CRM_INSTALL_HOME_V2` desde `home_dir.php` sin ejecutar el archivo. Decodifica el JSON, valida `home` (raíz privada), `config_dir`, `routes.public_root`, `routes.document_root` y `routes.public_url_path`, y confirma que la ruta privada corresponde a un directorio existente. Devuelve `null` ante formato inválido, enlace simbólico o ruta inexistente. **Estado del contrato:** la implementación actual lee `CRM_INSTALL_HOME_V1`; la lectura de `CRM_INSTALL_HOME_V2` con el mapa de rutas está pendiente de implementación (decisión F-01/F-04).
