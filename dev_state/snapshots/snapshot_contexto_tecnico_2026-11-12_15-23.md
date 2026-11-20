# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:23

## 1. Objetivo

Registrar el estado de CRM Servicio al retomar la planificación por etapas y comenzar la Etapa 1, Acceso y sesión, sobre la aplicación Laravel en `src/laravel/`. Esta revisión no modificó código ni SQL. El snapshot se genera como documento de continuidad.

## 2. Estado actual

- El plan divide el trabajo en seis etapas secuenciales: acceso y sesión; sucursal y panel; administración y auditoría; órdenes de servicio; inventario; instalación y operación.
- En acceso y sesión existe una implementación parcial del login Livewire, middleware de sesión, códigos visibles, logout y controles de cambio de contraseña.
- El login presenta campos de usuario y contraseña y usa el mensaje `00001` para credenciales inválidas. Para falta de sucursales conserva el mensaje aprobado `0002`.
- El middleware compara versión de sesión, dirección IP, inactividad de una hora, cambio obligatorio de contraseña y sucursal activa. La aplicación registra algunos eventos de login, cierre de sesión y finalización de sesión.
- La autenticación sigue usando `PASSWORD_DEFAULT` para crear hashes en los puntos observados. La aceptación de Argon2id para contraseñas nuevas aún no se aplicó.
- No existe evidencia de que la pausa y notificación acordadas para una reautenticación fallida por cambio de IP estén completas. El login pasa `crm.reauth_user_id` al servicio, pero no se observó en el servicio el parámetro correspondiente ni su validación. No se debe considerar seguro ni terminado este flujo.
- **Qué funciona:** interfaz básica de login, validación del login existente y comprobaciones parciales de contexto de sesión.
- **Qué prueba lo demuestra:** inspección de los archivos. La corrida focalizada de PHPUnit no llegó a ejecutar casos ni produjo resultados.
- **Siguiente paso:** completar la reautenticación por IP con identidad ligada exclusivamente a la sesión invalidada, pausa y aviso a administradores, y pruebas que cubran el recorrido completo.

## 3. Archivos modificados

Cambios preexistentes al snapshot, observados en el estado del repositorio:

- `src/laravel/app/Http/Middleware/EnsureCrmContext.php`
- `src/laravel/app/Livewire/Auth/Login.php`
- `src/laravel/app/Providers/AppServiceProvider.php`
- `src/laravel/app/Services/AuthenticationService.php`
- `src/laravel/routes/web.php`
- `src/laravel/resources/views/layouts/auth.blade.php`
- `src/laravel/resources/views/livewire/auth/login.blade.php`
- `src/laravel/tests/TestCase.php`
- `src/laravel/public/acceso.css` (nuevo)
- `src/laravel/public/images/service_image_seguro.jpg` (nuevo)
- `src/laravel/storage/testing/phpunit-cache/test-results` (archivo de caché alterado por el intento de PHPUnit)

Este snapshot es el único archivo generado en esta actualización documental.

## 4. Decisiones tomadas

- El alcance actual es exclusivamente CRM Servicio y su aplicación Laravel existente.
- Se mantienen las seis etapas y sus criterios de aceptación. La primera entrega debe validar autenticación, permisos y sucursales antes de iniciar las órdenes.
- Para credenciales inválidas se acordó mostrar `00001`. La ausencia de sucursales conserva `0002` y su texto aprobado. Otros códigos quedan pendientes del catálogo.
- Si falla la reautenticación por cambio de IP, se acordó pausar a usuarios `GLOBAL_ADMIN` y `BRANCH_ADMIN` hasta revisión manual y notificar a los `GLOBAL_ADMIN` activos.
- Se autorizó Argon2id para nuevas contraseñas, con verificación compatible con hashes heredados.
- No se modifica SQL.

## 5. Problemas detectados

- Los cambios actuales son parciales y no están validados. No completar todavía la etapa 1.
- `Login::authenticate` invoca `AuthenticationService::attempt` con un tercer argumento para reautenticación, mientras que la versión observada del servicio acepta dos argumentos.
- No se encontró una vinculación verificable entre el evento de cambio de IP y la cuenta original reautenticada, ni la notificación acordada.
- El bloqueo administrativo escalonado del servicio debe contrastarse con la regla existente: cinco fallos, 15 minutos; otros cinco después de reabrir el acceso, 30 minutos; luego bloqueo administrativo.
- El formulario de cambio de contraseña aún usa `PASSWORD_DEFAULT`. La creación administrativa de usuarios también usa `PASSWORD_DEFAULT`.
- La corrida focalizada de PHPUnit quedó sin salida durante más de treinta segundos y fue interrumpida. La base `crm_service_test` no alcanzó a demostrar el resultado de pruebas.
- El agente programador y el agente de pruebas asignados en la sesión anterior terminaron por límite de uso antes de completar su trabajo.

## 6. Pruebas realizadas

- Se intentó ejecutar `php vendor/bin/phpunit tests/unit/authentication_service_test.php tests/security/session_version_test.php tests/feature/route_access_test.php` desde `src/laravel/`.
- PHPUnit mostró versión 12.5.42 y PHP 8.5.11, pero la ejecución no produjo salida de casos. Se interrumpió y no hay pruebas aprobadas que reportar.
- Se inspeccionaron los archivos de login, middleware, servicio de autenticación, vistas y pruebas existentes.
- No se ejecutó SQL ni se modificó el dump.

## 7. Pendientes

- Hacer coherente la firma y el flujo de reautenticación por IP y evitar que solicitudes arbitrarias activen una pausa de cuenta.
- Pausar únicamente la cuenta privilegiada cuya contraseña falló al reautenticarse y notificar a administradores globales activos, vinculando la operación con tareas y emails según las estructuras vigentes.
- Aplicar Argon2id en todos los puntos que crean contraseñas nuevas, conservando compatibilidad de verificación con hashes anteriores.
- Verificar política de contraseña, códigos seguros, login genérico, logout, rutas restringidas durante el cambio obligatorio, IP, inactividad, `SESSION_VERSION` y bloqueo escalonado.
- Diagnosticar por qué PHPUnit quedó esperando y volver a ejecutar las pruebas focalizadas contra la base de pruebas correcta, confirmando que cada prueba usa transacción y rollback.
- Revisar los archivos modificados y limpiar cualquier regresión en la interfaz o sesión.

## 8. Próximo paso

Completar el flujo de reautenticación por cambio de IP en middleware, login y servicio de autenticación. Añadir pruebas de seguridad para dirección IP, identidad de la cuenta, pausa administrativa, aviso a administradores y rutas protegidas. Después ejecutar nuevamente la suite focalizada y registrar qué funciona, qué prueba lo demuestra y cuál es el siguiente paso.

## 9. Restricciones y autorizaciones

- `database/computacioncom_crm.sql` continúa protegido. No modificarlo ni ejecutar cambios SQL.
- `src/config/manual_config.php`, `src/config/credenciales_mysql.php`, archivos de credenciales y configuraciones protegidas permanecen sin modificar.
- No modificar dependencias ni `vendor/` sin autorización específica.
- CRM Ventas sigue fuera del alcance.
- La implementación de acceso y sesión fue solicitada, con cambios parciales ya presentes. Esta actualización pidió modo estricto de solo lectura para código, configuraciones y archivos protegidos, y autorizó generar únicamente este snapshot.
- Las decisiones de Argon2id, código `00001` y pausa/notificación privilegiada provienen de respuestas explícitas previas del usuario.

