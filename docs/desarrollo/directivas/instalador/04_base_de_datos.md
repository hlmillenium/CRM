# 04 · Base de datos

> **Vigencia 2026-12-19:** Es el paso 4. El nombre del archivo se conserva para mantener enlaces existentes. Las rutas y referencias antiguas que aparecen debajo son antecedentes; consultar [índice vigente](README.md) y [preparación inicial](01_acceso.md). `.env` se ubica en `<HOME físico del CRM>/.config/.env` y `.crypto` en `<HOME físico del CRM>/.config/.crypto`. No se acredita implementación.


Solicitar y validar la configuración de conexión sin exponer credenciales. Comprobar conexión, esquema existente y dependencias; conservar todos los datos. Cualquier cambio de esquema o carga requiere autorización aplicable, respaldo y pruebas previas.

**Estado:** paso informativo implementado localmente en instalador1 como paso previo a `.env`. El usuario confirma manualmente que creó base, usuario y permisos mediante casilla obligatoria; se registra en `<HOME>/.config/db_reviewed.json` (formato `CRM_DB_REVIEW_V1`, permisos `0600`) y el estado queda `OK` en la tabla. No hay conexión inicial a MariaDB ni creación/borrado automático de bases. Las pruebas funcionales en hosting siguen pendientes.

[Volver al índice](README.md)
