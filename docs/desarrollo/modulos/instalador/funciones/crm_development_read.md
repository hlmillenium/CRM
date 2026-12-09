# crm_development_read

**Estado:** implementada en la release 0.0.2; no invocada por la entrada pública actual.  
**Archivo:** `home/crm/releases/0.0.2/installer/security.php`.

## Sintaxis

```php
crm_development_read(string $path, bool $private): ?array
```

| Parámetro | Tipo | Descripción |
| --- | --- | --- |
| `$path` | string | Ruta del archivo JSON a leer. |
| `$private` | bool | Si es verdadero, exige que el archivo no otorgue permisos a grupo ni a otros. |

**Devuelve:** un array decodificado o `null` si falla una comprobación o el JSON no es válido.

Rechaza enlaces simbólicos, archivos ilegibles, permisos inválidos y contenido mayor de 16384 bytes. Lee JSON con profundidad máxima 16. Lee metadatos y contenido; no modifica archivos. No presentar su uso como autorización por sí sola.
