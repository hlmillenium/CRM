# Mejoras sugeridas — configuración y sucursales

Estas ideas no constituyen autorización de implementación.

1. Crear una única capa de acceso a configuración con operaciones explícitas `getGlobalConfig()` y `getBranchConfig($branchId)`, evitando que cada módulo decida por su cuenta dónde buscar una clave.
2. Centralizar la validación de sucursal activa, entidad, HQ y `BCH_DISABLED` antes de cualquier operación de escritura.
3. Añadir una verificación de esquema del instalador que compruebe claves, índices, triggers y tipos de columnas sin exponer SQL ni secretos al usuario.
4. Implementar una matriz de pruebas para `GLO_TABLES` y `GLO_BRANCH_TABLES`: unicidad, `CONTENT_TYPE`, contenido inválido, sucursal deshabilitada y vista consolidada.
5. Encapsular el registro de rollback en un componente de auditoría resistente a la reversión de la transacción original y con mensajes HTML seguros reutilizables.
6. Generar un informe de consistencia que compare reglas documentadas, esquema instalado y código, sin modificar automáticamente ninguno de los tres.

