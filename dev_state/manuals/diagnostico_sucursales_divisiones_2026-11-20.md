# Diagnóstico de código — Sucursales y divisiones — 2026-11-20

> **Nota de nomenclatura (2026-12-09):** La documentación emplea `GLO_BRANCHES` como nombre acordado. Los ejemplos y diagnósticos históricos fueron normalizados: no prueban que el código antiguo o la base instalada ya usen ese nombre. Verificar el código y el esquema reales antes de actuar.


Estado: revisión estática de solo lectura autorizada. No se ejecutaron pruebas ni SQL y no se verificó el servidor remoto. El dump revisado contiene el campo DIVISION_ID en la tabla de sucursales con su nombre anterior; el código observado utiliza el campo BCH_CRM en la tabla con su nombre anterior. GLO_BRANCHES es nombre objetivo, con renombrado no confirmado.

## Laravel: referencias observadas

- app/Services/AuthorizationService.php:17,53-59: consulta GLO_BRANCHES y BCH_CRM = 2 para alcance y listado; devuelve BCH_CRM.
- app/Http/Middleware/EnsureCrmContext.php:69-70: valida sucursal y BCH_CRM = 2 en solicitudes protegidas.
- app/Livewire/Auth/BranchSelection.php:14,43,79,96,101: estructuras, contexto de sesión crm.bch_crm, vista consolidada y auditoría usan el modelo anterior.
- app/Livewire/Auth/Login.php:76: guarda crm.bch_crm = 2.
- app/Services/UserAdminService.php:149-150,237: usa el recurso de autorización y la tabla GLO_BRANCHES y filtra BCH_CRM. No sustituir el recurso de permisos sin un plan de compatibilidad.
- tests/TestCase.php, tests/integration/database_readiness_test.php, tests/livewire/access_session_flows_test.php, tests/livewire/password_change_test.php, tests/security/session_version_test.php y tests/unit/{authentication_service_test,authorization_service_test}.php contienen tablas, fixtures o verificaciones con nombres históricos.

## Legado: referencias observadas

- home/crm/legacy/src/index.php:82,113 y libs/auth.php:135-143,215: contexto BCH_CRM y consulta de sucursal.
- home/crm/legacy/src/libs/installer_verification.php:64,83: existencia y búsqueda de GLO_BRANCHES.
- home/crm/legacy/src/modules/sys/branches/change_entity.php:18,82-183: permiso, lectura, actualización y formularios de BCH_CRM.
- home/crm/legacy/src/modules/sys/users/users.php:268-275: consulta y filtro por contexto histórico.

## Dependencias y límites de la revisión

- En home/crm/releases/0.0.1/composer.json se observaron PHP >=8.3, Laravel ^13.0, Livewire ^4.0 y PHPUnit ^12.0. No se evaluó actualización de versiones.
- No se encontró package.json en la raíz del release; esto no demuestra ausencia de configuración o assets en otra ubicación.
- Se inspeccionaron 70 archivos de texto de código/configuración/documentación seleccionados en legado y release, excluyendo vendor, node_modules, storage, temp, archivos .env, respaldos .md.bak y archivos mayores de 1 MB. No se inspeccionó el contenido de credenciales.
- El impacto de renombrar la tabla depende del esquema instalado, valores y permisos normalizados; no se comprobó funcionalmente.

## Trabajo propuesto sujeto a autorización

1. Diagnosticar en lectura el esquema real, las claves, permisos por recurso y el estado de la ejecución parcial informada; preparar respaldo y plan de reversión.
2. Definir el contrato DIVISION_ID, selección de división, compatibilidad de sesión, permisos y auditoría; distinguir acceso común objetivo del Service actual.
3. Preparar cambios concretos de Laravel y pruebas sobre copia de desarrollo, con migración compatible de permisos y datos si corresponde.
4. Delimitar separadamente cualquier intervención en legado y dependencias; no migrar ni modificar lógica heredada sin autorización.
5. Validar autenticación, RBAC, sucursal, aislamiento por división, sesiones y reversión sobre copia de desarrollo. No dar por implementada la arquitectura objetivo por una sustitución de nombres.
