# Decisión: zona horaria de la vista global

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


La configuración debe guardar una zona horaria predeterminada/global y cada sucursal debe guardar su propia zona horaria en `GLO_BRANCHES`. No se debe modificar `database/computacioncom_crm.sql` sin diff completo y la autorización exacta `ACTUALIZAR SQL`.

Decisión confirmada: los informes con `BRANCH_ID > 0` utilizarán la zona horaria almacenada en `GLO_BRANCHES` para la sucursal seleccionada. Los informes globales con `BRANCH_ID = 0` utilizarán la zona horaria predeterminada/global guardada en la configuración general. El nombre, tipo y compatibilidad del campo que almacenará la zona horaria en `GLO_BRANCHES` siguen pendientes de definición SQL y no autorizan modificar el dump protegido.
