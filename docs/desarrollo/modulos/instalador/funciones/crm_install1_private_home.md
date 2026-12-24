# crm_install1_private_home

**Estado:** retirada. Código eliminado de `WWW/instalador1/instalador.php` el 2026-12-23 por no ser invocada.  
**Archivo:** `WWW/instalador1/instalador.php`.  
**Visibilidad:** función global interna al único archivo de instalador1.

## Contrato

```php
crm_install1_private_home(): ?string
```

Obtiene un candidato a HOME desde el valor absoluto `getenv('HOME')` del proceso PHP y lo confirma con `realpath()`. No infiere HOME desde nombres de carpetas del repositorio, directorios vecinos ni el DocumentRoot. Si el valor no es fiable, devuelve `null`. El flujo actual de instalador1 no la utiliza para prellenar el formulario de ruta; el usuario ingresa manualmente el HOME privado del CRM.
