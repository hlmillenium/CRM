-- PROPUESTA PARA MYSQL / MARIADB: renombrar tabla de sucursales
-- NO EJECUTAR sin revisión y autorización SQL correspondiente.
-- Esta operación modifica el esquema instalado y no cambia el dump protegido.
-- Prerrequisitos: backup verificado, validación en copia de desarrollo y
-- comprobación de que GLO_BRANCHS existe y GLO_BRANCHES no existe.
-- Verificar todas las claves foráneas, vistas, consultas y código dependiente.
-- El dump revisado contiene 22 referencias FK hacia GLO_BRANCHS.
-- InnoDB debe actualizar sus referencias al renombrar; comprobarlas después
-- con INFORMATION_SCHEMA. Los nombres de restricciones, vistas, rutinas,
-- consultas y archivos de aplicación pueden conservar el nombre anterior.
-- DDL puede generar commit implícito; no se presenta como rollback transaccional.
-- Para revertir, solo después de comprobar el estado y las dependencias:
-- RENAME TABLE GLO_BRANCHES TO GLO_BRANCHS;

RENAME TABLE GLO_BRANCHS TO GLO_BRANCHES;
