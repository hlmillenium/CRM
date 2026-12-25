# crm_install1_save_home_file

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_save_home_file(string $configDirectory, string $home, array $routes, array &$diagnostics): bool
```

Crea `home_dir.php` de forma exclusiva en el directorio de configuración junto a instalador1. Valida que `routes.document_root`, `routes.public_root`, `routes.public_url_path` y `routes.installer_directory` sean rutas absolutas; escribe una respuesta 404 para accesos HTTP directos y la nota `NO MODIFICAR ESTE COMENTARIO`, seguida de la marca `CRM_INSTALL_HOME_V2` con un JSON codificado en Base64 que conserva literalmente `home`, registra `config_dir`, `remote_ip` (tomado solo de `REMOTE_ADDR` y validado como IP; `null` si no es válida), `created_at` (fecha y hora UTC ISO 8601) y `routes` con esos cuatro campos. Instalador1 escribe solo los campos base; instalador2 completa `storage_dir`, `releases` y `active_release` en una actualización atómica conservando estos. Prepara el directorio de configuración con permisos temporales de instalación, registra cada operación en `$diagnostics`, crea el archivo sin sobrescribir uno existente, intenta aplicar `0600` al archivo y devuelve `false` si falla la creación, escritura o aplicación de permisos requerida. **Estado:** implementada localmente; no validada en hosting.
