# Snapshot de Contexto Técnico — CRM Servicio — 2026-11-12 15:30

## 1. Objetivo

Continuar la Etapa 1, Acceso y sesión, completando la transición del cambio de IP a la reautenticación de cuentas privilegiadas.

## 2. Estado actual

- El middleware ahora identifica el cambio de IP, audita y cierra la sesión. Para `GLOBAL_ADMIN` y `BRANCH_ADMIN` preserva el ID del usuario en la sesión regenerada bajo `crm.reauth_user_id`.
- Login pasa ese ID al servicio de autenticación y elimina el marcador después de un intento fallido. El servicio reautentica la cuenta asociada al ID y pausa solo esa cuenta si la contraseña o el login no coinciden.
- El marcador se borra al establecerse el contexto CRM después de un login exitoso.
- **Qué funciona:** enlace server-side previsto entre sesión invalidada y la identidad que deberá reautenticarse.
- **Qué prueba lo demuestra:** inspección estática de los cambios en middleware, login y servicio. Todavía no hay una prueba de flujo end-to-end.
- **Siguiente paso:** agregar verificación de política Argon2id y compatibilidad de hashes anteriores, después construir pruebas focalizadas para cambio de IP, reautenticación y rutas de cambio obligatorio de contraseña.

## 3. Archivos modificados

- `src/laravel/app/Http/Middleware/EnsureCrmContext.php`
- `src/laravel/app/Livewire/Auth/Login.php`

## 4. Decisiones tomadas

- Solo el ID de sesión en servidor identifica la cuenta que debe reautenticarse después de cambio de IP.
- El acceso privilegiado requiere que el identificador de login coincida con la cuenta ligada a la sesión.
- La respuesta visible de credenciales incorrectas permanece genérica con el código `00001`.
- No se cambia SQL.

## 5. Problemas detectados

- Aún faltan pruebas para establecer que el middleware de Livewire persistente conserva este comportamiento en las llamadas del componente.
- Debe probarse que fallos de consulta, excepciones y login de otra cuenta no producen una pausa arbitraria.
- `PasswordChange` y `UserAdminService` todavía escriben hashes con `PASSWORD_DEFAULT`, contrario a la decisión de Argon2id para contraseñas nuevas.

## 6. Pruebas realizadas

- No se ejecutaron pruebas en este punto de control.
- El intento PHPUnit anterior sigue sin resultado por la espera observada contra la base de pruebas.
- No se ejecutó SQL.

## 7. Pendientes

- Usar Argon2id en el cambio de contraseña y alta de usuarios, conservando `password_verify` para hashes existentes.
- Validar de forma transaccional el cambio obligatorio y el historial de sesión.
- Crear pruebas de middleware para cambio de IP, rol, sesión expirada, versión obsoleta y marcador de reautenticación.
- Crear pruebas de componente login y logout con Livewire.
- Diagnosticar acceso a `crm_service_test` y completar las pruebas solicitadas.

## 8. Próximo paso

Modificar el siguiente par funcional para aplicar Argon2id al cambio de contraseña y al alta administrativa, añadir un validador de contraseña común reutilizable donde no incremente innecesariamente la complejidad. Guardar un nuevo snapshot después de cerrar ese par.

## 9. Restricciones y autorizaciones

- Cambios de código de la Etapa 1 autorizados.
- SQL y dump protegidos, sin modificaciones.
- No agregar dependencias.
- CRM Ventas fuera de alcance.
- Conservar snapshots secuenciales para retomar el desarrollo. Cada uno registra qué funciona, qué prueba lo demuestra y el siguiente paso.

