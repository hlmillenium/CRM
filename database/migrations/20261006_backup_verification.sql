-- Configuración inicial de la verificación anual de copias de seguridad.
-- Ejecutar con una cuenta de migración autorizada.
-- SYS_CONFIG debe admitir la misma clave en sucursales diferentes.
ALTER TABLE SYS_CONFIG
    DROP PRIMARY KEY,
    ADD PRIMARY KEY (CONFIG_ID, BRANCH_ID);

INSERT INTO SYS_CONFIG (CONFIG_ID, CONTENT, BRANCH_ID, NOTES)
SELECT 'LAST_BACKUP_DATE', '', 1,
       'Fecha y hora de la última copia de seguridad confirmada'
WHERE NOT EXISTS (
    SELECT 1 FROM SYS_CONFIG
    WHERE CONFIG_ID = 'LAST_BACKUP_DATE' AND BRANCH_ID = 1
);
