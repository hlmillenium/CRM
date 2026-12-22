# crm_install1_save_home_file

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_save_home_file(string $configDirectory, string $home, array $routes, array &$diagnostics): bool
```

Crea `home_dir.php` de forma exclusiva en el directorio de configuración junto a instalador1. Escribe la marca `CRM_INSTALL_HOME_V1` con un JSON codificado en Base64 que conserva literalmente HOME y registra DocumentRoot y la correspondencia entre la ruta pública efectiva y el directorio físico del instalador. Prepara el directorio con permisos temporales de instalación, registra cada operación en `$diagnostics`, crea el archivo sin sobrescribir uno existente, aplica `0600` al archivo y agrega una respuesta 404 para accesos HTTP directos. Devuelve `false` si falla la creación o escritura requerida.
