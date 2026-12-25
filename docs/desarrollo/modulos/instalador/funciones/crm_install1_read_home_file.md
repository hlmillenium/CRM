# crm_install1_read_home_file

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_read_home_file(string $configDirectory): ?string
```

Delega en `crm_install1_read_home_map()` y devuelve únicamente el valor `home` de un mapa `CRM_INSTALL_HOME_V2` válido. No ejecuta el archivo ni carga el resto de la configuración; devuelve `null` ante formato inválido, archivo de formato anterior/incompleto, enlace simbólico o ruta inexistente. **Estado:** implementada localmente; no validada en hosting.
