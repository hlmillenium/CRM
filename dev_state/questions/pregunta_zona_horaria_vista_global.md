# Decisión: zona horaria de la vista global

La configuración debe guardar una zona horaria predeterminada/global y cada sucursal debe guardar su propia zona horaria en `GLO_BRANCHS`. No se debe modificar `database/computacioncom_crm.sql` sin diff completo y la autorización exacta `ACTUALIZAR SQL`.

Decisión confirmada: los informes con `BRANCH_ID > 0` utilizarán la zona horaria almacenada en `GLO_BRANCHS` para la sucursal seleccionada. Los informes globales con `BRANCH_ID = 0` utilizarán la zona horaria predeterminada/global guardada en la configuración general. El nombre, tipo y compatibilidad del campo que almacenará la zona horaria en `GLO_BRANCHS` siguen pendientes de definición SQL y no autorizan modificar el dump protegido.
