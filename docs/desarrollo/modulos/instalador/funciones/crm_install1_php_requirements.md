# crm_install1_php_requirements

**Estado:** implementada localmente; no validada en hosting.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_php_requirements(): array
```

Devuelve un arreglo asociativo con los requisitos PHP evaluados para la pantalla de estado de instalador1: PHP 8.0 o superior, extensión ZipArchive, transporte HTTP (`curl_init` o `allow_url_fopen`), sesiones PHP, `random_bytes()`, funciones JSON, funciones Base64, `hash_equals()` y HTTPS efectivo. Cada clave es la etiqueta mostrada y cada valor booleano indica si el requisito se cumple. No modifica archivos ni entorno.
