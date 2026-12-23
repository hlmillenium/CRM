# crm_install1_prepare_key_directory

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_prepare_key_directory(string $home): ?string
```

Prepara `<HOME ingresado>/.config/install/` cuando falta. El HOME recibido es directamente la raíz privada del CRM; la función no agrega otro subdirectorio `crm`. Durante la instalación aplica permisos `0777` temporales a `<HOME ingresado>/`, `.config` e `install`, y comprueba que PHP pueda escribir en ellos. Rechaza componentes simbólicos, destinos no escribibles, `DOCUMENT_ROOT` ausente/no resoluble y directorios dentro de `DOCUMENT_ROOT`. Devuelve la ruta física resuelta de `install` o `null`; no retira permisos al finalizar. El cierre posterior debe aplicar los permisos definitivos.
