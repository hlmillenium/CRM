# crm_install1_read_home_file

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_read_home_file(string $configDirectory): ?string
```

Lee la marca versionada `CRM_INSTALL_HOME_V1` desde `home_dir.php` sin ejecutar el archivo. Decodifica el JSON, resuelve la ruta HOME y confirma que corresponde a un directorio existente. Devuelve `null` ante formato inválido, enlace simbólico o ruta inexistente.
