# 08 · Usuarios y permisos

> **Vigencia 2026-12-10:** Es el paso 8. El nombre del archivo se conserva para mantener enlaces existentes. Las rutas y referencias antiguas que aparecen debajo son antecedentes; consultar [índice vigente](README.md) y [localización privada](01_localizacion_privada.md). `.env` se prevé en `<raíz privada CRM>/.crm/config/.env`; la ubicación exacta de `.crypto` queda pendiente de definición. No se acredita implementación.


Prever la creación inicial protegida de administradores y la asignación de grupos, permisos y sucursales. Usar las tablas y reglas existentes; contraseñas mediante hash seguro y auditoría sin secretos. Las directivas prevén al menos dos administradores globales habilitados: el mecanismo inicial debe permitir alcanzar ese estado de forma controlada.

**Estado:** pendiente resolver el arranque inicial, la compatibilidad de sucursales y la representación de permisos globales; no asumir que el flujo está implementado. No ejecutar SQL o crear cuentas desde esta directiva.

[Volver al índice](README.md)
