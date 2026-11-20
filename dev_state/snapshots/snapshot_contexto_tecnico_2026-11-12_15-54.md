# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:54

## 1. Objetivo

Pausar el trabajo de Etapa 1, Acceso y sesión, conservando el estado exacto para reanudarlo mañana.

## 2. Estado actual

- Autenticación de servicio, política de contraseña, rutas públicas, contexto de sesión, reautenticación privilegiada, tareas/email pendientes y alcance de sucursal ya tienen implementación parcial y pruebas focalizadas.
- La última suite estable antes de añadir pruebas Livewire pasó con 20 tests y 167 assertions. Tras agregar y ejecutar las pruebas Livewire/logout, logout autenticado pasó. La prueba de cambio forzado de contraseña aún falla porque Livewire no emite un efecto de redirección en el test aunque la validación no presenta errores.
- El bloqueo del test se ha investigado probando redirectRoute, redirect(URL), return redirect()->route y ordenando la llamada antes de invalidar la sesión. El efecto de redirect sigue vacío. Se quitó la salida diagnóstica temporal del test.
- PHP lint pasó para los 12 archivos de Etapa 1 antes de los últimos cambios de PasswordChange y pruebas. Repetir lint al retomar.
- **Qué funciona:** última suite estable 20 tests/167 assertions; logout del usuario autenticado por kernel 1 test/12 assertions aprobado; Argon2id y cambio de fila se ejecutan sin errores de validación en Livewire.
- **Qué prueba lo demuestra:** PHPUnit de suite y salida individual de logout; el test Livewire falla solo en `assertRedirect` después de `assertHasNoErrors`.
- **Siguiente paso:** mañana aislar por qué el componente PasswordChange no produce el efecto redirect. Verificar si `dehydrate()` personalizado del componente interfiere con el hook de redirects, mover la limpieza de los campos a la acción, ejecutar el test aislado y luego suite completa.

## 3. Archivos modificados

- src/laravel/app/Http/Middleware/EnsureCrmContext.php
- src/laravel/app/Livewire/Auth/Login.php
- src/laravel/app/Livewire/Auth/PasswordChange.php
- src/laravel/app/Providers/AppServiceProvider.php
- src/laravel/app/Services/AuthenticationService.php
- src/laravel/app/Services/PasswordPolicy.php (nuevo)
- src/laravel/app/Services/PrivilegedReauthenticationNotifier.php (nuevo)
- src/laravel/app/Services/UserAdminService.php
- src/laravel/routes/web.php
- src/laravel/resources/views/layouts/auth.blade.php
- src/laravel/resources/views/livewire/auth/login.blade.php
- src/laravel/public/acceso.css (nuevo)
- src/laravel/public/images/service_image_seguro.jpg (nuevo)
- src/laravel/tests/TestCase.php
- src/laravel/tests/unit/authentication_service_test.php
- src/laravel/tests/unit/password_policy_test.php (nuevo)
- src/laravel/tests/security/session_version_test.php
- src/laravel/tests/feature/route_access_test.php
- src/laravel/tests/livewire/password_change_test.php (nuevo)
- src/laravel/storage/testing/phpunit-cache/test-results (modificado por PHPUnit)
- Los snapshots de avance 2026-11-12 desde 15-29 hasta este documento.

## 4. Decisiones tomadas

- Código de credenciales inválidas: `00001`. Ausencia de sucursales: texto aprobado con `0002`.
- Pausa administrativa de GLOBAL_ADMIN y BRANCH_ADMIN al fallar reautenticación por cambio de IP, con aviso a GLOBAL_ADMIN habilitados.
- Argon2id para contraseñas nuevas; `password_verify` conserva compatibilidad con hashes anteriores.
- Sin sucursales activas, recuperación solo para GLOBAL_ADMIN global; BACKUP_OPERATOR conserva su flujo global.
- El test de login público y el logout HTTP usan Kernel Laravel directamente debido al comportamiento 404 observado con el cliente HTTP estándar en estas pruebas.

## 5. Problemas detectados

- La redirección del componente Livewire PasswordChange sigue sin aparecer en los efectos de la respuesta de prueba. Último punto está en `src/laravel/tests/livewire/password_change_test.php:69` y `src/laravel/app/Livewire/Auth/PasswordChange.php` al final de `save()`.
- La prueba de cambio de contraseña no ha confirmado aún las aserciones posteriores sobre hash Argon2id, SESSION_VERSION e invalidación.
- No hay test integral de login válido/incorrecto mediante Livewire con permisos y sucursal real.
- CAPTCHA y el almacenamiento del historial de últimas cinco contraseñas permanecen pendientes de decisión/esquema. No se deben introducir tablas o cambios SQL.
- El envío de correo no se ejecuta en esta etapa, las notificaciones se registran como tarea y email pendientes.

## 6. Pruebas realizadas

- Suite focalizada antes de pruebas Livewire: 20 tests, 167 assertions, aprobada.
- `session_version_test.php` + `route_access_test.php`: 7 tests, 56 assertions, aprobadas antes del test de logout autenticado.
- Logout autenticado: 1 test, 12 assertions, aprobado.
- `password_change_test.php`: 1 test, falla en `assertRedirect`; sin errores de validación.
- PHP lint previo: 12 archivos sin errores. Repetir tras últimos cambios.
- No se ejecutó SQL.

## 7. Pendientes

- Resolver el hook de redirección de PasswordChange y ejecutar su test de extremo a extremo.
- Ejecutar nuevamente suite completa: authentication_service_test, password_policy_test, session_version_test, route_access_test y password_change_test.
- Repetir PHP lint de archivos funcionales y pruebas.
- Revisar diffs para que el marcador de reautenticación se establezca solo en middleware al cambiar IP y no se imprima información sensible.
- Cuando se reanude, informar y generar nuevo snapshot cada dos archivos terminados.

## 8. Próximo paso

Reanudar con `PasswordChange::dehydrate()`: comprobar el ciclo de hooks de Livewire, mover el borrado de campos sensibles al final de `save()` si ese método interfiere con SupportRedirects, ejecutar solo `tests/livewire/password_change_test.php` y después repetir toda la suite focalizada.

## 9. Restricciones y autorizaciones

- La implementación de Etapa 1 en src/laravel está autorizada.
- No modificar SQL ni dependencias. No tocar archivos de configuración o credenciales protegidos.
- CRM Ventas permanece fuera de alcance.
- Los snapshots documentan avance y no reemplazan la verificación final.

