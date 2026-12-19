# Preguntas pendientes — 2026-10-30

## Estado

Estas preguntas no modifican el alcance aprobado de `CRM Servicio`. Documentan dependencias técnicas que deben resolverse antes de ejecutar SQL o cerrar el paquete de despliegue.

## 1. Validación del esquema referencial

Antes de aplicar cualquier DDL se debe confirmar contra una copia de desarrollo:

- tipos, tamaños y signo de todas las columnas relacionadas;
- índices y claves primarias de las tablas padre;
- nombres actuales de las restricciones;
- existencia de relaciones duplicadas;
- registros huérfanos;
- acciones actuales `ON DELETE` y `ON UPDATE`.

La política aprobada es `RESTRICT` para eliminación y actualización, con `NO ACTION` como equivalente portable. `database/cambios7.sql` contiene las consultas preparatorias.

Las acciones referenciales que requieren corrección están preparadas en `database/cambios8.sql`; aún no fueron ejecutadas.

## 2. Aplicación de `PASSWORD_CHANGED_AT`

La propuesta aprobada es:

```sql
SYS_USERS.PASSWORD_CHANGED_AT DATETIME(6) NULL DEFAULT NULL
```

Antes de preparar la migración final se debe confirmar que el tipo sea compatible con la versión MySQL/MariaDB de la base conservada y definir el procedimiento para usuarios cuyo valor inicial sea `NULL`. No se debe inferir una fecha desde logs.

La aplicación SQL requiere autorización posterior conforme a `AGENTS.md`; este documento no autoriza `ACTUALIZAR SQL`.

## 3. Dependencias del paquete final

Queda pendiente:

- configurar Vite/npm;
- generar y validar los assets de producción;
- comprobar que el paquete final cargue `PHPMailer\PHPMailer\PHPMailer` y que Livewire no cargue Alpine duplicado.

Resuelto el 2026-12-18: PHPMailer `7.5.0` quedó incorporado en `composer.json`, `composer.lock` y `vendor/`, con restricción `^7.4`. Se descartó la rama 6.x porque Composer la bloqueó por avisos de seguridad; la clase se comprobó mediante autoload.

Estas tareas están autorizadas para desarrollo y empaquetado, pero todavía no están implementadas.

## Decisiones cerradas

- La configuración de proxy se pregunta durante el instalador y luego solo puede editarla `GLOBAL_ADMIN`.
- Las claves foráneas utilizan `ON DELETE RESTRICT` y `ON UPDATE RESTRICT`, o `NO ACTION` equivalente.
- No se permiten `CASCADE` ni `SET NULL` para las relaciones aprobadas.
- `BRANCH_ID = 0` solo existe en sesión.
